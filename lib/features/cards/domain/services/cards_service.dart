import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_constants.dart' show AppConstants;
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the API and returns the JSON.
/// TODO: confirm the Gmail request / response shapes with the backend.
class CardsService {
  CardsService(this._dio);
  final Dio _dio;

  /// GET /me/cards -> data: { "data": [{ "card": {...}, "nickname", "addedAt" }] }
  Future<Map<String, dynamic>> getMyCards() async {
    final response = await _dio.get(ApiEndpoints.myCards);
    return response.data as Map<String, dynamic>;
  }

  /// POST /me/cards  body: { "cardIds": [135] }
  /// -> data: { "added": [135], "alreadyHeld": [], "data": [...] }
  Future<Map<String, dynamic>> addCards(List<int> cardIds) async {
    final response = await _dio.post(
      ApiEndpoints.myCards,
      data: {'cardIds': cardIds},
    );
    return response.data as Map<String, dynamic>;
  }

  /// DELETE /me/cards/{id}
  Future<Map<String, dynamic>> removeCard(String cardId) async {
    final response = await _dio.delete(ApiEndpoints.myCard(cardId));
    return response.data as Map<String, dynamic>;
  }

  /// GET /cards/search?q=HDFC&limit=20
  /// -> data: { "data": [{ "name", "issuer", "options": [...] }] }
  Future<Map<String, dynamic>> searchCards(
    String query, {
    int limit = AppConstants.cardSearchLimit,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.cardSearch,
      queryParameters: {'q': query, 'limit': limit},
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
