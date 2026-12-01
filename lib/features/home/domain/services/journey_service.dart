import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the API and returns the JSON.
class JourneyService {
  JourneyService(this._dio);
  final Dio _dio;

  /// GET /me/journey -> data: Journey (setup steps, features, ...)
  Future<Map<String, dynamic>> getJourney() async {
    final response = await _dio.get(ApiEndpoints.journey);
    return response.data as Map<String, dynamic>;
  }

  /// POST /me/journey/marks
  /// body: { "marks": [{ "key": "news", "state": "seen" }] } -> data: Journey
  Future<Map<String, dynamic>> mark(List<Map<String, String>> marks) async {
    final response = await _dio.post(
      ApiEndpoints.journeyMarks,
      data: {'marks': marks},
    );
    return response.data as Map<String, dynamic>;
  }
}

final journeyServiceProvider = Provider<JourneyService>((ref) {
  return JourneyService(ref.read(dioProvider));
});
