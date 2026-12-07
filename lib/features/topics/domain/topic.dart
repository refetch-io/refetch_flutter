/// A free-form label the enhancement function gives stories ("AI"), as in
/// the web's `src/lib/topics.ts`.
class Topic {
  const Topic({
    required this.key,
    required this.label,
    required this.articleCount,
  });

  final String key;
  final String label;
  final int articleCount;

  factory Topic.fromRow(Map<String, dynamic> row) => Topic(
    key: '${row['topicKey'] ?? ''}',
    label: topicDisplayLabel('${row['topicLabel'] ?? row['topicKey'] ?? ''}'),
    articleCount: row['articleCount'] is num
        ? (row['articleCount'] as num).toInt()
        : 0,
  );
}

/// URL key for a topic, normalised like `functions/topic-stats`.
String topicKey(String raw) {
  final key = raw
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), '-')
      .replaceAll(RegExp(r'[^a-z0-9-]'), '')
      .replaceAll(RegExp(r'-+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
  return key.length > 80 ? key.substring(0, 80) : key;
}

/// Labels come in any case ("security"); show them capitalised.
String topicDisplayLabel(String label) {
  final trimmed = label.trim();
  if (trimmed.isEmpty) return trimmed;
  return trimmed[0].toUpperCase() + trimmed.substring(1);
}

String labelFromKey(String key) => key.replaceAll('-', ' ');

/// Spellings a story may store for the same topic.
List<String> topicLabelVariants(String label) {
  final base = label.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (base.isEmpty) return const [];
  final lower = base.toLowerCase();
  final title = lower.replaceAllMapped(
    RegExp(r'(^|[\s-])(\p{L})', unicode: true),
    (m) => '${m[1]}${m[2]!.toUpperCase()}',
  );
  final sentence = lower[0].toUpperCase() + lower.substring(1);
  return {base, lower, title, sentence, base.toUpperCase()}.toList();
}
