import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_error.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/utils/either.dart';
import '../../models/journey.dart';
import '../services/journey_service.dart';

/// REPO for the user's journey (Home setup steps). Never throws.
abstract class JourneyRepo {
  Future<Either<Journey, ApiError>> getJourney();

  /// Tell the server the user saw / used something. Returns the new journey.
  Future<Either<Journey, ApiError>> mark(List<JourneyMark> marks);
}

class ApiJourneyRepo implements JourneyRepo {
  ApiJourneyRepo(this._service);
  final JourneyService _service;

  @override
  Future<Either<Journey, ApiError>> getJourney() =>
      apiCall(_service.getJourney, _journey);

  @override
  Future<Either<Journey, ApiError>> mark(List<JourneyMark> marks) => apiCall(
    () => _service.mark(marks.map((m) => m.toJson()).toList()),
    _journey,
  );

  static Journey _journey(Map<String, dynamic> json) =>
      Journey.fromJson(dataOf(json));
}

final journeyRepoProvider = Provider<JourneyRepo>((ref) {
  return ApiJourneyRepo(ref.read(journeyServiceProvider));
});
