import 'package:meilisearch/src/annotations.dart';

@RequiredMeiliServerVersion('1.58.0')
class WordPosition {
  /// Whether word positions are computed at indexing time.
  ///
  /// Disabling this speeds up indexing but skips the `wordPosition` ranking
  /// rule and degrades exactness. The server default is `true`.
  final bool? enabled;

  const WordPosition({this.enabled});

  Map<String, dynamic> toMap() {
    return {'enabled': enabled};
  }

  factory WordPosition.fromMap(Map<String, dynamic> map) {
    return WordPosition(enabled: map['enabled'] as bool?);
  }
}
