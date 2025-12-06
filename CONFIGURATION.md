# Configuration Guide

This guide explains how to configure the autocomplete behavior.

## Number of Suggestions

### Default Behavior

By default, the system returns **up to 7 suggestions** for each query, sorted by relevance score.

### Changing the Default

#### Option 1: Change the Global Default

Edit `/lib/mongol_autocomplete_service.dart`:

```dart
class InputMethodService {
  static const int MAX_SUGGESTIONS = 7; // Change this number
  // ...
}
```

**Examples:**
- `MAX_SUGGESTIONS = 3` - Return top 3 suggestions (faster)
- `MAX_SUGGESTIONS = 7` - Return top 7 suggestions (default)
- `MAX_SUGGESTIONS = 10` - Return top 10 suggestions (more options)
- `MAX_SUGGESTIONS = 1` - Return only best match (IME behavior)

#### Option 2: Per-Query Override

Call `makeWord()` with a custom limit:

```dart
// Get default 7 suggestions
final suggestions = await service.makeWord('hello');

// Get only 3 suggestions
final topThree = await service.makeWord('hello', maxResults: 3);

// Get 10 suggestions
final topTen = await service.makeWord('hello', maxResults: 10);

// Get single best match (like traditional IME)
final bestMatch = await service.makeWord('hello', maxResults: 1);
```

## Filtering Threshold

Control how strict the matching is by adjusting the Jaro-Winkler threshold.

Edit `/lib/algorithm/score_marker.dart`:

```dart
class ScoreMarker {
  // Minimum similarity score to include a suggestion
  static const minJaroWinklerScore = 0.7;
  // ...
}
```

**Threshold Values:**

| Value | Behavior | Use Case |
|-------|----------|----------|
| 0.9 - 1.0 | Very strict | Only near-perfect matches |
| 0.7 - 0.9 | Moderate | Good balance (default: 0.7) |
| 0.5 - 0.7 | Permissive | More suggestions, less accurate |
| < 0.5 | Very permissive | Many suggestions, may be noisy |

## Cache Size

Control how many recent searches are cached.

Edit `/lib/mongol_autocomplete_service.dart`:

```dart
class InputMethodService {
  static const int CACHE_SIZE = 100; // Change this number
  // ...
}
```

**Recommendations:**

| Cache Size | Memory | Use Case |
|------------|--------|----------|
| 50 | ~25KB | Memory-constrained devices |
| 100 | ~50KB | Default, good balance |
| 200 | ~100KB | Power users, heavy usage |
| 500 | ~250KB | Desktop apps with plenty of RAM |

## Debounce Delay

Control the delay before triggering real-time search.

Edit `/example/lib/autocomplete_provider.dart`:

```dart
class AutocompleteProvider extends ChangeNotifier {
  static const Duration debounceDuration = Duration(milliseconds: 300);
  // ...
}
```

**Delay Values:**

| Delay (ms) | Behavior | Use Case |
|------------|----------|----------|
| 100-200 | Very responsive | Fast typists, good network |
| 300 | Balanced | Default, good for most users |
| 500-1000 | Conservative | Slow devices, poor network |

## Performance Tuning

### For Speed (Fewer but faster results)

```dart
// In mongol_autocomplete_service.dart
static const int MAX_SUGGESTIONS = 3;
static const int CACHE_SIZE = 200;

// In score_marker.dart
static const minJaroWinklerScore = 0.85; // Stricter
```

### For Variety (More suggestions)

```dart
// In mongol_autocomplete_service.dart
static const int MAX_SUGGESTIONS = 10;
static const int CACHE_SIZE = 100;

// In score_marker.dart
static const minJaroWinklerScore = 0.6; // More permissive
```

### For IME Behavior (Single best match)

```dart
// In mongol_autocomplete_service.dart
static const int MAX_SUGGESTIONS = 1;
static const int CACHE_SIZE = 200; // More cache for speed

// In score_marker.dart
static const minJaroWinklerScore = 0.8; // High quality
```

## Word Database

### Frequency Threshold

Control which words are loaded into memory.

Edit `/lib/mongol_autocomplete_service.dart`:

```dart
class InputMethodService {
  static const int FREQUENCY_BOUND = 44; // Only load words with frequency > 44
  // ...
}
```

