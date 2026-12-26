import 'package:dio/dio.dart';
import 'package:meilisearch/meilisearch.dart';
import 'package:test/test.dart';

void main() {
  const inlineRule = <String, Object?>{
    'uid': 'user-likes-batman',
    'actions': <String, Object?>{
      'scale': <Object?>[
        <String, Object?>{
          'filter': 'hero = batman AND release_time = fresh',
          'weight': 1.2,
        },
      ],
    },
  };

  const outcomes = <String, Object?>{
    'satisfiesActiveCondition': true,
    'satisfiesQueryWordsCondition': <String, Object?>{
      'missingWord': <String, Object?>{'word': 'pants'},
    },
    'satisfiesFilterCondition': <String, Object?>{
      'missingConstraintOnField': <String, Object?>{'field': 'stock_intent'},
    },
  };

  group('inlineRule query parameters', () {
    test('SearchQuery includes inlineRule in sparse map', () {
      final map = const SearchQuery(
        inlineRule: inlineRule,
      ).toSparseMap();

      expect(map['inlineRule'], inlineRule);
    });

    test('SearchQuery.copyWith preserves and replaces inlineRule', () {
      const query = SearchQuery(limit: 5, inlineRule: inlineRule);

      expect(query.copyWith(offset: 1).inlineRule, inlineRule);

      final replacement = <String, Object?>{'uid': 'another-rule'};
      expect(query.copyWith(inlineRule: replacement).inlineRule, replacement);
    });

    test('IndexSearchQuery includes inlineRule in sparse map', () {
      const query = IndexSearchQuery(
        indexUid: 'movies',
        query: 'super hero',
        inlineRule: inlineRule,
      );
      final map = query.toSparseMap();

      expect(map['indexUid'], 'movies');
      expect(map['q'], 'super hero');
      expect(map['inlineRule'], inlineRule);
      expect(query.copyWith(limit: 10).inlineRule, inlineRule);
    });

    test('MultiSearchQuery serializes inlineRule inside each query entry', () {
      final sparse = const MultiSearchQuery(
        queries: [
          IndexSearchQuery(
            indexUid: 'products',
            query: 'fashion',
          ),
          IndexSearchQuery(
            indexUid: 'products',
            query: 'fashion',
            inlineRule: inlineRule,
          ),
        ],
      ).toSparseMap();

      final queries = sparse['queries'] as List<Object?>;
      expect(queries, hasLength(2));

      final first = queries[0] as Map<String, Object?>;
      expect(first.containsKey('inlineRule'), isFalse);

      final second = queries[1] as Map<String, Object?>;
      expect(second['inlineRule'], inlineRule);
    });
  });

  group('inlineRule requests and metadata', () {
    test('index.search sends inlineRule and parses metadata outcomes',
        () async {
      Map<String, Object?>? requestBody;
      Map<String, Object?>? requestHeaders;

      final client = MeiliSearchClient.withCustomDio(
        'http://unit.test',
        apiKey: 'masterKey',
        interceptors: [
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requestBody = options.data as Map<String, Object?>?;
              requestHeaders = Map<String, Object?>.from(options.headers);
              handler.resolve(
                Response<Map<String, Object?>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, Object?>{
                    'hits': <Object?>[],
                    'query': 'super hero',
                    'processingTimeMs': 1,
                    'limit': 20,
                    'offset': 0,
                    'estimatedTotalHits': 0,
                    'metadata': <String, dynamic>{
                      'queryUid': 'query-1',
                      'indexUid': 'movies',
                      'inlineRuleConditionOutcomes': outcomes,
                    },
                  },
                ),
              );
            },
          ),
        ],
      );
      client.http.headers()['Meili-Include-Metadata'] = 'true';

      final result = await client.index('movies').search(
            'super hero',
            const SearchQuery(inlineRule: inlineRule),
          );

      expect(requestBody?['q'], 'super hero');
      expect(requestBody?['inlineRule'], inlineRule);
      expect(requestHeaders?['Meili-Include-Metadata'], 'true');

      expect(result.metadata, isNotNull);
      expect(result.metadata?['queryUid'], 'query-1');
      expect(result.metadata?['indexUid'], 'movies');
      expect(result.metadata?['inlineRuleConditionOutcomes'], outcomes);
    });

    test(
        'multiSearch sends inlineRule per query and parses metadata per result',
        () async {
      Map<String, Object?>? requestBody;
      Map<String, Object?>? requestHeaders;

      final client = MeiliSearchClient.withCustomDio(
        'http://unit.test',
        apiKey: 'masterKey',
        interceptors: [
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requestBody = options.data as Map<String, Object?>?;
              requestHeaders = Map<String, Object?>.from(options.headers);
              handler.resolve(
                Response<Map<String, Object?>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, Object?>{
                    'results': <Object?>[
                      <String, Object?>{
                        'indexUid': 'products',
                        'hits': <Object?>[],
                        'processingTimeMs': 1,
                        'query': 'fashion',
                        'limit': 20,
                        'offset': 0,
                        'estimatedTotalHits': 0,
                        'metadata': <String, dynamic>{
                          'queryUid': 'query-1',
                          'indexUid': 'products',
                        },
                      },
                      <String, Object?>{
                        'indexUid': 'products',
                        'hits': <Object?>[],
                        'processingTimeMs': 1,
                        'query': 'fashion',
                        'limit': 20,
                        'offset': 0,
                        'estimatedTotalHits': 0,
                        'metadata': <String, dynamic>{
                          'queryUid': 'query-2',
                          'indexUid': 'products',
                          'inlineRuleConditionOutcomes': outcomes,
                        },
                      },
                    ],
                  },
                ),
              );
            },
          ),
        ],
      );
      client.http.headers()['Meili-Include-Metadata'] = 'true';

      final result = await client.multiSearch(
        const MultiSearchQuery(
          queries: [
            IndexSearchQuery(
              indexUid: 'products',
              query: 'fashion',
            ),
            IndexSearchQuery(
              indexUid: 'products',
              query: 'fashion',
              inlineRule: inlineRule,
            ),
          ],
        ),
      );

      final queries = requestBody?['queries'] as List<Object?>?;
      expect(queries, hasLength(2));
      expect(
        (queries![0] as Map<String, Object?>).containsKey('inlineRule'),
        isFalse,
      );
      expect(
        (queries[1] as Map<String, Object?>)['inlineRule'],
        inlineRule,
      );
      expect(requestHeaders?['Meili-Include-Metadata'], 'true');

      expect(result.results, hasLength(2));
      expect(result.results.first.metadata, isNotNull);
      expect(
        result.results.first.metadata?['inlineRuleConditionOutcomes'],
        isNull,
      );
      expect(result.results.last.metadata?['queryUid'], 'query-2');
      expect(
        result.results.last.metadata?['inlineRuleConditionOutcomes'],
        outcomes,
      );
    });

    test('result constructors keep metadata optional', () {
      const offsetResult = SearchResult<Map<String, dynamic>>(
        src: <String, dynamic>{},
        indexUid: 'movies',
        query: null,
        hits: <Map<String, dynamic>>[],
        facetDistribution: null,
        facetStats: null,
        processingTimeMs: 1,
        vector: null,
        performanceDetails: null,
        offset: 0,
        limit: 20,
        estimatedTotalHits: 0,
      );
      const paginatedResult = PaginatedSearchResult<Map<String, dynamic>>(
        src: <String, dynamic>{},
        indexUid: 'movies',
        query: null,
        hits: <Map<String, dynamic>>[],
        facetDistribution: null,
        facetStats: null,
        processingTimeMs: 1,
        vector: null,
        performanceDetails: null,
        page: 1,
        hitsPerPage: 20,
        totalHits: 0,
        totalPages: 0,
      );

      expect(offsetResult.metadata, isNull);
      expect(paginatedResult.metadata, isNull);
    });

    test('SearchResult parses and preserves metadata through map()', () {
      const metadata = <String, dynamic>{
        'queryUid': 'query-1',
        'indexUid': 'movies',
        'inlineRuleConditionOutcomes': outcomes,
      };

      final result = SearchResult.fromMap(
        <String, Object?>{
          'hits': <Object?>[],
          'processingTimeMs': 1,
          'offset': 0,
          'limit': 20,
          'estimatedTotalHits': 0,
          'metadata': metadata,
        },
        indexUid: 'movies',
      );

      expect(result.metadata, metadata);
      expect(result.map((document) => document).metadata, metadata);
    });

    test('PaginatedSearchResult parses and preserves metadata through map()',
        () {
      const metadata = <String, dynamic>{
        'queryUid': 'query-1',
        'indexUid': 'movies',
        'inlineRuleConditionOutcomes': outcomes,
      };

      final result = PaginatedSearchResult.fromMap(
        <String, Object?>{
          'hits': <Object?>[],
          'processingTimeMs': 1,
          'page': 1,
          'hitsPerPage': 20,
          'totalHits': 0,
          'totalPages': 0,
          'metadata': metadata,
        },
        indexUid: 'movies',
      );

      expect(result.metadata, metadata);
      expect(result.map((document) => document).metadata, metadata);
    });
  });
}
