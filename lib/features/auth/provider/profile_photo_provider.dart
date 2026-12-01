import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/utils/message_utils.dart';
import '../../home/provider/journey_provider.dart';
import '../domain/repo/auth_repo.dart';
import 'auth_provider.dart';

class ProfilePhotoState {
  const ProfilePhotoState({this.isLoading = false, this.localPath});

  final bool isLoading; // spinner on the photo while uploading / removing
  final String? localPath; // picked file, shown instantly while uploading

  ProfilePhotoState copyWith({bool? isLoading, String? localPath}) =>
      ProfilePhotoState(
        isLoading: isLoading ?? this.isLoading,
        localPath: localPath ?? this.localPath,
      );
}

/// Profile photo: pick from GALLERY only -> PUT /me/photo, or DELETE /me/photo.
/// The photo URL itself lives in authProvider.user.photoUrl.
class ProfilePhotoNotifier extends Notifier<ProfilePhotoState> {
  final _picker = ImagePicker();

  @override
  ProfilePhotoState build() => const ProfilePhotoState();

  /// Open the gallery, then upload the chosen image.
  Future<void> pickFromGallery() async {
    if (state.isLoading) return;

    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: ImageSource.gallery,
        // Smaller upload: max 1080px, JPEG quality 85.
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
        requestFullMetadata: false, // no location/EXIF permission needed
      );
    } on PlatformException {
      MessageUtils().showErrorMessage(AppStrings.photoAccessDenied);
      return;
    }
    if (file == null || !ref.mounted) return; // user cancelled

    state = ProfilePhotoState(isLoading: true, localPath: file.path);
    final bytes = await file.readAsBytes();
    final result = await ref
        .read(authRepoProvider)
        .uploadPhoto(bytes: bytes, contentType: _contentType(file));
    if (!ref.mounted) return;

    result.fold(
      (user) {
        ref.read(authProvider.notifier).updateUser(user); // new photoUrl
        state = const ProfilePhotoState();
        ref
            .read(journeyProvider.notifier)
            .markSeen(JourneyFeature.profilePhoto);
        MessageUtils().showSuccessMessage(user.message);
      },
      (error) {
        state = const ProfilePhotoState(); // drop the preview
        MessageUtils().showErrorMessage(error.message);
      },
    );
  }

  /// DELETE /me/photo
  Future<void> removePhoto() async {
    if (state.isLoading) return;
    state = const ProfilePhotoState(isLoading: true);

    final result = await ref.read(authRepoProvider).deletePhoto();
    if (!ref.mounted) return;

    state = const ProfilePhotoState();
    result.fold((user) {
      ref.read(authProvider.notifier).updateUser(user); // photoUrl = null
      MessageUtils().showSuccessMessage(user.message);
    }, (error) => MessageUtils().showErrorMessage(error.message));
  }

  /// "image/jpeg", "image/png", ... from the picked file.
  String _contentType(XFile file) {
    if (file.mimeType != null && file.mimeType!.startsWith('image/')) {
      return file.mimeType!;
    }
    final ext = file.path.split('.').last.toLowerCase();
    return switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' || 'heif' => 'image/heic',
      _ => 'image/jpeg',
    };
  }
}

final profilePhotoProvider =
    NotifierProvider<ProfilePhotoNotifier, ProfilePhotoState>(
      ProfilePhotoNotifier.new,
    );