**Lower value** = More words = Slower initialization but more suggestions
**Higher value** = Fewer words = Faster initialization but fewer suggestions

## Example: IME Keyboard Configuration

For a traditional input method editor (showing one best option):

```dart
// In mongol_autocomplete_service.dart
class InputMethodService {
  static const int MAX_SUGGESTIONS = 1;      // Single suggestion
  static const int CACHE_SIZE = 200;         // Lots of caching
  static const int FREQUENCY_BOUND = 50;     // High-quality words only
}

// In score_marker.dart
class ScoreMarker {
  static const minJaroWinklerScore = 0.85;  // Very strict matching
}

// In autocomplete_provider.dart
class AutocompleteProvider {
  static const Duration debounceDuration = Duration(milliseconds: 200); // Quick response
}
```

## Example: Autocomplete Widget Configuration

For showing multiple suggestions in a dropdown:

```dart
// In mongol_autocomplete_service.dart
class InputMethodService {
  static const int MAX_SUGGESTIONS = 7;      // Multiple options
  static const int CACHE_SIZE = 100;         // Balanced caching
  static const int FREQUENCY_BOUND = 44;     // Good word coverage
}

// In score_marker.dart
class ScoreMarker {
  static const minJaroWinklerScore = 0.7;   // Moderate matching
}

// In autocomplete_provider.dart
class AutocompleteProvider {
  static const Duration debounceDuration = Duration(milliseconds: 300); // Balanced
}
```

## Runtime Configuration

You can also configure per-query:

```dart
// Example: Different configurations for different contexts
class MyIME {
  final service = InputMethodService();

  // Quick autocomplete: fewer suggestions
  Future<List<String>> quickAutocomplete(String input) async {
    return await service.makeWord(input, maxResults: 3);
  }

  // Full autocomplete: more suggestions
  Future<List<String>> fullAutocomplete(String input) async {
    return await service.makeWord(input, maxResults: 10);
  }

  // Best match only: IME mode
  Future<String?> bestMatch(String input) async {
    final results = await service.makeWord(input, maxResults: 1);
    return results.isNotEmpty ? results.first : null;
  }
}
```

## Testing Your Configuration

After changing configuration values:

1. **Clean and rebuild**:
   ```bash
   flutter clean
   flutter pub get
   cd example && flutter pub get
   ```

2. **Run tests**:
   ```bash
   flutter test
   ```

3. **Test in app**:
   - Type different queries
   - Check number of suggestions
   - Verify response time
   - Monitor console logs

4. **Benchmark**:
   - Tap "Benchmark" button in example app
   - Check average response time
   - Verify cache hit rates

## Troubleshooting

### Too Few Suggestions?
- Lower `minJaroWinklerScore` (e.g., from 0.7 to 0.6)
- Increase `MAX_SUGGESTIONS` (e.g., from 7 to 10)
- Lower `FREQUENCY_BOUND` (e.g., from 44 to 30)

### Too Many Irrelevant Suggestions?
- Raise `minJaroWinklerScore` (e.g., from 0.7 to 0.85)
- Decrease `MAX_SUGGESTIONS` (e.g., from 7 to 3)
- Raise `FREQUENCY_BOUND` (e.g., from 44 to 60)

### Slow Performance?
- Decrease `MAX_SUGGESTIONS`
- Increase `CACHE_SIZE`
- Increase `FREQUENCY_BOUND`
- Increase `debounceDuration`

### High Memory Usage?
- Decrease `CACHE_SIZE`
- Increase `FREQUENCY_BOUND`
- Decrease `MAX_SUGGESTIONS`

## Best Practices

1. **Test with real users** - Different users have different preferences
2. **Monitor performance** - Use the benchmark tool regularly
3. **A/B test** - Try different configurations and measure satisfaction
4. **Consider context** - Mobile vs desktop may need different settings
5. **Profile memory** - Use Flutter DevTools to monitor memory usage

## Questions?

If you need help configuring for a specific use case, check:
- [PERFORMANCE.md](PERFORMANCE.md) - Performance optimization
- [TESTING_GUIDE.md](TESTING_GUIDE.md) - How to test changes
- [README.md](README.md) - General documentation
