import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the API and returns the JSON.
/// TODO: confirm request / response shapes with the backend.
class BestCardService {
  BestCardService(this._dio);
  final Dio _dio;

  /// Empty [query] -> popular stores.
  /// -> data: { "matches": [StoreMatch] }
  Future<Map<String, dynamic>> getBestCards(String query) async {
    final response = await _dio.get(
      ApiEndpoints.bestCard,
      queryParameters: {if (query.isNotEmpty) 'q': query},
    );
    return response.data as Map<String, dynamic>;
  }
}

final bestCardServiceProvider = Provider<BestCardService>((ref) {
  return BestCardService(ref.read(dioProvider));
});
