#!/usr/bin/env dart

import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as path;

/// Word Bank Manager - View and delete words from the database
///
/// Usage:
///   dart run bin/word_bank_manager.dart
///
/// Commands:
///   list [limit]           - List words (default: 50)
///   search <text>          - Search words containing text
///   search-latin <latin>   - Search by Latin text
///   freq <min> <max>       - Show words by frequency range
///   delete <id>            - Delete word by ID
///   delete-text <text>     - Delete word by exact Mongolian text
///   stats                  - Show database statistics
///   help                   - Show this help
///   exit                   - Exit the program

void main() async {
  // Initialize SQLite FFI for desktop
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  print('=== Mongolian Word Bank Manager ===\n');

  // Find database path
  final dbPath = await _findDatabase();
  if (dbPath == null) {
    print('❌ Could not find database!');
    print('Expected locations:');
    print('  - assets/db/words.db');
    print('  - example/assets/db/words.db');
    return;
  }

  print('📁 Database: $dbPath\n');

  // Open database
  final db = await openDatabase(
    dbPath,
    version: 1,
    readOnly: false,
  );

  // Show initial stats
  await _showStats(db);
  print('');

  // Interactive command loop
  while (true) {
    stdout.write('> ');
    final input = stdin.readLineSync()?.trim() ?? '';

    if (input.isEmpty) continue;

    final parts = input.split(' ');
    final command = parts[0].toLowerCase();
    final args = parts.sublist(1);

    try {
      switch (command) {
        case 'list':
          final limit = args.isNotEmpty ? int.tryParse(args[0]) ?? 50 : 50;
          await _listWords(db, limit);
          break;

        case 'search':
          if (args.isEmpty) {
            print('Usage: search <text>');
            break;
          }
          await _searchWords(db, args.join(' '));
          break;

        case 'search-latin':
          if (args.isEmpty) {
            print('Usage: search-latin <latin>');
            break;
          }
          await _searchByLatin(db, args.join(' '));
          break;

        case 'freq':
          if (args.length < 2) {
            print('Usage: freq <min> <max>');
            break;
          }
          final min = int.tryParse(args[0]) ?? 0;
          final max = int.tryParse(args[1]) ?? 1000;
          await _showByFrequency(db, min, max);
          break;

        case 'delete':
          if (args.isEmpty) {
            print('Usage: delete <id>');
            break;
          }
          final id = int.tryParse(args[0]);
          if (id == null) {
            print('Invalid ID: ${args[0]}');
            break;
          }
          await _deleteById(db, id);
          break;

        case 'delete-text':
          if (args.isEmpty) {
            print('Usage: delete-text <text>');
            break;
          }
          await _deleteByText(db, args.join(' '));
          break;

        case 'stats':
          await _showStats(db);
          break;

        case 'help':
          _showHelp();
          break;

        case 'exit':
        case 'quit':
          print('Goodbye!');
          await db.close();
          return;

        default:
          print('Unknown command: $command');
          print('Type "help" for available commands');
      }
    } catch (e) {
      print('❌ Error: $e');
    }

    print('');
  }
}

Future<String?> _findDatabase() async {
  final possiblePaths = [
    'lib/assets/mongol_words.db',
    'assets/db/words.db',
    'example/assets/db/words.db',
    '../lib/assets/mongol_words.db',
    'example/build/flutter_assets/packages/ime_mongol_package/lib/assets/mongol_words.db',
  ];

  for (final dbPath in possiblePaths) {
    if (await File(dbPath).exists()) {
      return dbPath;
    }
  }

  return null;
}

Future<void> _showStats(Database db) async {
  final totalCount = Sqflite.firstIntValue(
    await db.rawQuery('SELECT COUNT(*) FROM word'),
  ) ?? 0;

  final avgFrequency = await db.rawQuery(
    'SELECT AVG(frequency) as avg FROM word',
  );
  final avg = avgFrequency.first['avg'] as double? ?? 0.0;

  final maxFreq = await db.rawQuery(
    'SELECT MAX(frequency) as max FROM word',
  );
  final max = maxFreq.first['max'] as int? ?? 0;

  final minFreq = await db.rawQuery(
    'SELECT MIN(frequency) as min FROM word',
  );
  final min = minFreq.first['min'] as int? ?? 0;

  print('📊 Database Statistics:');
  print('   Total words: $totalCount');
  print('   Avg frequency: ${avg.toStringAsFixed(2)}');
  print('   Frequency range: $min - $max');
}

Future<void> _listWords(Database db, int limit) async {
  final results = await db.rawQuery(
    'SELECT * FROM word ORDER BY frequency DESC LIMIT ?',
    [limit],
  );

  if (results.isEmpty) {
    print('No words found');
    return;
  }

  print('📝 Top $limit words (by frequency):\n');
  print('${'ID'.padRight(8)} ${'Mongolian'.padRight(20)} ${'Length'.padRight(8)} ${'Frequency'.padRight(10)}');
  print('─' * 60);

  for (final row in results) {
    final id = row['id'] as int;
    final str = row['str'] as String;
    final length = row['length'] as int;
    final frequency = row['frequency'] as int;

    print('${id.toString().padRight(8)} ${str.padRight(20)} ${length.toString().padRight(8)} ${frequency.toString().padRight(10)}');
  }

  print('\nShowing ${results.length} words');
}

