# Word Bank Manager - Quick Start Guide

I've created two tools to help you view and delete words from the word bank database:

1. **Command-Line Tool** (Fast, powerful)
2. **GUI Tool** (User-friendly, visual)

## Setup (One-Time)

```bash
cd /home/chuck/Desktop/zmongolfussylogic
flutter pub get
```

## ⚠️ IMPORTANT: Backup First!

Before making any changes, backup your database:

```bash
cp lib/assets/mongol_words.db lib/assets/mongol_words.db.backup
```

If something goes wrong, restore it:

```bash
cp lib/assets/mongol_words.db.backup lib/assets/mongol_words.db
```

---

## Option 1: Command-Line Tool 💻

**Best for:** Quick searches, bulk operations, power users

### Start the Tool

```bash
cd /home/chuck/Desktop/zmongolfussylogic
dart run bin/word_bank_manager.dart
```

### Quick Commands

```bash
# View words
> list                    # Show top 50 words by frequency
> list 100                # Show top 100 words
> stats                   # Show database statistics

# Search
> search ᠮᠣᠩᠭᠣᠯ           # Find words containing this text
> freq 1 10               # Show low-frequency words (likely wrong)
> freq 100 1000           # Show high-frequency words (likely correct)

# Delete
> delete 12345            # Delete by ID
> delete-text ᠮᠣᠩᠭᠣᠯ      # Delete by exact text

# Help
> help                    # Show all commands
> exit                    # Quit
```

### Example Workflow

```bash
$ dart run bin/word_bank_manager.dart

> stats
📊 Database Statistics:
   Total words: 12453
   Avg frequency: 45.32
   Frequency range: 1 - 850

# Find potentially wrong words (very low frequency)
> freq 1 5

📊 Words with frequency 1-5:
ID       Mongolian            Length   Frequency
────────────────────────────────────────────────────────
9876     ᠮᠣᠩᠭᠣᠯxxxxx        11       2        ← Looks wrong!
9877     ᠲᠠᠯᠠyyyyy          9        1        ← Looks wrong!
...

# Delete the wrong ones
> delete 9876
⚠️  Delete word #9876 "ᠮᠣᠩᠭᠣᠯxxxxx" (freq: 2)? (yes/no): yes
✅ Deleted word #9876 "ᠮᠣᠩᠭᠣᠯxxxxx"

> delete 9877
⚠️  Delete word #9877 "ᠲᠠᠯᠠyyyyy" (freq: 1)? (yes/no): yes
✅ Deleted word #9877 "ᠲᠠᠯᠠyyyyy"

# Check stats again
> stats
📊 Database Statistics:
   Total words: 12451      ← 2 words removed!
   Avg frequency: 45.45
   Frequency range: 1 - 850

> exit
```

---

## Option 2: GUI Tool 🖥️

**Best for:** Visual browsing, easy point-and-click, beginners

### Start the Tool

```bash
cd /home/chuck/Desktop/zmongolfussylogic
flutter run -d macos bin/word_bank_gui.dart
```

(Use `-d windows` or `-d linux` depending on your system)

### Features

- ✅ **Browse all words** in a scrollable list
- ✅ **Search** for specific Mongolian text
- ✅ **Filter by frequency** using a slider
- ✅ **Sort** by frequency, length, or ID
- ✅ **Delete** with confirmation dialog
- ✅ **Real-time statistics** at the top
- ✅ **Visual interface** - no typing commands

### How to Use

1. **View Statistics** - See total words, average frequency, and range at the top
2. **Search** - Type Mongolian text in the search box to filter
3. **Filter by Frequency** - Use the slider to show only words in a specific frequency range
   - Low frequency (1-10) = Potentially wrong words
   - High frequency (100+) = Common, likely correct words
4. **Sort** - Choose to sort by Frequency, Length, or ID
5. **Delete** - Click the red trash icon next to any word
   - A confirmation dialog will appear
   - Click "Delete" to confirm

---

## Tips for Finding Wrong Words

### 1. Check Low-Frequency Words

Wrong words usually have very low frequency (1-10):

**Command-Line:**
```bash
> freq 1 10
```

**GUI:**
- Drag the frequency slider to show only 1-10

### 2. Look for Unusual Length

Most Mongolian words are 3-10 characters. Very long words might be corrupted:

**Command-Line:**
```bash
> list 100
# Look at the Length column
```

**GUI:**
- Sort by "Length"
- Scroll to the bottom to see longest words

### 3. Search for Patterns

If you know certain characters shouldn't appear together:

**Command-Line:**
```bash
> search xyz
```

**GUI:**
- Type "xyz" in the search box

### 4. Compare Similar Words

Sometimes there are multiple spellings of the same word:

**Command-Line:**
```bash
> search ᠮᠣᠩ
# Shows all words containing ᠮᠣᠩ
# Delete duplicates or wrong variations
```

**GUI:**
- Search for the word root
- Compare the results
- Delete wrong variations

---

## Common Tasks

### Task 1: Delete All Words with Frequency < 5

**Command-Line:**
```bash
> freq 1 5
# Review the list
> delete 1234
> delete 1235
# ... etc
```

**GUI:**
1. Set frequency slider to 1-5
2. Review each word
3. Click delete icon for wrong words

### Task 2: Find and Remove Corrupted Long Words

**Command-Line:**
```bash
> list 1000
# Look for unusually long words in Length column
> delete <id>
```

**GUI:**
1. Sort by "Length" (descending)
2. Scroll through longest words
3. Delete corrupted ones

### Task 3: Clean Up Duplicates

**Command-Line:**
```bash
> search ᠮᠣᠩᠭᠣᠯ
# Find all variations
# Keep the one with highest frequency
# Delete others
```

**GUI:**
1. Search for the word
2. Compare frequencies
3. Keep highest, delete others

---

## Safety Tips

1. ✅ **Always backup first!**
   ```bash
   cp example/assets/db/words.db example/assets/db/words.db.backup
   ```

2. ✅ **Start with low-frequency words** (less impact if you delete something useful)

3. ✅ **Delete one at a time** (easier to undo if needed)

4. ✅ **Test the app after deletions** to make sure autocomplete still works well

5. ✅ **Keep track of what you delete** (write down IDs or text in case you need to add them back)

---

## Troubleshooting

### "Could not find database"

Make sure the database exists:
```bash
ls -la lib/assets/mongol_words.db
```

If it doesn't exist, the database might be in a different location. Check with:
```bash
find . -name "*.db" -type f
```

### "Database is locked"

Close the main Flutter app before using the manager tools.

### Deleted wrong word - how to restore?

```bash
# Restore from backup
cp lib/assets/mongol_words.db.backup lib/assets/mongol_words.db
```

---

## Need More Help?

- Read the full documentation: `bin/README_WORD_BANK_MANAGER.md`
- Command-line tool: Type `help` in the tool
- GUI tool: Hover over buttons for tooltips

---

## Summary

**Quick Start:**
1. Backup: `cp lib/assets/mongol_words.db lib/assets/mongol_words.db.backup`
2. Run tool: `dart run bin/word_bank_manager.dart` OR `flutter run -d linux bin/word_bank_gui.dart`
3. Find wrong words: Low frequency (1-10) or unusual length
4. Delete: Use `delete <id>` command or click trash icon
5. Test: Run your app and verify autocomplete works

**Happy cleaning!** 🧹✨
