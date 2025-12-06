import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:ime_mongol_package/mongol_autocomplete_service.dart';
import 'package:ime_mongol_package/model/suggest_word.dart';

enum AutocompleteState {
  initializing,
  ready,
  loading,
  error,
}

class AutocompleteProvider extends ChangeNotifier {
  final _service = InputMethodService();
  AutocompleteState _state = AutocompleteState.initializing;
  List<SuggestWord> _suggestions = [];
  String? _errorMessage;
  Timer? _debounceTimer;
  String? _lastQuery;

  // Reduced debounce for more responsive per-letter updates
  static const Duration debounceDuration = Duration(milliseconds: 150);

  AutocompleteState get state => _state;
  List<SuggestWord> get suggestions => _suggestions;
  String? get errorMessage => _errorMessage;
  bool get isInitializing => _state == AutocompleteState.initializing;
  bool get isLoading => _state == AutocompleteState.loading;
  bool get isReady => _state == AutocompleteState.ready;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  Future<void> initialize() async {
    try {
      _state = AutocompleteState.initializing;
      notifyListeners();

      await _service.initialize();

      _state = AutocompleteState.ready;
      notifyListeners();
    } catch (e) {
      _state = AutocompleteState.error;
      _errorMessage = 'Failed to initialize: $e';
      notifyListeners();
    }
  }

  /// Get suggestions with debouncing to avoid excessive calls
  void getSuggestionsDebounced(String input) {
    _debounceTimer?.cancel();
    _lastQuery = input;

    if (input.isEmpty) {
      _suggestions = [];
      _state = AutocompleteState.ready;
      notifyListeners();
      return;
    }

    // Show loading state immediately for visual feedback
    if (_state != AutocompleteState.loading) {
      _state = AutocompleteState.loading;
      notifyListeners();
    }

    _debounceTimer = Timer(debounceDuration, () {
      getSuggestions(input);
    });
  }

  /// Get suggestions immediately (no debouncing)
  Future<void> getSuggestions(String input) async {
    if (input.isEmpty) {
      _suggestions = [];
      _state = AutocompleteState.ready;
      notifyListeners();
      return;
    }

    try {
      _state = AutocompleteState.loading;
      notifyListeners();

      final suggestWords = await _service.makeWord(input);

      // Always update - show how suggestions change per letter
      if (input == _lastQuery) {
        _suggestions = suggestWords;
        _state = AutocompleteState.ready;
        notifyListeners();
      }
    } catch (e) {
      if (input == _lastQuery) {
        _state = AutocompleteState.error;
        _errorMessage = 'Failed to get suggestions: $e';
        _suggestions = [];
        notifyListeners();
      }
    }
  }

  /// Clear the cache to free memory
  void clearCache() {
    _service.clearCache();
  }

  Future<void> runBenchmark() async {
    final stopwatch = Stopwatch()..start();
    final words = [
      'bodogsan',
      'ulaganbagator',
      'hudelmuri',
      'amerika',
      'horcabagator',
      'abogsan',
    ];

    final results = <String, int>{};

    for (final word in words) {
      final sw = Stopwatch()..start();
      await _service.makeWord(word);
      sw.stop();
      results[word] = sw.elapsedMilliseconds;
    }

    stopwatch.stop();

    if (kDebugMode) {
      print('\n=== Benchmark Results ===');
      for (final entry in results.entries) {
        print('${entry.key}: ${entry.value}ms');
      }
      print('Total: ${stopwatch.elapsedMilliseconds}ms');
      print('Average: ${(stopwatch.elapsedMilliseconds / words.length).toStringAsFixed(1)}ms');
      print('========================\n');
    }
  }

  /// Demo: Show how suggestions change per letter
  Future<void> runPerLetterDemo(String word) async {
    if (kDebugMode) {
      print('\n=== Per-Letter Demo: "$word" ===');
    }

    for (int i = 1; i <= word.length; i++) {
      final partial = word.substring(0, i);
      _lastQuery = partial;

      final suggestions = await _service.makeWord(partial);

      _suggestions = suggestions;
      _state = AutocompleteState.ready;
      notifyListeners();

      if (kDebugMode) {
        print('Input: "$partial" → ${suggestions.length} suggestions');
        for (int j = 0; j < suggestions.length && j < 3; j++) {
          print('  ${j + 1}. ${suggestions[j].str} (freq: ${suggestions[j].frequency})');
        }
      }

      // Small delay to show the changes
      await Future.delayed(const Duration(milliseconds: 500));
    }

    if (kDebugMode) {
      print('=== Demo Complete ===\n');
    }
  }
}
