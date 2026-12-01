import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/phone_utils.dart';
import '../../models/circle_person.dart';

/// What happened when we asked for the address book.
enum ContactsAccess {
  granted,
  denied, // can ask again
  blocked, // "Don't ask again" / denied on iOS: only Settings can fix it
}

/// Reads the phone's contacts (flutter_contacts).
class ContactsService {
  /// Asks for permission if needed ([ask] false: only checks, no prompt),
  /// then reads every contact's numbers. One [PhoneContact] per unique number
  /// (E.164; a number under two contacts keeps the first), sorted by name.
  /// [ContactsAccess.granted] also covers iOS 18 "limited" access.
  Future<(ContactsAccess, List<PhoneContact>)> readContacts({
    bool ask = true,
  }) async {
    final status = ask
        ? await FlutterContacts.permissions.request(PermissionType.read)
        : await FlutterContacts.permissions.check(PermissionType.read);
    switch (status) {
      case PermissionStatus.granted || PermissionStatus.limited:
        break;
      case PermissionStatus.permanentlyDenied || PermissionStatus.restricted:
        return (ContactsAccess.blocked, const <PhoneContact>[]);
      case PermissionStatus.denied || PermissionStatus.notDetermined:
        return (ContactsAccess.denied, const <PhoneContact>[]);
    }

    final contacts = await FlutterContacts.getAll(
      properties: {ContactProperty.phone},
    );
    final seen = <String>{};
    final result = <PhoneContact>[];
    for (final c in contacts) {
      for (final p in c.phones) {
        final phone = PhoneUtils.normalize(p.normalizedNumber ?? p.number);
        if (phone == null || !seen.add(phone)) continue;
        result.add(
          PhoneContact(name: c.displayName?.trim() ?? '', phone: phone),
        );
      }
    }
    result.sort(
      (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
    );
    return (ContactsAccess.granted, result);
  }

  /// System settings for this app (after "Don't ask again").
  Future<void> openSettings() => FlutterContacts.permissions.openSettings();
}

final contactsServiceProvider = Provider<ContactsService>(
  (ref) => ContactsService(),
);
