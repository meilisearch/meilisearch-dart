import '../annotations.dart';
import 'embedder.dart';
import 'faceting.dart';
import 'pagination.dart';
import 'typo_tolerance.dart';

class IndexSettings {
  IndexSettings({
    this.synonyms,
    this.stopWords,
    this.rankingRules,
    this.filterableAttributes,
    this.distinctAttribute,
    this.sortableAttributes,
    this.searchableAttributes,
    this.displayedAttributes,
    this.typoTolerance,
    this.pagination,
    this.faceting,
    this.searchCutoffMs,
    this.separatorTokens,
    this.nonSeparatorTokens,
    this.embedders,
  });

  static const allAttributes = <String>['*'];

  /// List of associated words treated similarly
  Map<String, List<String>>? synonyms;

  /// List of words ignored by Meilisearch when present in search queries
  List<String>? stopWords;

  /// List of ranking rules sorted by order of importance
  List<String>? rankingRules;

  /// List of tokens that will be considered as word separators by Meilisearch.
  List<String>? separatorTokens;

  /// List of tokens that will not be considered as word separators by Meilisearch.
  List<String>? nonSeparatorTokens;

  /// Attributes to use in [filters](https://www.meilisearch.com/docs/reference/api/search#filter)
  List<String>? filterableAttributes;

  /// Search returns documents with distinct (different) values of the given field
  String? distinctAttribute;

  /// Fields in which to search for matching query words sorted by order of importance
  List<String>? searchableAttributes;

  /// Fields displayed in the returned documents
  List<String>? displayedAttributes;

  /// List of attributes by which to sort results
  List<String>? sortableAttributes;

  /// Customize typo tolerance feature.
  TypoTolerance? typoTolerance;

  ///Customize pagination feature.
  Pagination? pagination;

  ///Customize faceting feature.
  Faceting? faceting;

  /// Maximum time in milliseconds a search can take before returning partial
  /// results. When reading settings, `null` means the cutoff is disabled.
  /// [toMap] omits this field when it is `null`, so updating settings with a
  /// `null` value leaves the cutoff unchanged. Use `updateSearchCutoffMs(null)`
  /// or `resetSearchCutoffMs()` to clear it.
  @RequiredMeiliServerVersion('1.8.0')
  int? searchCutoffMs;

  /// Set of embedders
  @RequiredMeiliServerVersion('1.6.0')
  Map<String, Embedder>? embedders;

  // Unset fields are not sent: `updateSettings` is a PATCH, so null would reset them.
  Map<String, Object?> toMap() => <String, Object?>{
        'synonyms': synonyms,
        'stopWords': stopWords,
        'rankingRules': rankingRules,
        'filterableAttributes': filterableAttributes,
        'distinctAttribute': distinctAttribute,
        'searchableAttributes': searchableAttributes,
        'displayedAttributes': displayedAttributes,
        'sortableAttributes': sortableAttributes,
        'typoTolerance': typoTolerance?.toMap(),
        'pagination': pagination?.toMap(),
        'faceting': faceting?.toMap(),
        'searchCutoffMs': searchCutoffMs,
        'separatorTokens': separatorTokens,
        'nonSeparatorTokens': nonSeparatorTokens,
        'embedders': embedders?.map((k, v) => MapEntry(k, v.toMap())),
      }..removeWhere((_, value) => value == null);

  factory IndexSettings.fromMap(Map<String, Object?> map) {
    final typoTolerance = map['typoTolerance'];
    final pagination = map['pagination'];
    final faceting = map['faceting'];
    final synonyms = map['synonyms'];
    final stopWords = map['stopWords'];
    final rankingRules = map['rankingRules'];
    final filterableAttributes = map['filterableAttributes'];
    final searchableAttributes = map['searchableAttributes'];
    final displayedAttributes = map['displayedAttributes'];
    final sortableAttributes = map['sortableAttributes'];
    final separatorTokens = map['separatorTokens'];
    final nonSeparatorTokens = map['nonSeparatorTokens'];
    final embedders = map['embedders'];

    return IndexSettings(
      synonyms: synonyms is Map<String, Object?>
          ? synonyms
              .cast<String, List<Object?>>()
              .map((key, value) => MapEntry(key, value.cast<String>()))
          : null,
      stopWords:
          stopWords is List<Object?> ? stopWords.cast<String>().toList() : null,
      rankingRules:
          rankingRules is List<Object?> ? rankingRules.cast<String>() : null,
      filterableAttributes: filterableAttributes is List<Object?>
          ? filterableAttributes.cast<String>()
          : null,
      distinctAttribute: map['distinctAttribute'] as String?,
      searchableAttributes: searchableAttributes is List<Object?>
          ? searchableAttributes.cast<String>()
          : allAttributes,
      displayedAttributes: displayedAttributes is List<Object?>
          ? displayedAttributes.cast<String>()
          : allAttributes,
      sortableAttributes: sortableAttributes is List<Object?>
          ? sortableAttributes.cast<String>()
          : null,
      typoTolerance: typoTolerance is Map<String, Object?>
          ? TypoTolerance.fromMap(typoTolerance)
          : null,
      pagination: pagination is Map<String, Object?>
          ? Pagination.fromMap(pagination)
          : null,
      faceting:
          faceting is Map<String, Object?> ? Faceting.fromMap(faceting) : null,
      searchCutoffMs: map['searchCutoffMs'] as int?,
      nonSeparatorTokens: nonSeparatorTokens is List<Object?>
          ? nonSeparatorTokens.cast<String>()
          : null,
      separatorTokens: separatorTokens is List<Object?>
          ? separatorTokens.cast<String>()
          : null,
      embedders: embedders is Map<String, Object?>
          ? embedders.map((k, v) =>
              MapEntry(k, Embedder.fromMap(v as Map<String, Object?>)))
          : null,
    );
  }
}
