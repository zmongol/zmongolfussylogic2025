import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mongol/mongol.dart';
import 'package:ime_mongol_package/model/suggest_word.dart';
import 'autocomplete_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AutocompleteProvider()..initialize(),
      child: MaterialApp(
        title: 'Mongol Autocomplete Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const MyHomePage(title: 'Mongol Autocomplete Demo'),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'demo',
            onPressed: () {
              _controller.clear();
              context.read<AutocompleteProvider>().runPerLetterDemo('monggol');
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Demo'),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.extended(
            heroTag: 'benchmark',
            onPressed: () {
              context.read<AutocompleteProvider>().runBenchmark();
            },
            icon: const Icon(Icons.speed),
            label: const Text('Benchmark'),
          ),
        ],
      ),
      body: Consumer<AutocompleteProvider>(
        builder: (context, provider, child) {
          if (provider.isInitializing) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Initializing autocomplete service...'),
                ],
              ),
            );
          }

          return Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          labelText: 'Enter Latin text',
                          border: OutlineInputBorder(),
                          hintText: 'Type to search with auto-suggestions',
                        ),
                        onChanged: (value) {
                          // Use debounced search for real-time suggestions
                          provider.getSuggestionsDebounced(value);
                        },
                        onSubmitted: (value) {
                          // Immediate search on submit
                          provider.getSuggestions(value);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: provider.isLoading
                          ? null
                          : () => provider.getSuggestions(_controller.text),
                      icon: provider.isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.search),
                      label: const Text('Generate'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_controller.text.isNotEmpty)
                          Text(
                            'Input: "${_controller.text}"',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              'Suggestions: ${provider.suggestions.length}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (provider.isLoading) ...[
                              const SizedBox(width: 8),
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _buildSuggestions(provider.suggestions),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSuggestions(List<SuggestWord> suggestWords) {
    if (suggestWords.isEmpty) {
      return const Center(
        child: Text('No suggestions yet. Enter text and press Generate.'),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logic explanation box
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Computer Reasoning Logic',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Suggestions are ranked by DATABASE FREQUENCY (higher = more common word).',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'The frequency number shows how often each word appears in the Mongolian language corpus. '
                  'Words with higher frequency are ranked first because they are more commonly used in real text.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              'Showing ${suggestWords.length} suggestion${suggestWords.length > 1 ? 's' : ''}:',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            children: suggestWords.asMap().entries.map((entry) {
              final index = entry.key;
              final suggestWord = entry.value;
              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  MongolText(
                    suggestWord.str,
                    style: const TextStyle(
                      fontFamily: 'z52haratig',
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Freq: ${suggestWord.frequency}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
