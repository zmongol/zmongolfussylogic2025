#!/usr/bin/env python3
"""
Word Bank Manager - Python Version
View and delete words from the Mongolian word bank database

Usage:
    python3 bin/word_manager.py
"""

import sqlite3
import os
import sys

def find_database():
    """Find the database file"""
    possible_paths = [
        'lib/assets/mongol_words.db',
        '../lib/assets/mongol_words.db',
        'example/assets/db/words.db',
        'assets/db/words.db',
    ]

    for path in possible_paths:
        if os.path.exists(path):
            return path

    return None

def show_stats(conn):
    """Show database statistics"""
    cursor = conn.cursor()

    # Total words
    cursor.execute('SELECT COUNT(*) FROM word')
    total = cursor.fetchone()[0]

    # Average frequency
    cursor.execute('SELECT AVG(frequency) FROM word')
    avg_freq = cursor.fetchone()[0]

    # Min/Max frequency
    cursor.execute('SELECT MIN(frequency), MAX(frequency) FROM word')
    min_freq, max_freq = cursor.fetchone()

    print('\n📊 Database Statistics:')
    print(f'   Total words: {total}')
    print(f'   Avg frequency: {avg_freq:.2f}')
    print(f'   Frequency range: {min_freq} - {max_freq}')

def list_words(conn, limit=50):
    """List words sorted by frequency"""
    cursor = conn.cursor()
    cursor.execute('''
        SELECT id, str, length, frequency
        FROM word
        ORDER BY frequency DESC
        LIMIT ?
    ''', (limit,))

    results = cursor.fetchall()

    if not results:
        print('No words found')
        return

    print(f'\n📝 Top {limit} words (by frequency):\n')
    print(f'{"ID":<10} {"Mongolian":<25} {"Length":<10} {"Frequency":<10}')
    print('─' * 70)

    for row in results:
        id_val, text, length, frequency = row
        print(f'{id_val:<10} {text:<25} {length:<10} {frequency:<10}')

    print(f'\nShowing {len(results)} words')

def search_words(conn, search_text):
    """Search for words containing text"""
    cursor = conn.cursor()
    cursor.execute('''
        SELECT id, str, length, frequency
        FROM word
        WHERE str LIKE ?
        ORDER BY frequency DESC
        LIMIT 100
    ''', (f'%{search_text}%',))

    results = cursor.fetchall()

    if not results:
        print(f'No words found containing: {search_text}')
        return

    print(f'\n🔍 Found {len(results)} words containing "{search_text}":\n')
    print(f'{"ID":<10} {"Mongolian":<25} {"Length":<10} {"Frequency":<10}')
    print('─' * 70)

    for row in results:
        id_val, text, length, frequency = row
        print(f'{id_val:<10} {text:<25} {length:<10} {frequency:<10}')

def show_by_frequency(conn, min_freq, max_freq):
    """Show words in frequency range"""
    cursor = conn.cursor()
    cursor.execute('''
        SELECT id, str, length, frequency
        FROM word
        WHERE frequency >= ? AND frequency <= ?
        ORDER BY frequency DESC
    ''', (min_freq, max_freq))

    results = cursor.fetchall()

    if not results:
        print(f'No words found with frequency {min_freq}-{max_freq}')
        return

    print(f'\n📊 Words with frequency {min_freq}-{max_freq}:\n')
    print(f'{"ID":<10} {"Mongolian":<25} {"Length":<10} {"Frequency":<10}')
    print('─' * 70)

    for row in results[:100]:  # Show first 100
        id_val, text, length, frequency = row
        print(f'{id_val:<10} {text:<25} {length:<10} {frequency:<10}')

    print(f'\nShowing {min(len(results), 100)} of {len(results)} words')

