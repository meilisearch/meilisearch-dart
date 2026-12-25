import 'package:meilisearch/meilisearch.dart';
import 'package:test/test.dart';

import 'utils/client.dart';
import 'utils/wait_for.dart';

void main() {
  group('Settings', () {
    setUpClient();
    late String uid;
    late MeiliSearchIndex index;

    setUp(() async {
      uid = randomUid();
      await client.createIndex(uid).waitFor(client: client);
      index = await client.getIndex(uid);
    });

    test('Getting the default settings', () async {
      final settings = await index.getSettings();

      expect(settings.displayedAttributes, equals(['*']));
    });

    test('Update the settings', () async {
      await index
          .updateSettings(
            IndexSettings(
              stopWords: ['is', 'or', 'and', 'to'],
              displayedAttributes: ['name'],
              searchableAttributes: ['name'],
              synonyms: <String, List<String>>{
                'male': ['man'],
                'female': ['woman'],
              },
              distinctAttribute: 'movie_id',
              sortableAttributes: ['genre', 'title'],
              typoTolerance: TypoTolerance(
                disableOnAttributes: ['genre'],
                disableOnWords: ['prince'],
                enabled: true,
                minWordSizeForTypos: MinWordSizeForTypos(
                  oneTypo: 3,
                ),
              ),
              faceting: Faceting(
                maxValuesPerFacet: 200,
                sortFacetValuesBy: {
                  '*': FacetingSortTypes.count,
                  'genres': FacetingSortTypes.alpha,
                },
              ),
              searchCutoffMs: 150,
            ),
          )
          .waitFor(client: client);

      final settings = await index.getSettings();
      expect(settings.displayedAttributes, equals(['name']));
      expect(settings.searchableAttributes, equals(['name']));
      expect(settings.stopWords, contains('is'));
      expect(
        settings.synonyms,
        equals(<String, List<String>>{
          'male': ['man'],
          'female': ['woman'],
        }),
      );
      expect(settings.distinctAttribute, equals('movie_id'));
      expect(settings.sortableAttributes, equals(['genre', 'title']));
      expect(settings.typoTolerance?.disableOnAttributes, contains('genre'));
      expect(settings.typoTolerance?.disableOnWords, contains('prince'));
      expect(settings.typoTolerance?.minWordSizeForTypos?.oneTypo, equals(3));
      expect(settings.faceting?.maxValuesPerFacet, equals(200));
      expect(settings.searchCutoffMs, equals(150));
      expect(
        settings.faceting?.sortFacetValuesBy,
        allOf(
          isNotNull,
          isNotEmpty,
          containsPair('*', FacetingSortTypes.count),
          containsPair('genres', FacetingSortTypes.alpha),
        ),
      );
    });

    test('Update the settings keeps the settings not provided', () async {
      await index.updateEmbedders({
        'default': UserProvidedEmbedder(dimensions: 3)
      }).waitFor(client: client);
      await index.updateDisplayedAttributes(['name']).waitFor(client: client);

      await index
          .updateSettings(IndexSettings(stopWords: ['the']))
          .waitFor(client: client);

      final settings = await index.getSettings();
      expect(settings.stopWords, equals(['the']));
      expect(settings.displayedAttributes, equals(['name']));
      expect(settings.embedders?.keys, equals(['default']));
    });

    test('Settings toMap does not send unset fields', () {
      expect(IndexSettings(stopWords: ['the']).toMap(), {
        'stopWords': ['the'],
      });
    });

    group('Embedders', () {
      test('Update keeps the embedders not provided', () async {
        await index.updateEmbedders({
          'first': UserProvidedEmbedder(dimensions: 3)
        }).waitFor(client: client);
        final task = await index.updateEmbedders({
          'second': UserProvidedEmbedder(dimensions: 3)
        }).waitFor(client: client);

        expect(task.status, 'succeeded');
        final embedders = await index.getEmbedders();
        expect(embedders?.keys, unorderedEquals(['first', 'second']));
      });

      test('Partial update keeps the fields not provided', () async {
        await index.updateEmbedders({
          'default': UserProvidedEmbedder(dimensions: 3, binaryQuantized: true)
        }).waitFor(client: client);
        await index.updateEmbedders({
          'openAi': OpenAiEmbedder(
            apiKey: 'fake-key',
            model: 'text-embedding-3-small',
            documentTemplate: 'A book titled {{doc.title}}',
          )
        }).waitFor(client: client);

        final distribution = DistributionShift(mean: 0.7, sigma: 0.3);
        final task = await index.updateEmbedders({
          'default': UserProvidedEmbedder(
            dimensions: 3,
            distribution: distribution,
          ),
          'openAi': OpenAiEmbedder(distribution: distribution),
        }).waitFor(client: client);

        expect(task.status, 'succeeded');
        final embedders = await index.getEmbedders();
        final userProvided = embedders?['default'] as UserProvidedEmbedder;
        expect(userProvided.binaryQuantized, isTrue);
        expect(userProvided.distribution?.toMap(), distribution.toMap());
        final openAi = embedders?['openAi'] as OpenAiEmbedder;
        expect(openAi.documentTemplate, 'A book titled {{doc.title}}');
        expect(openAi.apiKey, isNotNull);
        expect(openAi.distribution?.toMap(), distribution.toMap());
      });

      test('toMap does not send unset fields', () {
        expect(OpenAiEmbedder(apiKey: 'key').toMap(), {
          'source': 'openAi',
          'apiKey': 'key',
        });
        expect(HuggingFaceEmbedder(model: 'model', revision: 'main').toMap(), {
          'source': 'huggingFace',
          'model': 'model',
          'revision': 'main',
        });
        expect(UserProvidedEmbedder(dimensions: 3).toMap(), {
          'source': 'userProvided',
          'dimensions': 3,
        });
        expect(
          RestEmbedder(url: 'http://localhost', request: {}, response: {})
              .toMap(),
          {
            'source': 'rest',
            'url': 'http://localhost',
            'request': <String, Object?>{},
            'response': <String, Object?>{},
          },
        );
        expect(OllamaEmbedder(model: 'model').toMap(), {
          'source': 'ollama',
          'model': 'model',
        });
      });

      test('HuggingFaceEmbedder fromMap reads the revision', () {
        final embedder = HuggingFaceEmbedder.fromMap(
            {'source': 'huggingFace', 'revision': 'main'});
        expect(embedder.revision, 'main');
      });
    });

    test('Reseting the settings', () async {
      await index
          .updateDisplayedAttributes(['displayName']).waitFor(client: client);
      await index.resetSettings().waitFor(client: client);

      final settings = await index.getSettings();

      expect(settings.displayedAttributes, equals(['*']));
    });

    test('Getting, setting, and deleting filterable attributes', () async {
      final updatedFilterableAttributes = ['director'];
      await index
          .updateFilterableAttributes(updatedFilterableAttributes)
          .waitFor(client: client);

      var filterableAttributes = await index.getFilterableAttributes();
      expect(filterableAttributes, updatedFilterableAttributes);

      await index.resetFilterableAttributes().waitFor(client: client);

      filterableAttributes = await index.getFilterableAttributes();
      expect(filterableAttributes, <String>[]);
    });

    test('Getting, setting, and deleting displayed attributes', () async {
      final updatedDisplayedAttributes = ['genre', 'title'];
      await index
          .updateDisplayedAttributes(updatedDisplayedAttributes)
          .waitFor(client: client);
      var displayedAttributes = await index.getDisplayedAttributes();
      expect(displayedAttributes, updatedDisplayedAttributes);
      await index.resetDisplayedAttributes().waitFor(client: client);
      displayedAttributes = await index.getDisplayedAttributes();
      expect(displayedAttributes, ['*']);
    });

    test('Getting, setting, and deleting distinct attribute', () async {
      final updatedDistinctAttribute = 'movie_id';
      await index
          .updateDistinctAttribute(updatedDistinctAttribute)
          .waitFor(client: client);
      var distinctAttribute = await index.getDistinctAttribute();
      expect(distinctAttribute, updatedDistinctAttribute);
      await index.resetDistinctAttribute().waitFor(client: client);
      distinctAttribute = await index.getDistinctAttribute();
      expect(distinctAttribute, null);
    });

    test('Getting, setting, and deleting ranking rules', () async {
      final defaultRankingRules = await index.getRankingRules();
      final updatedRankingRules = [
        'exactness',
        'attribute',
        'proximity',
        'typo'
      ];
      await index
          .updateRankingRules(updatedRankingRules)
          .waitFor(client: client);
      final updatedRules = await index.getRankingRules();
      expect(updatedRules, updatedRankingRules);
      await index.resetRankingRules().waitFor(client: client);
      final resetRules = await index.getRankingRules();
      expect(resetRules, defaultRankingRules);
    });

    group('separator tokens', () {
      Future<List<String>> doUpdate() async {
        final toUpdate = <String>['zz', 'ff'];
        var response =
            await index.updateSeparatorTokens(toUpdate).waitFor(client: client);

        expect(response.status, "succeeded");
        return toUpdate;
      }

      test("Get", () async {
        final initial = await index.getSeparatorTokens();
        final initialFromSettings =
            await index.getSettings().then((value) => value.separatorTokens);

        expect(
          initial,
          equals(initialFromSettings),
        );
      });

      test("Update", () async {
        final toUpdate = await doUpdate();

        final afterUpdate = await index.getSeparatorTokens();
        final afterUpdateFromSettings =
            await index.getSettings().then((value) => value.separatorTokens);
        expect(
          afterUpdateFromSettings,
          unorderedEquals(toUpdate),
        );
        expect(
          afterUpdate,
          unorderedEquals(toUpdate),
        );
      });

      test("Reset", () async {
        //first update, then reset
        await doUpdate();
        final response =
            await index.resetSeparatorTokens().waitFor(client: client);

        expect(response.status, 'succeeded');
        final afterReset = await index.getSeparatorTokens();
        final afterResetFromSettings =
            await index.getSettings().then((value) => value.separatorTokens);
        expect(
          afterReset,
          equals(<String>[]),
        );
        expect(
          afterResetFromSettings,
          equals(<String>[]),
        );
      });
    });
    group('Non separator tokens', () {
      Future<List<String>> doUpdate() async {
        final toUpdate = <String>['/'];
        var response = await index
            .updateNonSeparatorTokens(toUpdate)
            .waitFor(client: client);

        expect(response.status, "succeeded");
        return toUpdate;
      }

      test("Get", () async {
        final initial = await index.getNonSeparatorTokens();
        final initialFromSettings =
            await index.getSettings().then((value) => value.nonSeparatorTokens);

        expect(
          initial,
          equals(initialFromSettings),
        );
      });

      test("Update", () async {
        final toUpdate = await doUpdate();

        final afterUpdate = await index.getNonSeparatorTokens();
        final afterUpdateFromSettings =
            await index.getSettings().then((value) => value.nonSeparatorTokens);
        expect(
          afterUpdateFromSettings,
          unorderedEquals(toUpdate),
        );
        expect(
          afterUpdate,
          unorderedEquals(toUpdate),
        );
      });

      test("Reset", () async {
        //first update, then reset
        await doUpdate();
        final response =
            await index.resetNonSeparatorTokens().waitFor(client: client);

        expect(response.status, 'succeeded');
        final afterReset = await index.getNonSeparatorTokens();
        final afterResetFromSettings =
            await index.getSettings().then((value) => value.nonSeparatorTokens);
        expect(
          afterReset,
          equals(<String>[]),
        );
        expect(
          afterResetFromSettings,
          equals(<String>[]),
        );
      });
    });

    test('Getting, setting, and deleting searchable attributes', () async {
      final updatedSearchableAttributes = ['title', 'id'];
      await index
          .updateSearchableAttributes(updatedSearchableAttributes)
          .waitFor(client: client);
      var searchableAttributes = await index.getSearchableAttributes();
      expect(searchableAttributes, updatedSearchableAttributes);
      await index.resetSearchableAttributes().waitFor(client: client);
      searchableAttributes = await index.getSearchableAttributes();
      expect(searchableAttributes, ['*']);
    });

    test('Getting, setting, and deleting stop words', () async {
      final updatedStopWords = ['a', 'of', 'the'];

      await index.updateStopWords(updatedStopWords).waitFor(client: client);
      var stopWords = await index.getStopWords();
      expect(stopWords, updatedStopWords);
      await index.resetStopWords().waitFor(client: client);
      stopWords = await index.getStopWords();
      expect(stopWords, <String>[]);
    });

    test('Getting, setting, and deleting synonyms', () async {
      final updatedSynonyms = {
        'large': ['big'],
        'small': ['little']
      };

      await index.updateSynonyms(updatedSynonyms).waitFor(client: client);
      final synonyms = await index.getSynonyms();
      expect(synonyms, updatedSynonyms);
      await index.resetSynonyms().waitFor(client: client);
      final resetSynonyms = await index.getSynonyms();
      expect(resetSynonyms, <String, List<String>>{});
    });

    test('Getting, setting, and deleting sortable attributes', () async {
      final updatedSortableAttributes = ['genre', 'title'];
      await index
          .updateSortableAttributes(updatedSortableAttributes)
          .waitFor(client: client);
      final sortableAttributes = await index.getSortableAttributes();
      expect(sortableAttributes, updatedSortableAttributes);
      await index.resetSortableAttributes().waitFor(client: client);
      final resetSortablettributes = await index.getSortableAttributes();
      expect(resetSortablettributes, <String>[]);
    });

    group('Typo Tolerance', () {
      Future<TypoTolerance> doUpdate() async {
        final toUpdate = TypoTolerance(
          enabled: false,
          disableOnWords: ["hello", "world"],
          disableOnAttributes: [
            'attribute',
            'hello',
          ],
          minWordSizeForTypos: MinWordSizeForTypos(
            oneTypo: 4,
            twoTypos: 10,
          ),
        );

        await index.updateTypoTolerance(toUpdate).waitFor(client: client);

        return toUpdate;
      }

      test("Get", () async {
        final initial = await index.getTypoTolerance();
        final initialFromSettings =
            await index.getSettings().then((value) => value.typoTolerance);

        expect(
          initial.toMap(),
          equals(initialFromSettings?.toMap()),
        );
      });

      test("Update", () async {
        final toUpdate = await doUpdate();

        final afterUpdate = await index.getTypoTolerance();
        final afterUpdateFromSettings =
            await index.getSettings().then((value) => value.typoTolerance);

        expect(
          afterUpdateFromSettings?.toMap(),
          equals(afterUpdate.toMap()),
        );
        expect(
          afterUpdate.toMap(),
          containsPair('enabled', toUpdate.enabled),
        );
        expect(afterUpdate.disableOnWords, toUpdate.disableOnWords);
        expect(afterUpdate.disableOnAttributes, toUpdate.disableOnAttributes);
        expect(afterUpdate.minWordSizeForTypos?.toMap(),
            toUpdate.minWordSizeForTypos?.toMap());
      });

      test("Partial update keeps the fields not provided", () async {
        await doUpdate();
        await index
            .updateTypoTolerance(TypoTolerance(disableOnWords: ['foo']))
            .waitFor(client: client);

        final afterUpdate = await index.getTypoTolerance();
        expect(afterUpdate.enabled, isFalse);
        expect(afterUpdate.disableOnWords, ['foo']);
        expect(afterUpdate.disableOnAttributes, ['attribute', 'hello']);
        expect(afterUpdate.minWordSizeForTypos?.oneTypo, 4);
        expect(afterUpdate.minWordSizeForTypos?.twoTypos, 10);
      });

      test("toMap does not send unset fields", () {
        expect(TypoTolerance(enabled: false).toMap(), {'enabled': false});
        expect(
          TypoTolerance(minWordSizeForTypos: MinWordSizeForTypos(oneTypo: 4))
              .toMap(),
          {
            'minWordSizeForTypos': {'oneTypo': 4},
          },
        );
      });

      test("Reset", () async {
        //first update, then reset
        await doUpdate();
        final response =
            await index.resetTypoTolerance().waitFor(client: client);

        expect(response.status, 'succeeded');
        final afterReset = await index.getTypoTolerance();
        final afterResetFromSettings =
            await index.getSettings().then((value) => value.typoTolerance);
        final defaults = {
          'enabled': true,
          'disableOnAttributes': <String>[],
          'disableOnWords': <String>[],
          'disableOnNumbers': false,
          'minWordSizeForTypos': {'oneTypo': 5, 'twoTypos': 9},
        };
        expect(afterReset.toMap(), equals(defaults));
        expect(afterResetFromSettings?.toMap(), equals(defaults));
      });
    });

    group('Pagination', () {
      Future<Pagination> doUpdate() async {
        final toUpdate = Pagination(
          maxTotalHits: 2000,
        );
        var response =
            await index.updatePagination(toUpdate).waitFor(client: client);

        expect(response.status, "succeeded");
        return toUpdate;
      }

      test("Get", () async {
        final initial = await index.getPagination();
        final initialFromSettings =
            await index.getSettings().then((value) => value.pagination);

        expect(
          initial.toMap(),
          equals(initialFromSettings?.toMap()),
        );
      });

      test("Update", () async {
        final toUpdate = await doUpdate();

        final afterUpdate = await index.getPagination();
        final afterUpdateFromSettings =
            await index.getSettings().then((value) => value.pagination);
        expect(
          afterUpdateFromSettings?.toMap(),
          equals(toUpdate.toMap()),
        );
        expect(
          afterUpdate.toMap(),
          equals(toUpdate.toMap()),
        );
      });

      test("Reset", () async {
        //first update, then reset
        await doUpdate();
        final response = await index.resetPagination().waitFor(client: client);

        expect(response.status, 'succeeded');
        final afterReset = await index.getPagination();
        final afterResetFromSettings =
            await index.getSettings().then((value) => value.pagination);
        expect(
          afterReset.toMap(),
          equals(Pagination().toMap()),
        );
        expect(
          afterResetFromSettings?.toMap(),
          equals(Pagination().toMap()),
        );
      });
    });

    group('Faceting', () {
      const defaultFaceting = Faceting(
        maxValuesPerFacet: 100,
        sortFacetValuesBy: {
          '*': FacetingSortTypes.alpha,
        },
      );

      Future<Faceting> doUpdate() async {
        final toUpdate = Faceting(
          maxValuesPerFacet: 200,
          sortFacetValuesBy: {
            '*': FacetingSortTypes.count,
            'genres': FacetingSortTypes.alpha,
          },
        );
        var response =
            await index.updateFaceting(toUpdate).waitFor(client: client);

        expect(response.status, "succeeded");
        return toUpdate;
      }

      test("Get", () async {
        final initial = await index.getFaceting();
        final initialFromSettings =
            await index.getSettings().then((value) => value.faceting);

        expect(
          initial.toMap(),
          initialFromSettings?.toMap(),
        );
        expect(
          initial.toMap(),
          defaultFaceting.toMap(),
        );
      });

      test("Update", () async {
        final toUpdate = await doUpdate();

        final afterUpdate = await index.getFaceting();
        final afterUpdateFromSettings =
            await index.getSettings().then((value) => value.faceting);
        expect(
          afterUpdateFromSettings?.toMap(),
          equals(toUpdate.toMap()),
        );
        expect(
          afterUpdate.toMap(),
          equals(toUpdate.toMap()),
        );
      });

      test("Reset", () async {
        //first update, then reset
        await doUpdate();
        final response = await index.resetFaceting().waitFor(client: client);

        expect(response.status, 'succeeded');
        final afterReset = await index.getFaceting();
        final afterResetFromSettings =
            await index.getSettings().then((value) => value.faceting);
        expect(
          afterReset.toMap(),
          equals(defaultFaceting.toMap()),
        );
        expect(
          afterResetFromSettings?.toMap(),
          equals(defaultFaceting.toMap()),
        );
      });
    });

    group('Search cutoff', () {
      test("Get", () async {
        final initial = await index.getSearchCutoffMs();
        final initialFromSettings =
            await index.getSettings().then((value) => value.searchCutoffMs);

        expect(initial, isNull);
        expect(initialFromSettings, isNull);
      });

      test("Update", () async {
        final response =
            await index.updateSearchCutoffMs(150).waitFor(client: client);

        expect(response.status, 'succeeded');
        final afterUpdate = await index.getSearchCutoffMs();
        final afterUpdateFromSettings =
            await index.getSettings().then((value) => value.searchCutoffMs);
        expect(afterUpdate, 150);
        expect(afterUpdateFromSettings, 150);
      });

      test("Update with null", () async {
        await index.updateSearchCutoffMs(150).waitFor(client: client);
        final response =
            await index.updateSearchCutoffMs(null).waitFor(client: client);

        expect(response.status, 'succeeded');
        final afterUpdate = await index.getSearchCutoffMs();
        final afterUpdateFromSettings =
            await index.getSettings().then((value) => value.searchCutoffMs);
        expect(afterUpdate, isNull);
        expect(afterUpdateFromSettings, isNull);
      });

      test("Global settings update with null preserves cutoff", () async {
        await index.updateSearchCutoffMs(150).waitFor(client: client);
        await index
            .updateSettings(IndexSettings(searchCutoffMs: null))
            .waitFor(client: client);

        expect(await index.getSearchCutoffMs(), 150);
      });

      test("Reset", () async {
        await index.updateSearchCutoffMs(150).waitFor(client: client);
        final response =
            await index.resetSearchCutoffMs().waitFor(client: client);

        expect(response.status, 'succeeded');
        final afterReset = await index.getSearchCutoffMs();
        final afterResetFromSettings =
            await index.getSettings().then((value) => value.searchCutoffMs);
        expect(afterReset, isNull);
        expect(afterResetFromSettings, isNull);
      });

      test("toMap does not send unset fields", () {
        expect(IndexSettings().toMap(), isEmpty);
        expect(IndexSettings(searchCutoffMs: null).toMap(), isEmpty);
        expect(
          IndexSettings(searchCutoffMs: 150).toMap(),
          {'searchCutoffMs': 150},
        );
      });
    });
  });

  test('code samples', () async {
    // #docregion faceted_search_update_settings_1
    await client
        .index('books')
        .updateFilterableAttributes(['genres', 'rating', 'language']);
    // #enddocregion

    // #docregion synonyms_guide_1
    await client.index('movies').updateSynonyms({
      'great': ['fantastic'],
      'fantastic': ['great'],
    });
    // #enddocregion
  });
}
