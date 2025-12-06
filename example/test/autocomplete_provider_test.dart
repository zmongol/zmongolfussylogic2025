import 'package:flutter_test/flutter_test.dart';
import 'package:example/autocomplete_provider.dart';

void main() {
  group('AutocompleteProvider', () {
    late AutocompleteProvider provider;

    setUp(() {
      provider = AutocompleteProvider();
    });

    test('initial state is initializing', () {
      expect(provider.state, equals(AutocompleteState.initializing));
      expect(provider.isInitializing, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.isReady, isFalse);
      expect(provider.suggestions, isEmpty);
    });

    test('getSuggestions with empty input clears suggestions', () async {
      await provider.getSuggestions('');

      expect(provider.suggestions, isEmpty);
    });

    test('state properties work correctly', () {
      expect(provider.isInitializing, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.isReady, isFalse);
    });

    test('errorMessage is initially null', () {
      expect(provider.errorMessage, isNull);
    });
  });
}
