import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the API and returns the JSON.
/// TODO: confirm request / response shapes with the backend.
class CircleService {
  CircleService(this._dio);
  final Dio _dio;

  /// body: { "contacts": [{ name, phone }] } -> data: ContactMatches
  Future<Map<String, dynamic>> matchContacts(
    List<Map<String, dynamic>> contacts,
  ) async {
    final response = await _dio.post(
      ApiEndpoints.contactsMatch,
      data: {'contacts': contacts},
    );
    return response.data as Map<String, dynamic>;
  }

  /// -> data: { "users": [CirclePerson] }
  Future<Map<String, dynamic>> searchUsers(String query) async {
    final response = await _dio.get(
      ApiEndpoints.usersSearch,
      queryParameters: {'q': query},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> sendFollowRequest(String userId) async {
    final response = await _dio.post(
      ApiEndpoints.followRequests,
      data: {'userId': userId},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> cancelFollowRequest(String userId) async {
    final response = await _dio.delete(
      '${ApiEndpoints.followRequests}/$userId',
    );
    return response.data as Map<String, dynamic>;
  }

  /// -> data: CircleSummary
  Future<Map<String, dynamic>> getSummary() async {
    final response = await _dio.get(ApiEndpoints.circleSummary);
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> completeSetup() async {
    final response = await _dio.post(ApiEndpoints.circleSetupDone);
    return response.data as Map<String, dynamic>;
  }

  /// -> data: { "url": "https://cardcircle.app/i/abc123" }
  Future<Map<String, dynamic>> getInviteLink() async {
    final response = await _dio.get(ApiEndpoints.inviteLink);
    return response.data as Map<String, dynamic>;
  }
}

final circleServiceProvider = Provider<CircleService>((ref) {
  return CircleService(ref.read(dioProvider));
});
