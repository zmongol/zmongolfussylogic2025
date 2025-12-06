import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';

/// Word Bank GUI Manager - Browse and delete words from the database
///
/// Usage:
///   flutter run -d macos bin/word_bank_gui.dart
///   flutter run -d windows bin/word_bank_gui.dart
///   flutter run -d linux bin/word_bank_gui.dart

void main() {
  // Initialize SQLite FFI for desktop
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  runApp(const WordBankManagerApp());
}

class WordBankManagerApp extends StatelessWidget {
  const WordBankManagerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Word Bank Manager',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const WordBankManagerPage(),
    );
  }
}

class WordBankManagerPage extends StatefulWidget {
  const WordBankManagerPage({Key? key}) : super(key: key);

  @override
  State<WordBankManagerPage> createState() => _WordBankManagerPageState();
}

class _WordBankManagerPageState extends State<WordBankManagerPage> {
  Database? _database;
  List<Map<String, dynamic>> _words = [];
  bool _isLoading = true;
  String? _error;

  // Stats
  int _totalWords = 0;
  double _avgFrequency = 0.0;
  int _minFrequency = 0;
  int _maxFrequency = 0;

  // Filters
  final _searchController = TextEditingController();
  int _minFreqFilter = 0;
  int _maxFreqFilter = 10000;
  String _sortBy = 'frequency'; // 'frequency', 'length', 'id'
  bool _sortDescending = true;

  @override
  void initState() {
    super.initState();
    _initDatabase();
  }

  @override
  void dispose() {
    _database?.close();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initDatabase() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final dbPath = await _findDatabase();
      if (dbPath == null) {
        setState(() {
          _error = 'Database not found!\n\nExpected locations:\n- assets/db/words.db\n- example/assets/db/words.db';
          _isLoading = false;
        });
        return;
      }

      final db = await openDatabase(
        dbPath,
        version: 1,
        readOnly: false,
      );

      setState(() {
        _database = db;
      });

      await _loadStats();
      await _loadWords();
    } catch (e) {
      setState(() {
        _error = 'Error opening database: $e';
        _isLoading = false;
      });
    }
  }

  Future<String?> _findDatabase() async {
    final possiblePaths = [
      'lib/assets/mongol_words.db',
      '../lib/assets/mongol_words.db',
      'assets/db/words.db',
      'example/assets/db/words.db',
      'example/build/flutter_assets/packages/ime_mongol_package/lib/assets/mongol_words.db',
    ];

    for (final dbPath in possiblePaths) {
      if (await File(dbPath).exists()) {
        return dbPath;
      }
    }

    return null;
  }

  Future<void> _loadStats() async {
    if (_database == null) return;

    final totalCount = Sqflite.firstIntValue(
      await _database!.rawQuery('SELECT COUNT(*) FROM word'),
    ) ?? 0;

    final avgFrequency = await _database!.rawQuery(
      'SELECT AVG(frequency) as avg FROM word',
    );
    final avg = avgFrequency.first['avg'] as double? ?? 0.0;

    final maxFreq = await _database!.rawQuery(
      'SELECT MAX(frequency) as max FROM word',
    );
    final max = maxFreq.first['max'] as int? ?? 0;

    final minFreq = await _database!.rawQuery(
      'SELECT MIN(frequency) as min FROM word',
    );
    final min = minFreq.first['min'] as int? ?? 0;

    setState(() {
      _totalWords = totalCount;
      _avgFrequency = avg;
      _minFrequency = min;
      _maxFrequency = max;
    });
  }

  Future<void> _loadWords() async {
    if (_database == null) return;

    setState(() => _isLoading = true);

    try {
      String query = 'SELECT * FROM word WHERE 1=1';
      List<dynamic> args = [];

      // Search filter
      if (_searchController.text.isNotEmpty) {
        query += ' AND str LIKE ?';
        args.add('%${_searchController.text}%');
      }

      // Frequency filter
      query += ' AND frequency >= ? AND frequency <= ?';
      args.add(_minFreqFilter);
      args.add(_maxFreqFilter);

      // Sorting
      query += ' ORDER BY $_sortBy ${_sortDescending ? 'DESC' : 'ASC'}';

      // Limit
      query += ' LIMIT 1000';

      final results = await _database!.rawQuery(query, args);

      setState(() {
        _words = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading words: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteWord(int id, String text) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Delete word "$text" (ID: $id)?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _database!.rawDelete('DELETE FROM word WHERE id = ?', [id]);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deleted word "$text"'),
            backgroundColor: Colors.green,
          ),
        );
      }

      await _loadStats();
      await _loadWords();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting word: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mongolian Word Bank Manager'),
        elevation: 2,
      ),
      body: _error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _initDatabase,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                _buildStatsPanel(),
                _buildFiltersPanel(),
                Expanded(child: _buildWordsList()),
              ],
            ),
    );
  }

  Widget _buildStatsPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.blue.shade50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatCard('Total Words', _totalWords.toString(), Icons.book),
          _buildStatCard('Avg Frequency', _avgFrequency.toStringAsFixed(1), Icons.trending_up),
          _buildStatCard('Frequency Range', '$_minFrequency - $_maxFrequency', Icons.analytics),
          _buildStatCard('Showing', '${_words.length} words', Icons.visibility),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Colors.blue.shade700),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildFiltersPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search Mongolian text',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => _loadWords(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _sortBy,
                  decoration: const InputDecoration(
                    labelText: 'Sort by',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'frequency', child: Text('Frequency')),
                    DropdownMenuItem(value: 'length', child: Text('Length')),
                    DropdownMenuItem(value: 'id', child: Text('ID')),
                  ],
                  onChanged: (value) {
                    setState(() => _sortBy = value!);
                    _loadWords();
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(_sortDescending ? Icons.arrow_downward : Icons.arrow_upward),
                onPressed: () {
                  setState(() => _sortDescending = !_sortDescending);
                  _loadWords();
                },
                tooltip: _sortDescending ? 'Descending' : 'Ascending',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Frequency: '),
              Expanded(
                child: RangeSlider(
                  values: RangeValues(_minFreqFilter.toDouble(), _maxFreqFilter.toDouble()),
                  min: 0,
                  max: _maxFrequency.toDouble(),
                  divisions: 100,
                  labels: RangeLabels(
                    _minFreqFilter.toString(),
                    _maxFreqFilter.toString(),
                  ),
                  onChanged: (values) {
                    setState(() {
                      _minFreqFilter = values.start.toInt();
                      _maxFreqFilter = values.end.toInt();
                    });
                  },
                  onChangeEnd: (_) => _loadWords(),
                ),
              ),
              Text('$_minFreqFilter - $_maxFreqFilter'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWordsList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_words.isEmpty) {
      return const Center(
        child: Text(
          'No words found\nTry adjusting the filters',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return ListView.separated(
      itemCount: _words.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final word = _words[index];
        final id = word['id'] as int;
        final str = word['str'] as String;
        final length = word['length'] as int;
        final frequency = word['frequency'] as int;

        return ListTile(
          leading: CircleAvatar(
            child: Text(id.toString()),
          ),
          title: Text(
            str,
            style: const TextStyle(
              fontSize: 20,
              fontFamily: 'Mongol',
            ),
          ),
          subtitle: Text('Length: $length  •  Frequency: $frequency'),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _deleteWord(id, str),
            tooltip: 'Delete',
          ),
        );
      },
    );
  }
}
