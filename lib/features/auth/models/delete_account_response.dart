/// POST /auth/delete-account  ->  data: { scheduledFor, cancelBy }
class DeleteAccountResponse {
  const DeleteAccountResponse({
    required this.message,
    this.scheduledFor,
    required this.cancelBy,
  });

  final String message;
  final DateTime? scheduledFor;
  final String cancelBy; // "Log in again before this date to keep your account"

  factory DeleteAccountResponse.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? {};
    return DeleteAccountResponse(
      message: json['message']?.toString() ?? '',
      scheduledFor: DateTime.tryParse(data['scheduledFor']?.toString() ?? ''),
      cancelBy: data['cancelBy']?.toString() ?? '',
    );
  }
}
