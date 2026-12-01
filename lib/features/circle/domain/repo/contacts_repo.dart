import 'dart:math' show Random, min;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_error.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/security/token_storage.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/utils/json_utils.dart';
import '../../models/circle_person.dart';
import '../services/contacts_api_service.dart';

/// REPO for "Sync contacts". Never throws.
///
/// The server only ever gets phone numbers. It returns the matched number
/// with each user, and the app puts the phonebook name on it
/// ([ContactMatches.label]).
abstract class ContactsRepo {
  /// Sends the numbers (full the first time, then only the changes) and
  /// returns who is on CardCircle, labelled with the phonebook names.
  Future<Either<ContactMatches, ApiError>> sync(List<PhoneContact> contacts);

  /// Contacts permission turned off: delete the numbers on the server and
  /// forget the sync on the device. No-op when nothing was synced.
  Future<Either<bool, ApiError>> forget();

  /// A sync finished on this device for this login.
  Future<bool> hasSynced();
}

class ApiContactsRepo implements ContactsRepo {
  ApiContactsRepo(this._service, this._storage);
  final ContactsApiService _service;
  final TokenStorage _storage;

  static const _batchSize = 1000; // numbers per request
  static const _syncReset = 'SYNC_RESET';

  @override
  Future<bool> hasSynced() async => (await _storage.contactsSyncToken) != null;

  @override
  Future<Either<ContactMatches, ApiError>> sync(
    List<PhoneContact> contacts,
  ) async {
    final pushed = await _push({for (final c in contacts) c.phone});
    if (pushed.isRight) return Either.right(pushed.getRight());

    // Always the matches endpoint: it also has people who joined CardCircle
    // after the last sync.
    return apiCall(
      _service.getMatches,
      (json) => ContactMatches.label(
        contacts,
        listOf(dataOf(json), 'data').map(ContactMatch.fromJson).toList(),
      ),
    );
  }

  @override
  Future<Either<bool, ApiError>> forget() async {
    if (!await hasSynced()) return Either.left(true);
    final result = await apiCall(_service.deleteAll, (_) => true);
    // Kept on failure, so the next check tries the delete again.
    if (result.isLeft) await _storage.clearContactsSync();
    return result;
  }

  /// Delta when there is a saved token, full otherwise (or on SYNC_RESET).
  Future<Either<bool, ApiError>> _push(Set<String> phones) async {
    final token = await _storage.contactsSyncToken;
    if (token != null) {
      final result = await _delta(token, phones);
      if (result.isLeft || result.getRight().code != _syncReset) return result;
    }
    return _full(phones);
  }

  Future<Either<bool, ApiError>> _delta(
    String token,
    Set<String> phones,
  ) async {
    final synced = await _storage.contactsSyncedPhones;
    final changes = [
      for (final p in phones.difference(synced)) (p, true),
      for (final p in synced.difference(phones)) (p, false),
    ];
    if (changes.isEmpty) return Either.left(true);

    for (var i = 0; i < changes.length; i += _batchSize) {
      final batch = changes.sublist(i, min(i + _batchSize, changes.length));
      final result = await _send({
        'mode': 'delta',
        'syncToken': token,
        'add': [
          for (final (p, add) in batch)
            if (add) p,
        ],
        'remove': [
          for (final (p, add) in batch)
            if (!add) p,
        ],
      });
      if (result.isRight) {
        // Part of the changes may be on the server: start over with a full
        // sync next time instead of guessing.
        if (i > 0) await _storage.clearContactsSync();
        return Either.right(result.getRight());
      }
      token = result.getLeft();
    }
    await _storage.saveContactsSync(token, phones);
    return Either.left(true);
  }

  /// Batches of [_batchSize], one syncId; the last one has done: true.
  Future<Either<bool, ApiError>> _full(Set<String> phones) async {
    final list = phones.toList();
    final syncId = _uuidV4();
    String? token;
    var i = 0;
    do {
      final end = min(i + _batchSize, list.length);
      final result = await _send({
        'mode': 'full',
        'syncId': syncId,
        'add': list.sublist(i, end),
        'done': end == list.length,
      });
      if (result.isRight) return Either.right(result.getRight());
      token = result.getLeft();
      i = end;
    } while (i < list.length);

    if (token.isEmpty) return Either.right(ApiError.somethingWrong);
    await _storage.saveContactsSync(token, phones);
    return Either.left(true);
  }

  /// One POST; returns the new syncToken ('' when the batch has none).
  Future<Either<String, ApiError>> _send(Map<String, dynamic> body) => apiCall(
    () => _service.sync(body),
    (json) => JsonUtils.toStr(dataOf(json)['syncToken']) ?? '',
  );

  static String _uuidV4() {
    final random = Random.secure();
    final b = List<int>.generate(16, (_) => random.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40; // version 4
    b[8] = (b[8] & 0x3f) | 0x80; // RFC 4122 variant
    final hex = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

final contactsRepoProvider = Provider<ContactsRepo>((ref) {
  return ApiContactsRepo(
    ref.read(contactsApiServiceProvider),
    ref.read(tokenStorageProvider),
  );
});
