import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the contacts API and returns the JSON.
/// Sends phone numbers only, never contact names.
class ContactsApiService {
  ContactsApiService(this._dio);
  final Dio _dio;

  /// POST /me/contacts/sync
  /// full:  { mode: "full", syncId, add: [e164], done }
  /// delta: { mode: "delta", syncToken, add: [e164], remove: [e164] }
  /// -> data: { accepted, total, syncToken, matches: [ContactMatch] }
  /// 409 SYNC_RESET -> the server lost the delta base: send a full sync.
  Future<Map<String, dynamic>> sync(Map<String, dynamic> body) async {
    final response = await _dio.post(ApiEndpoints.contactsSync, data: body);
    return response.data as Map<String, dynamic>;
  }

  /// GET /me/contacts/matches -> data: { data: [ContactMatch] }
  Future<Map<String, dynamic>> getMatches() async {
    final response = await _dio.get(ApiEndpoints.contactsMatches);
    return response.data as Map<String, dynamic>;
  }

  /// DELETE /me/contacts (contacts permission turned off).
  Future<Map<String, dynamic>> deleteAll() async {
    final response = await _dio.delete(ApiEndpoints.contacts);
    // May answer with an empty body (204).
    return response.data is Map<String, dynamic>
        ? response.data as Map<String, dynamic>
        : {'success': true};
  }
}

final contactsApiServiceProvider = Provider<ContactsApiService>((ref) {
  return ContactsApiService(ref.read(dioProvider));
});
