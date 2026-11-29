import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the API and returns the JSON.
/// TODO: confirm request / response shapes with the backend.
class CardsService {
  CardsService(this._dio);
  final Dio _dio;

  /// -> data: { "cards": [CreditCard] }
  Future<Map<String, dynamic>> getMyCards() async {
    final response = await _dio.get(ApiEndpoints.myCards);
    return response.data as Map<String, dynamic>;
  }

  /// body: { "cards": [{ cardId, network, variant, source }] }
  /// -> data: { "cards": [CreditCard] }
  Future<Map<String, dynamic>> saveMyCards(
    List<Map<String, dynamic>> cards,
  ) async {
    final response = await _dio.put(
      ApiEndpoints.myCards,
      data: {'cards': cards},
    );
    return response.data as Map<String, dynamic>;
  }

  /// -> data: { "cards": [CreditCard] }
  Future<Map<String, dynamic>> searchCatalog(String query) async {
    final response = await _dio.get(
      ApiEndpoints.cardCatalog,
      queryParameters: {'q': query},
    );
    return response.data as Map<String, dynamic>;
  }

  /// body: { "authCode": "GOOGLE_SERVER_AUTH_CODE" } -> data: GmailImport
  Future<Map<String, dynamic>> connectGmail(String authCode) async {
    final response = await _dio.post(
      ApiEndpoints.gmailConnect,
      data: {'authCode': authCode},
    );
    return response.data as Map<String, dynamic>;
  }

  /// -> data: GmailImport
  Future<Map<String, dynamic>> getGmailImport() async {
    final response = await _dio.get(ApiEndpoints.gmailImport);
    return response.data as Map<String, dynamic>;
  }

  /// Push notification when the import finishes.
  Future<Map<String, dynamic>> notifyWhenGmailDone() async {
    final response = await _dio.post(ApiEndpoints.gmailNotify);
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> disconnectGmail() async {
    final response = await _dio.delete(ApiEndpoints.gmail);
    return response.data as Map<String, dynamic>;
  }
}

final cardsServiceProvider = Provider<CardsService>((ref) {
  return CardsService(ref.read(dioProvider));
});
