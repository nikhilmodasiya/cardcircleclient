import 'dart:async' show Timer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_constants.dart' show AppConstants;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/utils/message_utils.dart';
import '../../../shared/username_input_formatter.dart';
import '../domain/repo/auth_repo.dart';
import 'auth_provider.dart';

/// idle      -> nothing shown (empty / invalid format / check failed)
/// checking  -> spinner (waiting for the 1.5 s debounce or the API)
/// available -> green ✓ "Available"
/// taken     -> red ✕ "Taken" + reason + suggestions
enum UsernameStatus { idle, checking, available, taken }

class CreateProfileState {
  const CreateProfileState({
    this.isLoading = false,
    this.usernameStatus = UsernameStatus.idle,
    this.usernameError,
    this.suggestions = const [],
  });

  final bool isLoading;
  final UsernameStatus usernameStatus;
  final String? usernameError; // "This username is taken"
  final List<String> suggestions;

  CreateProfileState copyWith({bool? isLoading}) => CreateProfileState(
    isLoading: isLoading ?? this.isLoading,
    usernameStatus: usernameStatus,
    usernameError: usernameError,
    suggestions: suggestions,
  );

  /// Replaces all username values at once (so old error/suggestions are cleared).
  CreateProfileState withUsername(
    UsernameStatus status, {
    String? error,
    List<String> suggestions = const [],
  }) => CreateProfileState(
    isLoading: isLoading,
    usernameStatus: status,
    usernameError: error,
    suggestions: suggestions,
  );
}

/// Everything for the create profile screen. `autoDispose` = controllers are
/// disposed automatically when the user leaves the screen.
class CreateProfileNotifier extends Notifier<CreateProfileState> {
  final formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final dobController = TextEditingController(); // shows "mm/dd/yyyy"
  DateTime? _dob; // sent to the API as "yyyy-mm-dd"
  Timer? _usernameDebounce;

  @override
  CreateProfileState build() {
    ref.onDispose(() {
      _usernameDebounce?.cancel();
      usernameController.dispose();
      nameController.dispose();
      emailController.dispose();
      dobController.dispose();
    });
    return const CreateProfileState();
  }

  // ---------------- Username availability (debounced) ----------------

  /// Lowercase letters, numbers, "." and "_", 3-30 characters.
  bool _isUsernameFormatValid(String value) => RegExp(
    '^[a-z0-9._]{${AppConstants.usernameMinLength},${AppConstants.usernameMaxLength}}\$',
  ).hasMatch(value);

  /// Called on every key press. The API is called only when the user
  /// stops typing for 1.5 s; each new key press restarts the timer.
  void onUsernameChanged(String value) {
    _usernameDebounce?.cancel();
    final username = value.trim();

    if (!_isUsernameFormatValid(username)) {
      state = state.withUsername(UsernameStatus.idle); // no API call
      return;
    }

    state = state.withUsername(UsernameStatus.checking);
    _usernameDebounce = Timer(
      AppConstants.usernameDebounce,
      () => _checkUsername(username),
    );
  }

  /// Tap on a suggestion chip -> fill it in and check right away.
  void selectSuggestion(String suggestion) {
    final username = UsernameInputFormatter.clean(suggestion);
    _usernameDebounce?.cancel();
    usernameController.value = TextEditingValue(
      text: username,
      selection: TextSelection.collapsed(offset: username.length),
    );
    state = state.withUsername(UsernameStatus.checking);
    _checkUsername(username);
  }

  /// GET /users/username-available
  Future<void> _checkUsername(String username) async {
    final result = await ref
        .read(authRepoProvider)
        .checkUsername(username: username, name: nameController.text.trim());

    // Screen closed, or the user kept typing -> this answer is old, ignore it.
    if (!ref.mounted || usernameController.text.trim() != username) return;

    result.fold(
      (check) => state = check.available
          ? state.withUsername(UsernameStatus.available)
          : state.withUsername(
              UsernameStatus.taken,
              error: check.reason ?? AppStrings.usernameTaken,
              suggestions: check.suggestions, // show all of them
            ),
      // No internet etc. -> don't block the user; PUT /me checks it again.
      (_) => state = state.withUsername(UsernameStatus.idle),
    );
  }

  // ---------------- Validators (used by the form fields) ----------------

  String? validateUsername(String? value) {
    if (!_isUsernameFormatValid(value?.trim() ?? '')) {
      return AppStrings.invalidUsername;
    }
    if (state.usernameStatus == UsernameStatus.taken) {
      return state.usernameError ?? AppStrings.usernameTaken;
    }
    return null;
  }

  String? validateName(String? value) =>
      (value?.trim() ?? '').isEmpty ? AppStrings.invalidName : null;

  /// Email is optional: empty is fine, but if typed it must be valid.
  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    return ok ? null : AppStrings.invalidEmail;
  }

  String? validateDob(String? value) =>
      _dob == null ? AppStrings.invalidDob : null;

  // ---------------- Actions ----------------

  Future<void> pickDob(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null) return;
    _dob = picked;
    dobController.text = _displayDate(picked);
    formKey.currentState?.validate();
  }

  /// Continue button -> PUT /me -> dashboard.
  Future<void> submit() async {
    if (state.isLoading) return;

    // Pressed Continue before the debounce finished -> check now and wait.
    if (state.usernameStatus == UsernameStatus.checking) {
      _usernameDebounce?.cancel();
      await _checkUsername(usernameController.text.trim());
      if (!ref.mounted) return;
    }
    if (!(formKey.currentState?.validate() ?? false)) return;

    state = state.copyWith(isLoading: true);
    final result = await ref
        .read(authRepoProvider)
        .updateMe(
          username: usernameController.text.trim(),
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          dob: _apiDate(_dob!),
        );
    if (!ref.mounted) return;

    state = state.copyWith(isLoading: false);
    result.fold((user) {
      MessageUtils().showSuccessMessage(user.message);
      ref.read(authProvider.notifier).onProfileCreated(user); // -> dashboard
    }, (error) => MessageUtils().showErrorMessage(error.message));
  }

  /// "Add photo" tile. No upload API yet.
  void onAddPhoto() => MessageUtils().showSnackbar(AppStrings.photoComingSoon);

  /// Back arrow: the user is signed in but has no profile yet,
  /// so going back means logging out.
  void back() => ref.read(authProvider.notifier).logout();

  String _two(int n) => n.toString().padLeft(2, '0');

  /// 12/07/2000 (what the user sees, as in the design)
  String _displayDate(DateTime d) =>
      '${_two(d.month)}/${_two(d.day)}/${d.year}';

  /// 2000-12-07 (what the API expects)
  String _apiDate(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
}

final createProfileProvider =
    NotifierProvider.autoDispose<CreateProfileNotifier, CreateProfileState>(
      CreateProfileNotifier.new,
    );
