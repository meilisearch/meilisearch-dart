// ignore_for_file: unused_element

import 'dart:io';

import 'package:meilisearch/meilisearch.dart';
import 'package:test/test.dart';

import 'utils/client.dart';

void main() {
  // this file hosts some code samples referenced in
  // .code-samples.meilisearch.yaml
  // it's subject to tests, lint rules, deprecation notices, etc...
  group('code samples', () {
    setUpClient();

    test('excerpts', () async {
      void a1() async {
        // #docregion typo_tolerance_guide_1
        final toUpdate = TypoTolerance(enabled: false);
        await client.index('movies').updateTypoTolerance(toUpdate);
        // #enddocregion
      }

      void a2() async {
        // #docregion typo_tolerance_guide_2
        final toUpdate = TypoTolerance(
          disableOnAttributes: ['title'],
        );
        await client.index('movies').updateTypoTolerance(toUpdate);
        // #enddocregion
      }

      void a3() async {
        // #docregion typo_tolerance_guide_3
        final toUpdate = TypoTolerance(
          disableOnWords: ['shrek'],
        );
        await client.index('movies').updateTypoTolerance(toUpdate);
        // #enddocregion
      }

      void a4() async {
        // #docregion typo_tolerance_guide_4
        final toUpdate = TypoTolerance(
          minWordSizeForTypos: MinWordSizeForTypos(
            oneTypo: 4,
            twoTypos: 10,
          ),
        );
        await client.index('movies').updateTypoTolerance(toUpdate);
        // #enddocregion
      }

      void a5() async {
        // #docregion typo_tolerance_guide_5
        final toUpdate = TypoTolerance(disableOnNumbers: true);
        await client.index('products').updateTypoTolerance(toUpdate);
        // #enddocregion
      }

      void a10() async {
        // #docregion add_movies_json_1
        // import 'dart:io';
        // import 'dart:convert';
        final json = await File('movies.json').readAsString();
        await client.index('movies').addDocumentsJson(json);
        // #enddocregion
      }

      void a14() async {
        // #docregion authorization_header_1
        var client = MeiliSearchClient('MEILISEARCH_URL', 'masterKey');
        await client.getKeys();
        // #enddocregion
      }

      // #docregion date_guide_index_1
      //import 'dart:io';
      //import 'dart:convert';

      final json = await File('games.json').readAsString();

      await client.index('games').addDocumentsJson(json);
      // #enddocregion

      // #docregion date_guide_filterable_attributes_1
      await client
          .index('games')
          .updateFilterableAttributes(['release_timestamp']);
      // #enddocregion

      // #docregion date_guide_filter_1
      await client.index('games').search(
            '',
            SearchQuery(
              filterExpression: Meili.and([
                Meili.gte(
                  'release_timestamp'.toMeiliAttribute(),
                  Meili.value(DateTime.utc(2017, 12, 31, 23, 0)),
                ),
                Meili.lt(
                  'release_timestamp'.toMeiliAttribute(),
                  Meili.value(DateTime.utc(2022, 12, 31, 23, 0)),
                ),
              ]),
            ),
          );
      // #enddocregion

      // #docregion date_guide_sortable_attributes_1
      await client
          .index('games')
          .updateSortableAttributes(['release_timestamp']);
      // #enddocregion

      // #docregion date_guide_sort_1
      await client
          .index('games')
          .search('', SearchQuery(sort: ['release_timestamp:desc']));
      // #enddocregion

      // #docregion get_all_tasks_paginating_1
      await client.getTasks(params: TasksQuery(limit: 2, from: 10));
      // #enddocregion

      // #docregion get_all_tasks_paginating_2
      await client.getTasks(params: TasksQuery(limit: 2, from: 8));
      // #enddocregion

      // #docregion get_pagination_settings_1
      await client.index('books').getPagination();
      // #enddocregion

      // #docregion update_pagination_settings_1
      await client
          .index('books')
          .updatePagination(Pagination(maxTotalHits: 100));
      // #enddocregion

      // #docregion reset_pagination_settings_1
      await client.index('books').resetPagination();
      // #enddocregion

      // #docregion get_faceting_settings_1
      await client.index('books').getFaceting();
      // #enddocregion

      // #docregion update_faceting_settings_1
      await client.index('books').updateFaceting(Faceting(
              maxValuesPerFacet: 2,
              sortFacetValuesBy: {
                '*': FacetingSortTypes.alpha,
                'genres': FacetingSortTypes.count
              }));
      // #enddocregion

      // #docregion reset_faceting_settings_1
      await client.index('books').resetFaceting();
      // #enddocregion

      // #docregion get_search_cutoff_1
      await client.index('movies').getSearchCutoffMs();
      // #enddocregion

      // #docregion update_search_cutoff_1
      await client.index('movies').updateSearchCutoffMs(150);
      // #enddocregion

      // #docregion reset_search_cutoff_1
      await client.index('movies').resetSearchCutoffMs();
      // #enddocregion

      // #docregion get_one_index_1
      await client.getIndex('movies');
      // #enddocregion

      // #docregion list_all_indexes_1
      await client.getIndexes(params: IndexesQuery(limit: 3));
      // #enddocregion

      // #docregion create_an_index_1
      await client.createIndex('movies', primaryKey: 'id');
      // #enddocregion

      // #docregion update_an_index_1
      await client.index('movies').update(primaryKey: 'id');
      // #enddocregion

      // #docregion delete_an_index_1
      await client.index('movies').delete();
      // #enddocregion

      // #docregion get_one_document_1
      await client.index('movies').getDocument(25684,
          fields: ['id', 'title', 'poster', 'release_date']);
      // #enddocregion

      // #docregion add_or_replace_documents_1
      await client.index('movies').addDocuments([
        {
          'id': 287947,
          'title': 'Shazam',
          'poster':
              'https://image.tmdb.org/t/p/w1280/xnopI5Xtky18MPhK40cZAGAOVeV.jpg',
          'overview':
              'A boy is given the ability to become an adult superhero in times of need with a single magic word.',
          'release_date': '2019-03-23'
        }
      ]);
      // #enddocregion

      // #docregion add_or_update_documents_1
      await client.index('movies').updateDocuments([
        {
          'id': 287947,
          'title': 'Shazam ⚡️',
          'genres': 'comedy',
        }
      ]);
      // #enddocregion

      // #docregion delete_all_documents_1
      await client.index('movies').deleteAllDocuments();
      // #enddocregion

      // #docregion delete_one_document_1
      await client.index('movies').deleteDocument(25684);
      // #enddocregion

      // #docregion delete_documents_by_batch_1
      await client.index('movies').deleteDocuments(
            DeleteDocumentsQuery(
              ids: [23488, 153738, 437035, 363869],
            ),
          );
      // #enddocregion

      // #docregion search_post_1
      await client.index('movies').search('American ninja');
      // #enddocregion

      // #docregion get_task_1
      await client.getTask(1);
      // #enddocregion

      // #docregion get_all_tasks_1
      await client.getTasks();
      // #enddocregion

      // #docregion get_settings_1
      await client.index('movies').getSettings();
      // #enddocregion

      // #docregion update_settings_1
      await client.index('movies').updateSettings(
            IndexSettings(
              rankingRules: [
                'words',
                'typo',
                'proximity',
                'attributeRank',
                'sort',
                'wordPosition',
                'exactness',
                'release_date:desc',
                'rank:desc'
              ],
              distinctAttribute: 'movie_id',
              searchableAttributes: ['title', 'overview', 'genres'],
              displayedAttributes: [
                'title',
                'overview',
                'genres',
                'release_date'
              ],
              stopWords: ['the', 'a', 'an'],
              sortableAttributes: ['title', 'release_date'],
              synonyms: {
                'wolverine': ['xmen', 'logan'],
                'logan': ['wolverine'],
              },
              typoTolerance: TypoTolerance(
                minWordSizeForTypos: MinWordSizeForTypos(
                  oneTypo: 8,
                  twoTypos: 10,
                ),
                disableOnAttributes: ['title'],
              ),
              pagination: Pagination(maxTotalHits: 5000),
              faceting: Faceting(maxValuesPerFacet: 200),
              searchCutoffMs: 150,
            ),
          );
      // #enddocregion

      // #docregion reset_settings_1
      await client.index('movies').resetSettings();
      // #enddocregion

      // #docregion get_synonyms_1
      await client.index('movies').getSynonyms();
      // #enddocregion

      // #docregion update_synonyms_1
      await client.index('movies').updateSynonyms({
        'wolverine': ['xmen', 'logan'],
        'logan': ['wolverine', 'xmen'],
        'wow': ['world of warcraft'],
      });
      // #enddocregion

      // #docregion reset_synonyms_1
      await client.index('movies').resetSynonyms();
      // #enddocregion

      // #docregion get_stop_words_1
      await client.index('movies').getStopWords();
      // #enddocregion

      // #docregion update_stop_words_1
      await client.index('movies').updateStopWords(['the', 'of', 'to']);
      // #enddocregion

      // #docregion reset_stop_words_1
      await client.index('movies').resetStopWords();
      // #enddocregion

      // #docregion get_ranking_rules_1
      await client.index('movies').getRankingRules();
      // #enddocregion

      // #docregion update_ranking_rules_1
      await client.index('movies').updateRankingRules([
        'words',
        'typo',
        'proximity',
        'attributeRank',
        'sort',
        'wordPosition',
        'exactness',
        'release_date:asc',
        'rank:desc',
      ]);
      // #enddocregion

      // #docregion reset_ranking_rules_1
      await client.index('movies').resetRankingRules();
      // #enddocregion

      // #docregion get_distinct_attribute_1
      await client.index('shoes').getDistinctAttribute();
      // #enddocregion

      // #docregion update_distinct_attribute_1
      await client.index('shoes').updateDistinctAttribute('skuid');
      // #enddocregion

      // #docregion reset_distinct_attribute_1
      await client.index('shoes').resetDistinctAttribute();
      // #enddocregion

      // #docregion get_filterable_attributes_1
      await client.index('movies').getFilterableAttributes();
      // #enddocregion

      // #docregion update_filterable_attributes_1
      await client
          .index('movies')
          .updateFilterableAttributes(['genres', 'director']);
      // #enddocregion

      // #docregion reset_filterable_attributes_1
      await client.index('movies').resetFilterableAttributes();
      // #enddocregion

      // #docregion get_searchable_attributes_1
      await client.index('movies').getSearchableAttributes();
      // #enddocregion

      // #docregion update_searchable_attributes_1
      await client
          .index('movies')
          .updateSearchableAttributes(['title', 'overview', 'genres']);
      // #enddocregion

      // #docregion reset_searchable_attributes_1
      await client.index('movies').resetSearchableAttributes();
      // #enddocregion

      // #docregion get_displayed_attributes_1
      await client.index('movies').getDisplayedAttributes();
      // #enddocregion

      // #docregion update_displayed_attributes_1
      await client.index('movies').updateDisplayedAttributes([
        'title',
        'overview',
        'genres',
        'release_date',
      ]);
      // #enddocregion

      // #docregion reset_displayed_attributes_1
      await client.index('movies').resetDisplayedAttributes();
      // #enddocregion

      // #docregion get_typo_tolerance_1
      await client.index('books').getTypoTolerance();
      // #enddocregion

      // #docregion update_typo_tolerance_1
      final toUpdate = TypoTolerance(
        minWordSizeForTypos: MinWordSizeForTypos(
          oneTypo: 4,
          twoTypos: 10,
        ),
        disableOnAttributes: ['title'],
      );
      await client.index('books').updateTypoTolerance(toUpdate);
      // #enddocregion

      // #docregion reset_typo_tolerance_1
      await client.index('books').resetTypoTolerance();
      // #enddocregion

      // #docregion get_index_stats_1
      await client.index('movies').getStats();
      // #enddocregion

      // #docregion get_indexes_stats_1
      await client.getStats();
      // #enddocregion

      // #docregion get_health_1
      await client.health();
      // #enddocregion

      // #docregion get_version_1
      await client.getVersion();
      // #enddocregion

      // #docregion distinct_attribute_guide_1
      await client.index('jackets').updateDistinctAttribute('product_id');
      // #enddocregion

      // #docregion field_properties_guide_displayed_1
      await client.index('movies').updateDisplayedAttributes([
        'title',
        'overview',
        'genres',
        'release_date',
      ]);
      // #enddocregion

      // #docregion filtering_guide_1
      await client.index('movie_ratings').search(
            'Avengers',
            SearchQuery(
              filterExpression: Meili.gt(
                Meili.attr('release_date'),
                DateTime.utc(1995, 3, 18).toMeiliValue(),
              ),
            ),
          );
      // #enddocregion

      // #docregion filtering_guide_2
      await client.index('movie_ratings').search(
            'Batman',
            SearchQuery(
              filterExpression: Meili.and([
                Meili.attr('release_date')
                    .gt(DateTime.utc(1995, 3, 18).toMeiliValue()),
                Meili.or([
                  'director'.toMeiliAttribute().eq('Tim Burton'.toMeiliValue()),
                  'director'
                      .toMeiliAttribute()
                      .eq('Christopher Nolan'.toMeiliValue()),
                ]),
              ]),
            ),
          );
      // #enddocregion

      // #docregion filtering_guide_3
      await client.index('movie_ratings').search(
            'Planet of the Apes',
            SearchQuery(
              filterExpression: Meili.and([
                Meili.attr('release_date')
                    .gt(DateTime.utc(2020, 1, 1, 13, 15, 50).toMeiliValue()),
                Meili.not(
                  Meili.attr('director').eq("Tim Burton".toMeiliValue()),
                ),
              ]),
            ),
          );
      // #enddocregion

      // #docregion primary_field_guide_create_index_primary_key
      await client.createIndex('books', primaryKey: 'reference_number');
      // #enddocregion

      // #docregion primary_field_guide_update_document_primary_key
      await client.updateIndex('books', 'title');
      // #enddocregion

      // #docregion primary_field_guide_add_document_primary_key
      await client.index('books').addDocuments([
        {
          'reference_number': 287947,
          'title': 'Diary of a Wimpy Kid',
          'author': 'Jeff Kinney',
          'genres': ['comedy', 'humor'],
          'price': 5.00
        }
      ], primaryKey: 'reference_number');
      // #enddocregion

      // #docregion getting_started_check_task_status
      await client.getTask(0);
      // #enddocregion

      // #docregion filtering_update_settings_1
      await client.index('movie_ratings').updateFilterableAttributes([
        'genres',
        'director',
        'release_date',
        'rating',
      ]);
      // #enddocregion

      // #docregion post_dump_1
      await client.createDump();
      // #enddocregion

      // #docregion sorting_guide_update_sortable_attributes_1
      await client.index('books').updateSortableAttributes(['author', 'price']);
      // #enddocregion

      // #docregion sorting_guide_update_ranking_rules_1
      await client.index('books').updateRankingRules([
        'words',
        'sort',
        'typo',
        'proximity',
        'attributeRank',
        'wordPosition',
        'exactness'
      ]);
      // #enddocregion

      // #docregion sorting_guide_sort_parameter_1
      await client
          .index('books')
          .search('science fiction', SearchQuery(sort: ['price:asc']));
      // #enddocregion

      // #docregion sorting_guide_sort_parameter_2
      await client
          .index('books')
          .search('butler', SearchQuery(sort: ['author:desc']));
      // #enddocregion

      // #docregion get_sortable_attributes_1
      await client.index('books').getSortableAttributes();
      // #enddocregion

      // #docregion update_sortable_attributes_1
      await client.index('books').updateSortableAttributes(['price', 'author']);
      // #enddocregion

      // #docregion reset_sortable_attributes_1
      await client.index('books').resetSortableAttributes();
      // #enddocregion

      // #docregion geosearch_guide_filter_settings_1
      await client.index('restaurants').updateFilterableAttributes(['_geo']);
      // #enddocregion

      // #docregion geosearch_guide_filter_usage_1
      await client.index('restaurants').search(
            '',
            SearchQuery(
              filterExpression: Meili.geoRadius(
                (lat: 45.472735, lng: 9.184019),
                2000,
              ),
            ),
          );
      // #enddocregion

      // #docregion geosearch_guide_filter_usage_2
      await client.index('restaurants').search(
            '',
            SearchQuery(
              filterExpression: Meili.and([
                Meili.geoRadius(
                  (lat: 45.472735, lng: 9.184019),
                  2000,
                ),
                Meili.attr('type').eq('pizza'.toMeiliValue())
              ]),
            ),
          );
      // #enddocregion

      // #docregion geosearch_guide_sort_settings_1
      await client.index('restaurants').updateSortableAttributes(['_geo']);
      // #enddocregion

      // #docregion geosearch_guide_sort_usage_1
      await client.index('restaurants').search(
          '', SearchQuery(sort: ['_geoPoint(48.8561446, 2.2978204):asc']));
      // #enddocregion

      // #docregion geosearch_guide_sort_usage_2
      await client.index('restaurants').search(
          '',
          SearchQuery(
              sort: ['_geoPoint(48.8561446, 2.2978204):asc', 'rating:desc']));
      // #enddocregion

      // #docregion get_one_key_1
      await client.getKey('6062abda-a5aa-4414-ac91-ecd7944c0f8d');
      // #enddocregion

      // #docregion get_all_keys_1
      await client.getKeys(params: KeysQuery(limit: 3));
      // #enddocregion

      // #docregion create_a_key_1
      await client.createKey(
          description: 'Add documents: Products API key',
          actions: ['documents.add'],
          indexes: ['products'],
          expiresAt: DateTime.utc(2042, 04, 02, 0, 42, 42));
      // #enddocregion

      // #docregion update_a_key_1
      await client.updateKey(
        '6062abda-a5aa-4414-ac91-ecd7944c0f8d',
        description: 'Manage documents: Products/Reviews API key',
        name: 'Products/Reviews API key',
      );
      // #enddocregion

      // #docregion delete_a_key_1
      await client.deleteKey('6062abda-a5aa-4414-ac91-ecd7944c0f8d');
      // #enddocregion

      // #docregion geosearch_guide_filter_usage_3
      await client.index('restaurants').search(
            '',
            SearchQuery(
              filter:
                  '_geoBoundingBox([45.494181, 9.214024], [45.449484, 9.179175])',
            ),
          );
      // #enddocregion
      // #docregion get_separator_tokens_1
      await client.index('articles').getSeparatorTokens();
      // #enddocregion
      // #docregion update_separator_tokens_1
      await client.index('articles').updateSeparatorTokens(["|", "&hellip;"]);
      // #enddocregion
      // #docregion reset_separator_tokens_1
      await client.index('articles').resetSeparatorTokens();
      // #enddocregion
      // #docregion get_non_separator_tokens_1
      await client.index('articles').getNonSeparatorTokens();
      // #enddocregion
      // #docregion update_non_separator_tokens_1
      await client.index('articles').updateNonSeparatorTokens(["@", "#"]);
      // #enddocregion
      // #docregion reset_non_separator_tokens_1
      await client.index('articles').resetNonSeparatorTokens();
      // #enddocregion
      // #docregion getting_started_search
      await client.index('movies').search('botman');
      // #enddocregion
      // #docregion export_post_1
      await client.export(
        ExportQuery(
          url: 'TARGET_INSTANCE_URL',
          indexes: {
            '*': ExportIndexOptions(overrideSettings: true),
          },
        ),
      );
      // #enddocregion

      // #docregion add_and_update_documents_1
      await client.index('movies').addDocuments([
        {'id': 1, 'title': 'Movie One'},
        {'id': 2, 'title': 'Movie Two'},
        {'id': 3, 'title': 'Movie Three'},
      ]);
      // #enddocregion

      // #docregion add_and_update_documents_3
      await client
          .index('movies')
          .getDocuments(params: DocumentsQuery(ids: ['id1', 'id2', 'id3']));
      // #enddocregion

      void csv1() async {
        // #docregion add_or_replace_documents_csv_1
        // import 'dart:io';
        final csv = await File('movies.csv').readAsString();
        await client.index('movies').addDocumentsCsv(csv);
        // #enddocregion
      }

      void ndjson1() async {
        // #docregion add_or_replace_documents_ndjson_1
        // import 'dart:io';
        final ndjson = await File('movies.ndjson').readAsString();
        await client.index('movies').addDocumentsNdjson(ndjson);
        // #enddocregion
      }

      // #docregion ai_search_getting_started_search_1
      await client.index('kitchenware').search(
            'kitchen utensils made of wood',
            SearchQuery(
              hybrid: HybridSearch(
                embedder: 'products-openai',
                semanticRatio: 0.5,
              ),
            ),
          );
      // #enddocregion

      // #docregion ai_search_user_embeddings_documents_1
      await client.index('INDEX_NAME').addDocuments([
        {
          'id': 0,
          '_vectors': {
            'EMBEDDER_NAME': [0, 0.8, -0.2]
          },
          'text': 'frying pan',
        },
        {
          'id': 1,
          '_vectors': {
            'EMBEDDER_NAME': [1, -0.2, 0]
          },
          'text': 'baking dish',
        },
      ]);
      // #enddocregion

      // #docregion ai_search_user_embeddings_search_vector_filter_1
      await client.index('INDEX_NAME').search(
            '',
            SearchQuery(
              vector: [0, 1, 2],
              filter: 'price < 10',
              sort: ['price:asc'],
              hybrid: HybridSearch(
                embedder: 'EMBEDDER_NAME',
                semanticRatio: 0.5,
              ),
            ),
          );
      // #enddocregion

      // #docregion async_guide_filter_by_statuses_2
      await client.getTasks(
        params: TasksQuery(
          statuses: ['failed', 'canceled'],
        ),
      );
      // #enddocregion

      // #docregion attributes_to_search_on_1
      await client
          .index('movies')
          .search('adventure', SearchQuery(attributesToSearchOn: ['title']));
      // #enddocregion

      // #docregion basic_search_1
      await client.index('movies').search('galaxy');
      // #enddocregion

      // #docregion basic_search_2
      await client.index('movies').search('galxy');
      // #enddocregion

      // #docregion basic_search_3
      await client.index('movies').search('dark knight');
      // #enddocregion

      // #docregion basic_search_4
      await client
          .index('movies')
          .search('action', SearchQuery(limit: 5, offset: 10));
      // #enddocregion

      void basicSecurityAdmin() async {
        // #docregion basic_security_tutorial_admin_1
        final client =
            MeiliSearchClient('MEILISEARCH_URL', 'DEFAULT_ADMIN_API_KEY');
        await client.createIndex('medical_records', primaryKey: 'id');
        // #enddocregion
      }

      void basicSecuritySearch() async {
        // #docregion basic_security_tutorial_search_1
        final client =
            MeiliSearchClient('MEILISEARCH_URL', 'DEFAULT_SEARCH_API_KEY');
        await client.index('medical_records').search('appointments');
        // #enddocregion
      }

      // #docregion build_faceted_navigation_1
      await client.index('books').search(
            'classic',
            SearchQuery(
              filter: 'genres = Classics',
              facets: ['genres', 'language', 'rating'],
            ),
          );
      // #enddocregion

      // #docregion build_faceted_navigation_2
      await client.index('books').search(
            'classic',
            SearchQuery(
              filter:
                  'genres = Classics AND language = English AND rating >= 4',
              facets: ['genres', 'language', 'rating'],
            ),
          );
      // #enddocregion

      // #docregion build_unified_search_bar_1
      await client.multiSearch(MultiSearchQuery(queries: [
        IndexSearchQuery(
          indexUid: 'products',
          query: 'running shoes',
          limit: 4,
          attributesToRetrieve: ['id', 'name', 'price', 'image_url'],
        ),
        IndexSearchQuery(
          indexUid: 'articles',
          query: 'running shoes',
          limit: 3,
          attributesToRetrieve: ['id', 'title', 'excerpt'],
        ),
        IndexSearchQuery(
          indexUid: 'users',
          query: 'running shoes',
          limit: 2,
          attributesToRetrieve: ['id', 'username', 'avatar_url'],
        ),
      ]));
      // #enddocregion

      // #docregion combine_filters_and_sort_1
      await client.index('movies').updateSettings(
            IndexSettings(
              filterableAttributes: ['genres', 'release_date', 'rating'],
              sortableAttributes: ['rating', 'release_date'],
            ),
          );
      // #enddocregion

      // #docregion combine_filters_and_sort_2
      await client.index('movies').search(
            '',
            SearchQuery(
              filter: 'genres = Action',
              sort: ['rating:desc'],
            ),
          );
      // #enddocregion

      // #docregion combine_filters_and_sort_3
      await client.index('movies').search(
            'hero',
            SearchQuery(
              filter: 'genres = Action AND rating > 7.0',
              sort: ['release_date:desc'],
            ),
          );
      // #enddocregion

      // #docregion combine_filters_and_sort_4
      await client.index('restaurants').search(
            'pizza',
            SearchQuery(
              filter: '_geoRadius(45.472735, 9.184019, 2000)',
              sort: ['rating:desc'],
            ),
          );
      // #enddocregion

      // #docregion combine_filters_and_sort_5
      await client.index('movies').search(
            '',
            SearchQuery(
              filter: 'genres = Action',
              sort: ['rating:desc', 'release_date:desc'],
            ),
          );
      // #enddocregion

      // #docregion composite_embedders_2
      await client.index('movies').search(
            'feel-good adventure movie',
            SearchQuery(
              hybrid: HybridSearch(
                embedder: 'hybrid',
                semanticRatio: 0.7,
              ),
            ),
          );
      // #enddocregion

      // #docregion debug_search_performance_1
      await client
          .index('movies')
          .search('glass', SearchQuery(showPerformanceDetails: true));
      // #enddocregion

      // #docregion debug_search_performance_2
      await client.multiSearch(MultiSearchQuery(queries: [
        IndexSearchQuery(
          indexUid: 'movies',
          query: 'glass',
          showPerformanceDetails: true,
        ),
        IndexSearchQuery(
          indexUid: 'actors',
          query: 'samuel',
          showPerformanceDetails: true,
        ),
      ]));
      // #enddocregion

      // #docregion delete_documents_at_scale_1
      await client
          .index('listings')
          .updateFilterableAttributes(['status', 'expires_at']);
      // #enddocregion

      // #docregion delete_documents_at_scale_2
      await client.index('products').deleteDocuments(
            DeleteDocumentsQuery(
              filter: "status = 'archived'",
            ),
          );
      // #enddocregion

      // #docregion delete_documents_at_scale_3
      await client.index('products').deleteDocuments(
            DeleteDocumentsQuery(
              ids: ['id1', 'id2', 'id3', 'id4', 'id5'],
            ),
          );
      // #enddocregion

      // #docregion distinct_attribute_guide_filterable_1
      await client
          .index('products')
          .updateFilterableAttributes(['product_id', 'sku', 'url']);
      // #enddocregion

      // #docregion document_relations_1
      await client.index('actors').addDocuments([
        {'id': 1, 'name': 'Tom Hanks', 'born': 1956},
        {'id': 2, 'name': 'Robin Wright', 'born': 1966},
        {'id': 3, 'name': 'Gary Sinise', 'born': 1955},
      ]);
      // #enddocregion

      // #docregion document_relations_3
      await client.index('movies').addDocuments([
        {
          'id': 1,
          'title': 'Forrest Gump',
          'actors': [1, 2, 3]
        },
        {
          'id': 2,
          'title': 'Cast Away',
          'actors': [1]
        },
      ]);
      // #enddocregion

      // #docregion document_relations_4
      await client.index('movies').search('forrest');
      // #enddocregion

      // #docregion export_data_1
      await client.export(
        ExportQuery(
          url: 'https://destination-instance.example.com',
          apiKey: 'destination-api-key',
        ),
      );
      // #enddocregion

      void federatedAddDocuments() async {
        // #docregion federated_search_add_documents_1
        // import 'dart:io';
        final json = await File('crm-profiles.json').readAsString();
        await client.index('profiles').addDocumentsJson(json);
        // #enddocregion
      }

      // #docregion federated_search_filterable_attributes_1
      await client
          .index('profiles')
          .updateFilterableAttributes(['client_name']);
      // #enddocregion

      // #docregion filter_by_geo_bounding_box_1
      await client.index('restaurants').search(
            '',
            SearchQuery(
              filter:
                  '_geoBoundingBox([45.494181, 9.214024], [45.449484, 9.179175]) AND type = pizza',
            ),
          );
      // #enddocregion

      // #docregion filter_by_geo_polygon_1
      await client.index('restaurants').search(
            '',
            SearchQuery(
              filter:
                  '_geoPolygon([45.490, 9.170], [45.490, 9.210], [45.450, 9.190])',
            ),
          );
      // #enddocregion

      // #docregion filter_by_geo_polygon_2
      await client.index('restaurants').search(
            '',
            SearchQuery(
              filter:
                  '_geoPolygon([45.495, 9.175], [45.495, 9.205], [45.475, 9.215], [45.450, 9.195], [45.460, 9.165])',
            ),
          );
      // #enddocregion

      // #docregion filter_by_geo_polygon_3
      await client.index('restaurants').search(
            '',
            SearchQuery(
              filter:
                  '_geoPolygon([45.490, 9.170], [45.490, 9.210], [45.450, 9.190]) AND type = pizza',
            ),
          );
      // #enddocregion

      // #docregion filter_by_geo_polygon_4
      await client.index('restaurants').search(
            '',
            SearchQuery(
              filter:
                  '_geoPolygon([45.490, 9.170], [45.490, 9.210], [45.450, 9.190]) AND _geoRadius(45.472735, 9.184019, 1000)',
            ),
          );
      // #enddocregion

      // #docregion geosearch_guide_filter_settings_2
      await client
          .index('neighborhoods')
          .updateFilterableAttributes(['_geojson']);
      // #enddocregion

      // #docregion get_documents_post_with_filter_1
      await client.index('movies').getDocuments(
            params: DocumentsQuery(
              filter: 'genres = Action AND rating > 8',
            ),
          );
      // #enddocregion

      // #docregion get_network_1
      await client.getNetwork();
      // #enddocregion

      // #docregion good_practices_settings_1
      await client.index('movies').updateSettings(
            IndexSettings(
              searchableAttributes: ['title', 'overview'],
              filterableAttributes: ['genre', 'release_year'],
              sortableAttributes: ['release_year', 'rating'],
            ),
          );
      // #enddocregion

      // #docregion handle_large_facet_cardinality_1
      await client
          .index('products')
          .updateFaceting(Faceting(maxValuesPerFacet: 200));
      // #enddocregion

      // #docregion handle_large_facet_cardinality_2
      await client.index('products').facetSearch(
            FacetSearchQuery(
              facetName: 'brand',
              facetQuery: 'ni',
            ),
          );
      // #enddocregion

      // #docregion handle_large_facet_cardinality_3
      await client.index('products').facetSearch(
            FacetSearchQuery(
              facetName: 'brand',
              facetQuery: 'ni',
              q: 'running shoes',
            ),
          );
      // #enddocregion

      // #docregion handle_large_facet_cardinality_4
      await client.index('products').facetSearch(
            FacetSearchQuery(
              facetName: 'brand',
              facetQuery: 'ni',
              q: 'running shoes',
              filter: 'price < 200',
            ),
          );
      // #enddocregion

      // #docregion handle_large_facet_cardinality_5
      await client.index('products').updateFaceting(
            Faceting(
              sortFacetValuesBy: {
                'brand': FacetingSortTypes.count,
              },
            ),
          );
      // #enddocregion

      // #docregion highlight_search_results_1
      await client.index('movies').search(
            'knight',
            SearchQuery(attributesToHighlight: ['title', 'overview']),
          );
      // #enddocregion

      // #docregion highlight_search_results_2
      await client
          .index('movies')
          .search('knight', SearchQuery(attributesToHighlight: ['*']));
      // #enddocregion

      // #docregion highlight_search_results_3
      await client.index('movies').search(
            'knight',
            SearchQuery(
              attributesToHighlight: ['title'],
              highlightPreTag: '<strong class="highlight">',
              highlightPostTag: '</strong>',
            ),
          );
      // #enddocregion

      // #docregion highlight_search_results_4
      await client.index('movies').search(
            'battle',
            SearchQuery(
              attributesToCrop: ['overview'],
              cropLength: 20,
            ),
          );
      // #enddocregion

      // #docregion highlight_search_results_5
      await client.index('movies').search(
            'mystery',
            SearchQuery(attributesToCrop: ['overview:40', 'tagline:10']),
          );
      // #enddocregion

      // #docregion highlight_search_results_6
      await client.index('movies').search(
            'mystery',
            SearchQuery(
              attributesToCrop: ['overview'],
              cropMarker: ' [...]',
            ),
          );
      // #enddocregion

      // #docregion highlight_search_results_7
      await client.index('movies').search(
            'space adventure',
            SearchQuery(
              attributesToHighlight: ['title', 'overview'],
              attributesToCrop: ['overview'],
              cropLength: 25,
              highlightPreTag: '<mark>',
              highlightPostTag: '</mark>',
              cropMarker: '...',
            ),
          );
      // #enddocregion

      // #docregion image_search_multimodal_search_text_1
      await client.index('INDEX_NAME').search(
            'a mountain sunset with snow',
            SearchQuery(
              hybrid: HybridSearch(
                embedder: 'MULTIMODAL_EMBEDDER_NAME',
                semanticRatio: 0.5,
              ),
            ),
          );
      // #enddocregion

      void userEmbeddingsSearch() async {
        // ignore: non_constant_identifier_names
        final VECTORIZED_QUERY = [0.1, 0.2, 0.3];
        // #docregion image_search_user_embeddings_search_1
        await client.index('INDEX_NAME').search(
              '',
              SearchQuery(
                vector: VECTORIZED_QUERY,
                hybrid: HybridSearch(
                  embedder: 'EMBEDDER_NAME',
                  semanticRatio: 0.5,
                ),
              ),
            );
        // #enddocregion

        // #docregion image_search_user_embeddings_search_q_1
        await client.index('INDEX_NAME').search(
              'QUERY',
              SearchQuery(
                vector: VECTORIZED_QUERY,
                hybrid: HybridSearch(
                  embedder: 'EMBEDDER_NAME',
                  semanticRatio: 0.5,
                ),
              ),
            );
        // #enddocregion
      }

      // Not run: the embedders need real provider API keys.
      void embedders() async {
        // #docregion ai_search_getting_started_embedders_1
        await client.index('kitchenware').updateEmbedders({
          'products-openai': OpenAiEmbedder(
            apiKey: 'OPEN_AI_API_KEY',
            model: 'text-embedding-3-small',
            documentTemplate:
                "An object used in a kitchen named '{{doc.name}}'",
          ),
        });
        // #enddocregion

        // #docregion binary_quantization_2
        await client.index('products').updateEmbedders({
          'default': OpenAiEmbedder(
            apiKey: 'OPEN_AI_API_KEY',
            model: 'text-embedding-3-large',
            binaryQuantized: true,
          ),
        });
        // #enddocregion

        // #docregion cloudflare_embedder_1
        await client.index('INDEX_NAME').updateSettings(
              IndexSettings(
                embedders: {
                  'cloudflare': RestEmbedder(
                    apiKey: '<CLOUDFLARE_API_KEY>',
                    dimensions: 384,
                    documentTemplate:
                        "A product named '{{doc.name}}': {{doc.description}}",
                    url:
                        'https://api.cloudflare.com/client/v4/accounts/<ACCOUNT_ID>/ai/run/@cf/baai/bge-small-en-v1.5',
                    request: {
                      'text': ['{{text}}', '{{..}}'],
                    },
                    response: {
                      'result': {
                        'data': ['{{embedding}}', '{{..}}'],
                      },
                    },
                  ),
                },
              ),
            );
        // #enddocregion

        // #docregion configure_cohere_embedder_1
        await client.index('INDEX_NAME').updateSettings(
              IndexSettings(
                embedders: {
                  'my-cohere': RestEmbedder(
                    url: 'https://api.cohere.com/v1/embed',
                    apiKey: 'COHERE_API_KEY',
                    dimensions: 1024,
                    documentTemplate:
                        "A product named '{{doc.name}}' described as '{{doc.description}}'",
                    request: {
                      'model': 'embed-english-v3.0',
                      'texts': ['{{text}}', '{{..}}'],
                      'input_type': 'search_document',
                    },
                    response: {
                      'embeddings': ['{{embedding}}', '{{..}}'],
                    },
                  ),
                },
              ),
            );
        // #enddocregion

        // #docregion configure_huggingface_embedder_1
        await client.index('INDEX_NAME').updateSettings(
              IndexSettings(
                embedders: {
                  'my-hf': HuggingFaceEmbedder(
                    model: 'BAAI/bge-base-en-v1.5',
                    documentTemplate:
                        "A product named '{{doc.name}}' described as '{{doc.description}}'",
                  ),
                },
              ),
            );
        // #enddocregion

        // #docregion configure_openai_embedder_1
        await client.index('INDEX_NAME').updateSettings(
              IndexSettings(
                embedders: {
                  'my-openai': OpenAiEmbedder(
                    model: 'text-embedding-3-small',
                    apiKey: 'OPEN_AI_API_KEY',
                    documentTemplate:
                        "A product named '{{doc.name}}' described as '{{doc.description}}'",
                  ),
                },
              ),
            );
        // #enddocregion

        // #docregion configure_rest_embedder_1
        await client.index('INDEX_NAME').updateEmbedders({
          'EMBEDDER_NAME': RestEmbedder(
            url: 'PROVIDER_URL',
            request: {
              'model': 'MODEL_NAME',
              'input': ['{{text}}', '{{..}}'],
            },
            response: {
              'data': [
                {'embedding': '{{embedding}}'},
                '{{..}}',
              ],
            },
            apiKey: 'PROVIDER_API_KEY',
            documentTemplate: 'SHORT_AND_RELEVANT_DOCUMENT_TEMPLATE',
          ),
        });
        // #enddocregion

        // #docregion huggingface_gpu_embedders_1
        await client.index('INDEX_NAME').updateEmbedders({
          'default': HuggingFaceEmbedder(),
        });
        // #enddocregion

        // #docregion jina_embedder_1
        await client.index('INDEX_NAME').updateSettings(
              IndexSettings(
                embedders: {
                  'jina': RestEmbedder(
                    apiKey: '<JINA_API_KEY>',
                    dimensions: 1024,
                    documentTemplate:
                        "A product named '{{doc.name}}': {{doc.description}}",
                    url: 'https://api.jina.ai/v1/embeddings',
                    request: {
                      'model': 'jina-embeddings-v5-text-small',
                      'input': ['{{text}}', '{{..}}'],
                    },
                    response: {
                      'data': [
                        {'embedding': '{{embedding}}'},
                        '{{..}}',
                      ],
                    },
                  ),
                },
              ),
            );
        // #enddocregion

        // #docregion recommendations_1
        await client.index('movies').updateEmbedders({
          'movies-text': OpenAiEmbedder(
            apiKey: 'OPENAI_API_KEY',
            model: 'text-embedding-3-small',
            documentTemplate:
                'A movie titled {{doc.title}} whose plot is: {{doc.overview}}',
          ),
        });
        // #enddocregion

        // #docregion update_embedders_1
        await client.index('INDEX_NAME').updateEmbedders({
          'default': OpenAiEmbedder(
            apiKey: 'OPEN_AI_API_KEY',
            model: 'text-embedding-3-small',
            documentTemplate:
                "A document titled '{{doc.title}}' whose description starts with {{doc.overview|truncatewords: 20}}",
          ),
        });
        // #enddocregion

        // #docregion update_embedders_distribution_1
        await client.index('INDEX_NAME').updateSettings(
              IndexSettings(
                embedders: {
                  'default': OpenAiEmbedder(
                    model: 'text-embedding-3-small',
                    distribution: DistributionShift(mean: 0.7, sigma: 0.3),
                  ),
                },
              ),
            );
        // #enddocregion

        // #docregion voyage_embedder_1
        await client.index('INDEX_NAME').updateSettings(
              IndexSettings(
                embedders: {
                  'voyage': RestEmbedder(
                    apiKey: '<VOYAGE_API_KEY>',
                    documentTemplate:
                        "A product named '{{doc.name}}': {{doc.description}}",
                    url: 'https://api.voyageai.com/v1/embeddings',
                    request: {
                      'model': 'voyage-4-lite',
                      'input': ['{{text}}', '{{..}}'],
                    },
                    response: {
                      'data': [
                        {'embedding': '{{embedding}}'},
                        '{{..}}',
                      ],
                    },
                  ),
                },
              ),
            );
        // #enddocregion
      }

      void userProvidedEmbedders() async {
        // ignore: non_constant_identifier_names
        final MODEL_DIMENSIONS = 1536;
        // #docregion user_provided_embeddings_settings_1
        await client.index('INDEX_NAME').updateSettings(
              IndexSettings(
                embedders: {
                  'EMBEDDER_NAME': UserProvidedEmbedder(
                    dimensions: MODEL_DIMENSIONS,
                  ),
                },
              ),
            );
        // #enddocregion
      }

      // #docregion import_large_datasets_1
      await client.index('products').updateSettings(
            IndexSettings(
              searchableAttributes: ['title', 'description'],
              filterableAttributes: ['category', 'price'],
              sortableAttributes: ['price', 'created_at'],
            ),
          );
      // #enddocregion

      void importLargeDatasets() async {
        // #docregion import_large_datasets_2
        // import 'dart:io';
        final ndjson = await File('products.ndjson').readAsString();
        await client.index('products').addDocumentsNdjson(ndjson);
        // #enddocregion
      }

      // #docregion import_large_datasets_3
      await client.getTasks(
        params: TasksQuery(
          indexUids: ['products'],
          statuses: ['enqueued', 'processing'],
        ),
      );
      // #enddocregion

      // #docregion indexing_getting_started_search_1
      await client.index('movies').search('wonder');
      // #enddocregion

      // #docregion manage_api_keys_1
      await client.createKey(
        description: 'Search-only key for products index',
        actions: ['search'],
        indexes: ['products'],
        expiresAt: DateTime.utc(2030, 12, 31),
      );
      // #enddocregion

      // #docregion manage_api_keys_2
      await client.createKey(
        description: 'Documents admin for products and reviews',
        actions: ['documents.add', 'documents.get', 'documents.delete'],
        indexes: ['products', 'reviews'],
      );
      // #enddocregion

      // #docregion manage_api_keys_3
      await client.createKey(
        description: 'Rotating search key - Q1 2030',
        actions: ['search'],
        indexes: ['*'],
        expiresAt: DateTime.utc(2030, 4, 1),
      );
      // #enddocregion

      // #docregion meilisearch_importer_1
      await client.index('products').getStats();
      // #enddocregion

      // #docregion meilisearch_importer_2
      await client.index('products').search('test');
      // #enddocregion

      // #docregion migration_filterable_sortable_settings_1
      await client.index('INDEX_NAME').updateSettings(
            IndexSettings(
              filterableAttributes: ['category', 'price', 'status', '_geo'],
              sortableAttributes: ['price', 'created_at', '_geo'],
            ),
          );
      // #enddocregion

      // #docregion multiple_embedders_3
      await client.index('products').search(
            'comfortable running shoes',
            SearchQuery(
              hybrid: HybridSearch(
                embedder: 'text',
                semanticRatio: 0.5,
              ),
            ),
          );
      // #enddocregion

      // #docregion performance_tuning_2
      await client.index('products').updateTypoTolerance(
            TypoTolerance(
              minWordSizeForTypos: MinWordSizeForTypos(
                oneTypo: 6,
                twoTypos: 12,
              ),
            ),
          );
      // #enddocregion

      // #docregion performance_tuning_3
      await client.index('products').updateTypoTolerance(
            TypoTolerance(
              disableOnAttributes: ['sku', 'product_code'],
            ),
          );
      // #enddocregion

      // #docregion phrase_search_1
      await client.index('movies').search('"star wars" "empire strikes"');
      // #enddocregion

      // #docregion placeholder_search_1
      await client.index('movies').search('');
      // #enddocregion

      // #docregion placeholder_search_2
      await client.index('movies').search(
            '',
            SearchQuery(
              filter: 'genres = Action',
              sort: ['rating:desc'],
            ),
          );
      // #enddocregion

      // #docregion placeholder_search_3
      await client
          .index('movies')
          .search('', SearchQuery(facets: ['genres', 'release_year']));
      // #enddocregion

      // #docregion placeholder_search_4
      await client
          .index('movies')
          .search('', SearchQuery(limit: 20, offset: 40));
      // #enddocregion

      // #docregion ranking_score_1
      await client
          .index('movies')
          .search('batman dark knight', SearchQuery(showRankingScore: true));
      // #enddocregion

      // #docregion ranking_score_2
      await client.index('movies').search(
            'batman dark knight',
            SearchQuery(
              showRankingScore: true,
              showRankingScoreDetails: true,
            ),
          );
      // #enddocregion

      // #docregion recommendations_2
      await client.index('movies').search(
            'batman',
            SearchQuery(
              hybrid: HybridSearch(
                embedder: 'movies-text',
                semanticRatio: 0.5,
              ),
            ),
          );
      // #enddocregion

      // #docregion search_and_filter_together_1
      await client.index('products').updateSettings(
            IndexSettings(
              filterableAttributes: ['category', 'brand', 'price'],
              sortableAttributes: ['price'],
            ),
          );
      // #enddocregion

      // #docregion search_parameter_guide_vector_1
      await client.index('INDEX_NAME').search(
            '',
            SearchQuery(
              vector: [0, 1, 2],
              hybrid: HybridSearch(
                embedder: 'EMBEDDER_NAME',
                semanticRatio: 0.5,
              ),
            ),
          );
      // #enddocregion

      // #docregion search_rules_guide_search_1
      await client.index('support').search('invoice settings');
      // #enddocregion

      // #docregion search_with_different_filters_1
      await client.multiSearch(MultiSearchQuery(queries: [
        IndexSearchQuery(
          indexUid: 'products',
          query: 'keyboard',
          filter: 'category = electronics AND in_stock = true',
          sort: ['price:asc'],
          limit: 5,
        ),
        IndexSearchQuery(
          indexUid: 'articles',
          query: 'keyboard',
          filter: 'published_at > 1704067200',
          limit: 3,
        ),
        IndexSearchQuery(
          indexUid: 'users',
          query: 'keyboard',
          limit: 3,
        ),
      ]));
      // #enddocregion

      // #docregion search_with_different_filters_3
      await client.index('products').updateSettings(
            IndexSettings(
              filterableAttributes: ['category', 'price', 'in_stock'],
              sortableAttributes: ['price'],
            ),
          );
      // #enddocregion

      // #docregion search_with_different_filters_4
      await client
          .index('articles')
          .updateFilterableAttributes(['published_at', 'topic']);
      // #enddocregion

      // #docregion search_with_snippets_1
      await client.index('movies').search(
            'american hero',
            SearchQuery(attributesToHighlight: ['title', 'overview']),
          );
      // #enddocregion

      // #docregion search_with_snippets_2
      await client.index('movies').search(
            'american hero',
            SearchQuery(
              attributesToHighlight: ['title', 'overview'],
              highlightPreTag: '<mark>',
              highlightPostTag: '</mark>',
            ),
          );
      // #enddocregion

      // #docregion search_with_snippets_3
      await client.index('movies').search(
            'romance',
            SearchQuery(
              attributesToCrop: ['overview'],
              cropLength: 20,
            ),
          );
      // #enddocregion

      // #docregion search_with_snippets_4
      await client.index('movies').search(
            'adventure',
            SearchQuery(attributesToCrop: ['overview:30', 'tagline:10']),
          );
      // #enddocregion

      // #docregion search_with_snippets_5
      await client.index('movies').search(
            'space adventure',
            SearchQuery(
              attributesToHighlight: ['title', 'overview'],
              attributesToCrop: ['overview'],
              cropLength: 30,
              highlightPreTag: '<mark>',
              highlightPostTag: '</mark>',
            ),
          );
      // #enddocregion

      // #docregion sharding_add_remote_1
      await client.updateNetwork(
        UpdateNetworkOptions(
          remotes: {
            'ms-03': Remote(
              url: 'http://ms-03.example.com:7703',
              searchApiKey: 'SEARCH_KEY_03',
              writeApiKey: 'WRITE_KEY_03',
            ),
          },
          shards: {
            'shard-a': Shard(addRemotes: ['ms-03']),
          },
        ),
      );
      // #enddocregion

      // #docregion sharding_remove_remote_1
      await client.removeRemotesFromShard('shard-a', ['ms-03']);
      // #enddocregion

      // #docregion sharding_replication_shards_1
      await client.updateNetwork(
        UpdateNetworkOptions(
          shards: {
            'shard-a': Shard(remotes: ['ms-00', 'ms-01']),
            'shard-b': Shard(remotes: ['ms-01', 'ms-02']),
            'shard-c': Shard(remotes: ['ms-02', 'ms-00']),
          },
        ),
      );
      // #enddocregion

      // #docregion sharding_search_by_shard_1
      await client
          .index('movies')
          .search('batman', SearchQuery(filter: '_shard = "shard-a"'));
      // #enddocregion

      // #docregion sharding_setup_network_1
      await client.updateNetwork(
        UpdateNetworkOptions(
          leader: 'ms-00',
          self: 'ms-00',
          remotes: {
            'ms-00': Remote(
              url: 'http://ms-00.example.com:7700',
              searchApiKey: 'SEARCH_KEY_00',
              writeApiKey: 'WRITE_KEY_00',
            ),
            'ms-01': Remote(
              url: 'http://ms-01.example.com:7701',
              searchApiKey: 'SEARCH_KEY_01',
              writeApiKey: 'WRITE_KEY_01',
            ),
            'ms-02': Remote(
              url: 'http://ms-02.example.com:7702',
              searchApiKey: 'SEARCH_KEY_02',
              writeApiKey: 'WRITE_KEY_02',
            ),
          },
          shards: {
            'shard-a': Shard(remotes: ['ms-00']),
            'shard-b': Shard(remotes: ['ms-01']),
            'shard-c': Shard(remotes: ['ms-02']),
          },
        ),
      );
      // #enddocregion

      // #docregion sharding_update_shards_1
      await client.updateNetwork(
        UpdateNetworkOptions(
          shards: {
            'shard-a': Shard(remotes: ['ms-00', 'ms-01', 'ms-03']),
            'shard-b': Shard(remotes: ['ms-01', 'ms-02']),
            'shard-c': Shard(remotes: ['ms-02', 'ms-03']),
          },
        ),
      );
      // #enddocregion

      // #docregion sort_by_geo_point_1
      await client.index('restaurants').search(
            '',
            SearchQuery(
              filter: '_geoRadius(45.472735, 9.184019, 5000)',
              sort: ['_geoPoint(45.472735, 9.184019):asc'],
            ),
          );
      // #enddocregion

      void tenantTokenNoSdk() async {
        // #docregion tenant_token_guide_search_no_sdk_1
        final client = MeiliSearchClient('MEILISEARCH_URL', 'TENANT_TOKEN');
        await client.index('patient_medical_records').search('');
        // #enddocregion
      }

      // #docregion update_faceting_settings_max_values_per_facet_1
      await client
          .index('books')
          .updateFaceting(Faceting(maxValuesPerFacet: 20));
      // #enddocregion

      void updatingGuideVersion() async {
        // #docregion updating_guide_check_version_new_authorization_header
        final client =
            MeiliSearchClient('http://<your-domain-name>', 'API_KEY');
        await client.getVersion();
        // #enddocregion
      }

      // #docregion updating_guide_create_dump
      await client.createDump();
      // #enddocregion

      // #docregion use_geojson_format_1
      await client.index('neighborhoods').search(
            '',
            SearchQuery(filter: '_geoRadius(45.4700, 9.1880, 1000)'),
          );
      // #enddocregion

      // #docregion use_matching_strategy_1
      await client.index('movies').search(
            'batman dark knight',
            SearchQuery(matchingStrategy: MatchingStrategy.last),
          );
      // #enddocregion

      // #docregion use_matching_strategy_2
      await client.index('movies').search(
            'batman dark knight',
            SearchQuery(matchingStrategy: MatchingStrategy.all),
          );
      // #enddocregion
    });

    // skip this test, since it's only used for generating code samples
  }, skip: true);

// unformatted examples
/*
    // #docregion getting_started_add_documents
    // In the command line:
    // dart pub add meilisearch

    // In your .dart file:
    import 'package:meilisearch/meilisearch.dart';
    import 'dart:io';
    import 'dart:convert';

    var client = MeiliSearchClient('MEILISEARCH_URL', 'aSampleMasterKey');

    final json = await File('movies.json').readAsString();

    await client.index('movies').addDocumentsJson(json, primaryKey: 'id');
    // #enddocregion
*/
}
