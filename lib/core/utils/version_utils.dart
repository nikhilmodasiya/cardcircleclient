/// Compares app versions like "1.0.1+1" (name + optional build number).
class VersionUtils {
  /// < 0 if [a] is older than [b], 0 if equal, > 0 if newer.
  /// "1.0.1" == "1.0.1+0"; missing parts count as 0 ("1.2" == "1.2.0").
  static int compare(String a, String b) {
    final pa = _parts(a);
    final pb = _parts(b);
    final len = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < len; i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }

  static bool isOlder(String current, String latest) =>
      compare(current, latest) < 0;

  /// "1.0.1+7" -> [1, 0, 1, 7]. The build number is always the 4th slot so
  /// "1.2+5" doesn't compare its build against a patch number.
  static List<int> _parts(String v) {
    final split = v.trim().split('+');
    final name = split.first
        .split('.')
        .map((p) => int.tryParse(p.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    while (name.length < 3) {
      name.add(0);
    }
    final build = split.length > 1 ? int.tryParse(split[1].trim()) ?? 0 : 0;
    return [...name.take(3), build];
  }

  static bool isValid(String v) => RegExp(r'\d').hasMatch(v);
}
