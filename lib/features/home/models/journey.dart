import '../../../core/utils/json_utils.dart';

/// GET /me/journey -> data:
/// {
///   "next": "home",
///   "onboarding": { "step": "done", "completedAt": "..." },
///   "setup": { "done", "total", "complete", "dismissed", "steps": [JourneyStep] },
///   "features": [JourneyFeature],
///   "unexploredCount": 10
/// }
class Journey {
  const Journey({
    this.next,
    this.onboarding = const JourneyOnboarding(),
    this.setup = const JourneySetup(),
    this.features = const [],
    this.unexploredCount = 0,
  });

  final String? next; // screen the server wants next, e.g. "home"
  final JourneyOnboarding onboarding;
  final JourneySetup setup; // Home "Let's set up your CardCircle"
  final List<JourneyFeature> features;
  final int unexploredCount;

  /// [json] is `data`.
  factory Journey.fromJson(Map<String, dynamic> json) => Journey(
    next: JsonUtils.toStr(json['next']),
    onboarding: JourneyOnboarding.fromJson(_map(json['onboarding'])),
    setup: JourneySetup.fromJson(_map(json['setup'])),
    features: _maps(json['features']).map(JourneyFeature.fromJson).toList(),
    unexploredCount: JsonUtils.toInt(json['unexploredCount']),
  );
}

class JourneyOnboarding {
  const JourneyOnboarding({this.step, this.completedAt});

  final String? step; // "done" when finished
  final DateTime? completedAt;

  bool get isDone => step == 'done';

  factory JourneyOnboarding.fromJson(Map<String, dynamic> json) =>
      JourneyOnboarding(
        step: JsonUtils.toStr(json['step']),
        completedAt: _date(json['completedAt']),
      );
}

class JourneySetup {
  const JourneySetup({
    this.done = 0,
    this.total = 0,
    this.complete = false,
    this.dismissed = false,
    this.steps = const [],
  });

  final int done;
  final int total;
  final bool complete; // every step done
  final bool dismissed; // "You're all set" banner closed
  final List<JourneyStep> steps;

  /// Step by key ([JourneyStep.cards] / [JourneyStep.circle]), null if missing.
  JourneyStep? step(String key) {
    for (final s in steps) {
      if (s.key == key) return s;
    }
    return null;
  }

  factory JourneySetup.fromJson(Map<String, dynamic> json) => JourneySetup(
    done: JsonUtils.toInt(json['done']),
    total: JsonUtils.toInt(json['total']),
    complete: json['complete'] == true,
    dismissed: json['dismissed'] == true,
    steps: _maps(json['steps']).map(JourneyStep.fromJson).toList(),
  );
}

/// { "key": "cards", "status": "done" | "skipped" | "pending",
///   "count": 4, "at": "..." }
class JourneyStep {
  const JourneyStep({
    required this.key,
    this.isDone = false,
    this.isSkipped = false,
    this.count = 0,
    this.at,
  });

  static const String cards = 'cards'; // Step 1 "Add your cards"
  static const String circle = 'circle'; // Step 2 "Build your circle"

  final String key;
  final bool isDone; // status "done"
  final bool isSkipped; // status "skipped" (user tapped Skip)
  final int count; // cards added / people in the circle
  final DateTime? at; // when it was done

  factory JourneyStep.fromJson(Map<String, dynamic> json) => JourneyStep(
    key: JsonUtils.toStr(json['key']) ?? '',
    isDone: json['status'] == 'done',
    isSkipped: json['status'] == 'skipped',
    count: JsonUtils.toInt(json['count']),
    at: _date(json['at']),
  );
}

/// { "key": "best_card", "status": "unexplored" | "explored", "at": ... }
class JourneyFeature {
  const JourneyFeature({required this.key, this.isExplored = false, this.at});

  // Keys the server knows (GET /me/journey "features").
  static const String bestCard = 'best_card'; // searched a bill
  static const String bestCardCircle = 'best_card_circle';
  static const String gmailImport = 'gmail_import'; // connected Gmail
  static const String contactsSync = 'contacts_sync'; // synced contacts
  static const String inviteSent = 'invite_sent'; // sent a WhatsApp invite
  static const String groups = 'groups';
  static const String spendCategories = 'spend_categories';
  static const String profilePhoto = 'profile_photo'; // uploaded a photo
  static const String cardVisibility = 'card_visibility';
  static const String notifPrefs = 'notif_prefs';
  static const String news = 'news'; // opened the News tab
  static const String community = 'community'; // opened the Community tab

  final String key;
  final bool isExplored;
  final DateTime? at;

  factory JourneyFeature.fromJson(Map<String, dynamic> json) => JourneyFeature(
    key: JsonUtils.toStr(json['key']) ?? '',
    isExplored: json['status'] == 'explored',
    at: _date(json['at']),
  );
}

/// One item of POST /me/journey/marks: { "key": "news", "state": "seen" }.
///   feature seen:        (JourneyFeature.news, seen)
///   circle step:         (JourneyStep.circle, done | skipped)
///   setup panel closed:  (setupPanel, dismissed)
class JourneyMark {
  const JourneyMark(this.key, {this.state = seen});

  static const String setupPanel = 'setup_panel'; // Home setup / all-set card

  static const String seen = 'seen';
  static const String done = 'done';
  static const String skipped = 'skipped';
  static const String dismissed = 'dismissed';

  final String key; // a [JourneyFeature] / [JourneyStep] key, or [setupPanel]
  final String state;

  Map<String, String> toJson() => {'key': key, 'state': state};
}

Map<String, dynamic> _map(Object? v) =>
    (v as Map?)?.cast<String, dynamic>() ?? {};

List<Map<String, dynamic>> _maps(Object? v) => ((v as List?) ?? const [])
    .whereType<Map>()
    .map((e) => e.cast<String, dynamic>())
    .toList();

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
