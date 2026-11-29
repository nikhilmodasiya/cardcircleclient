import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock_people.dart';
import '../../models/circle_person.dart';

/// Reads the phone's contacts. Returns null when permission is denied.
///
/// TODO: real implementation:
///   1. add `flutter_contacts` to pubspec.yaml
///   2. iOS Info.plist: NSContactsUsageDescription
///      Android manifest: android.permission.READ_CONTACTS
///   3. FlutterContacts.requestPermission(readonly: true), then
///      FlutterContacts.getContacts(withProperties: true) and map every
///      phone number to a PhoneContact.
class ContactsService {
  Future<List<PhoneContact>?> readContacts() async => MockPeople.phoneContacts;
}

final contactsServiceProvider = Provider<ContactsService>(
  (ref) => ContactsService(),
);