def delete_by_id(conn, word_id):
    """Delete word by ID"""
    cursor = conn.cursor()

    # First get the word to confirm
    cursor.execute('SELECT id, str, frequency FROM word WHERE id = ?', (word_id,))
    result = cursor.fetchone()

    if not result:
        print(f'❌ Word with ID {word_id} not found')
        return

    id_val, text, frequency = result

    # Confirm deletion
    confirm = input(f'⚠️  Delete word #{id_val} "{text}" (freq: {frequency})? (yes/no): ')

    if confirm.lower() not in ('yes', 'y'):
        print('Deletion cancelled')
        return

    # Delete
    cursor.execute('DELETE FROM word WHERE id = ?', (word_id,))
    conn.commit()
    print(f'✅ Deleted word #{id_val} "{text}"')

def delete_by_text(conn, text):
    """Delete word by exact text"""
    cursor = conn.cursor()

    # First find matching words
    cursor.execute('SELECT id, str, length, frequency FROM word WHERE str = ?', (text,))
    results = cursor.fetchall()

    if not results:
        print(f'❌ No exact match found for: {text}')
        return

    print(f'Found {len(results)} matching word(s):\n')
    for row in results:
        id_val, text_val, length, frequency = row
        print(f'  ID: {id_val}, Text: {text_val}, Length: {length}, Frequency: {frequency}')

    # Confirm deletion
    confirm = input(f'\n⚠️  Delete {len(results)} word(s)? (yes/no): ')

    if confirm.lower() not in ('yes', 'y'):
        print('Deletion cancelled')
        return

    # Delete
    cursor.execute('DELETE FROM word WHERE str = ?', (text,))
    conn.commit()
    print(f'✅ Deleted {len(results)} word(s) matching "{text}"')

def show_help():
    """Show help message"""
    print('''
📖 Available Commands:

  list [limit]           List words (default: 50, sorted by frequency)
                         Example: list 100

  search <text>          Search words containing Mongolian text
                         Example: search ᠮᠣᠩᠭᠣᠯ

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
  - Low frequency (1-10) = likely wrong words
  - All deletions require confirmation
  - Database changes are immediate (backup first!)
''')

def main():
    print('=== Mongolian Word Bank Manager ===\n')

    # Find database
    db_path = find_database()
    if not db_path:
        print('❌ Could not find database!')
        print('Expected locations:')
        print('  - lib/assets/mongol_words.db')
        print('  - example/assets/db/words.db')
        return

    print(f'📁 Database: {db_path}\n')

    # Open database
    conn = sqlite3.connect(db_path)

    # Show initial stats
    show_stats(conn)
    print()

    # Interactive command loop
    while True:
        try:
            user_input = input('> ').strip()

            if not user_input:
                continue

            parts = user_input.split(maxsplit=1)
            command = parts[0].lower()
            args = parts[1] if len(parts) > 1 else ''

            if command == 'list':
                limit = int(args) if args else 50
                list_words(conn, limit)

            elif command == 'search':
                if not args:
                    print('Usage: search <text>')
                else:
                    search_words(conn, args)

            elif command == 'freq':
                arg_parts = args.split()
                if len(arg_parts) < 2:
                    print('Usage: freq <min> <max>')
                else:
                    min_freq = int(arg_parts[0])
                    max_freq = int(arg_parts[1])
                    show_by_frequency(conn, min_freq, max_freq)

            elif command == 'delete':
                if not args:
                    print('Usage: delete <id>')
                else:
                    word_id = int(args)
                    delete_by_id(conn, word_id)

            elif command == 'delete-text':
                if not args:
                    print('Usage: delete-text <text>')
                else:
                    delete_by_text(conn, args)

            elif command == 'stats':
                show_stats(conn)

            elif command == 'help':
                show_help()

            elif command in ('exit', 'quit'):
                print('Goodbye!')
                break

            else:
                print(f'Unknown command: {command}')
                print('Type "help" for available commands')

            print()

        except KeyboardInterrupt:
            print('\n\nGoodbye!')
            break
        except Exception as e:
            print(f'❌ Error: {e}')
            print()

    conn.close()

if __name__ == '__main__':
    main()