Future<void> _searchWords(Database db, String searchText) async {
  final results = await db.rawQuery(
    'SELECT * FROM word WHERE str LIKE ? ORDER BY frequency DESC LIMIT 100',
    ['%$searchText%'],
  );

  if (results.isEmpty) {
    print('No words found containing: $searchText');
    return;
  }

  print('🔍 Found ${results.length} words containing "$searchText":\n');
  print('${'ID'.padRight(8)} ${'Mongolian'.padRight(20)} ${'Length'.padRight(8)} ${'Frequency'.padRight(10)}');
  print('─' * 60);

  for (final row in results) {
    final id = row['id'] as int;
    final str = row['str'] as String;
    final length = row['length'] as int;
    final frequency = row['frequency'] as int;

    print('${id.toString().padRight(8)} ${str.padRight(20)} ${length.toString().padRight(8)} ${frequency.toString().padRight(10)}');
  }
}

Future<void> _searchByLatin(Database db, String latinText) async {
  // This is a simple approach - in reality you'd need to convert Latin to Mongolian
  print('Note: This searches for Latin characters in the database');
  print('      For proper Latin search, the word needs Latin mapping\n');

  final results = await db.rawQuery(
    'SELECT * FROM word ORDER BY frequency DESC LIMIT 100',
  );

  // Filter by checking if conversion might match (basic heuristic)
  final filtered = results.where((row) {
    final str = row['str'] as String;
    // Basic length matching
    return str.length >= latinText.length - 2 && str.length <= latinText.length + 2;
  }).toList();

  if (filtered.isEmpty) {
    print('No potential matches found for: $latinText');
    return;
  }

  print('🔍 Potential matches for "$latinText":\n');
  print('${'ID'.padRight(8)} ${'Mongolian'.padRight(20)} ${'Length'.padRight(8)} ${'Frequency'.padRight(10)}');
  print('─' * 60);

  for (final row in filtered.take(50)) {
    final id = row['id'] as int;
    final str = row['str'] as String;
    final length = row['length'] as int;
    final frequency = row['frequency'] as int;

    print('${id.toString().padRight(8)} ${str.padRight(20)} ${length.toString().padRight(8)} ${frequency.toString().padRight(10)}');
  }

  print('\nShowing ${filtered.take(50).length} words');
}

Future<void> _showByFrequency(Database db, int minFreq, int maxFreq) async {
  final results = await db.rawQuery(
    'SELECT * FROM word WHERE frequency >= ? AND frequency <= ? ORDER BY frequency DESC',
    [minFreq, maxFreq],
  );

  if (results.isEmpty) {
    print('No words found with frequency $minFreq-$maxFreq');
    return;
  }

  print('📊 Words with frequency $minFreq-$maxFreq:\n');
  print('${'ID'.padRight(8)} ${'Mongolian'.padRight(20)} ${'Length'.padRight(8)} ${'Frequency'.padRight(10)}');
  print('─' * 60);

  for (final row in results.take(100)) {
    final id = row['id'] as int;
    final str = row['str'] as String;
    final length = row['length'] as int;
    final frequency = row['frequency'] as int;

    print('${id.toString().padRight(8)} ${str.padRight(20)} ${length.toString().padRight(8)} ${frequency.toString().padRight(10)}');
  }

  print('\nShowing ${results.take(100).length} of ${results.length} words');
}

Future<void> _deleteById(Database db, int id) async {
  // First, get the word to confirm
  final results = await db.rawQuery(
    'SELECT * FROM word WHERE id = ?',
    [id],
  );

  if (results.isEmpty) {
    print('❌ Word with ID $id not found');
    return;
  }

  final word = results.first;
  final str = word['str'] as String;
  final frequency = word['frequency'] as int;

  // Confirm deletion
  stdout.write('⚠️  Delete word #$id "$str" (freq: $frequency)? (yes/no): ');
  final confirm = stdin.readLineSync()?.trim().toLowerCase() ?? '';

  if (confirm != 'yes' && confirm != 'y') {
    print('Deletion cancelled');
    return;
  }

  // Delete
  await db.rawDelete('DELETE FROM word WHERE id = ?', [id]);
  print('✅ Deleted word #$id "$str"');
}

Future<void> _deleteByText(Database db, String text) async {
  // First, find matching words
  final results = await db.rawQuery(
    'SELECT * FROM word WHERE str = ?',
    [text],
  );

  if (results.isEmpty) {
    print('❌ No exact match found for: $text');
    return;
  }

  print('Found ${results.length} matching word(s):\n');
  for (final row in results) {
    final id = row['id'] as int;
    final str = row['str'] as String;
    final length = row['length'] as int;
    final frequency = row['frequency'] as int;

    print('  ID: $id, Text: $str, Length: $length, Frequency: $frequency');
  }

  // Confirm deletion
  stdout.write('\n⚠️  Delete ${results.length} word(s)? (yes/no): ');
  final confirm = stdin.readLineSync()?.trim().toLowerCase() ?? '';

  if (confirm != 'yes' && confirm != 'y') {
    print('Deletion cancelled');
    return;
  }

  // Delete
  await db.rawDelete('DELETE FROM word WHERE str = ?', [text]);
  print('✅ Deleted ${results.length} word(s) matching "$text"');
}

void _showHelp() {
  print('''
📖 Available Commands:

  list [limit]           List words (default: 50, sorted by frequency)
                         Example: list 100

  search <text>          Search words containing Mongolian text
                         Example: search ᠮᠣᠩᠭᠣᠯ

  search-latin <latin>   Search by approximate Latin match
                         Example: search-latin mongol

  freq <min> <max>       Show words in frequency range
                         Example: freq 50 100

  delete <id>            Delete word by ID (with confirmation)
                         Example: delete 12345

  delete-text <text>     Delete word by exact Mongolian text
                         Example: delete-text ᠮᠣᠩᠭᠣᠯ

  stats                  Show database statistics

  help                   Show this help message

  exit                   Exit the program

💡 Tips:
  - Use "list" to see IDs of words
  - Use "search" to find words to delete
  - All deletions require confirmation
  - Database changes are immediate (no undo!)
''');
}
