/// GET /users/username-available
///   data: { username, available, reason?, suggestions: [] }
class UsernameCheck {
  const UsernameCheck({
    required this.username,
    required this.available,
    this.reason,
    this.suggestions = const [],
  });

  final String username;
  final bool available;
  final String? reason; // "This username is taken"
  final List<String> suggestions;

  factory UsernameCheck.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? {};
    return UsernameCheck(
      username: data['username']?.toString() ?? '',
      available: data['available'] == true,
      reason: data['reason']?.toString(),
      suggestions: (data['suggestions'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
