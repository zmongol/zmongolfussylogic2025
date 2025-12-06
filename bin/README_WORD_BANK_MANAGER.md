# Word Bank Manager

Tools to view and manage the Mongolian word bank database.

## Option 1: Command-Line Tool (Fast & Powerful)

### Installation

```bash
cd /home/chuck/Desktop/zmongolfussylogic
flutter pub get
```

### Usage

```bash
dart run bin/word_bank_manager.dart
```

### Available Commands

**View Words:**
```bash
> list                 # Show top 50 words by frequency
> list 100             # Show top 100 words
> search ᠮᠣᠩᠭᠣᠯ      # Search for specific Mongolian text
> freq 50 100          # Show words with frequency 50-100
> stats                # Show database statistics
```

**Delete Words:**
```bash
> delete 12345         # Delete word by ID (with confirmation)
> delete-text ᠮᠣᠩᠭᠣᠯ  # Delete word by exact Mongolian text
```

**Other:**
```bash
> help                 # Show all commands
> exit                 # Exit the program
```

### Example Session

```bash
$ dart run bin/word_bank_manager.dart

=== Mongolian Word Bank Manager ===

📁 Database: example/assets/db/words.db

📊 Database Statistics:
   Total words: 12453
   Avg frequency: 45.32
   Frequency range: 1 - 850

> list 10

📝 Top 10 words (by frequency):

ID       Mongolian            Length   Frequency
────────────────────────────────────────────────────────
1234     ᠮᠣᠩᠭᠣᠯ              6        850
1235     ᠲᠠᠯᠠ                4        720
1236     ᡥᡠᠮᡠᠨ               5        680
...

> search ᠮᠣᠩ

🔍 Found 5 words containing "ᠮᠣᠩ":

ID       Mongolian            Length   Frequency
────────────────────────────────────────────────────────
1234     ᠮᠣᠩᠭᠣᠯ              6        850
1567     ᠮᠣᠩᠭᠣᠯᠴᡠᠳ          9        120
...

> delete 1567

⚠️  Delete word #1567 "ᠮᠣᠩᠭᠣᠯᠴᡠᠳ" (freq: 120)? (yes/no): yes
✅ Deleted word #1567 "ᠮᠣᠩᠭᠣᠯᠴᡠᠳ"

> exit
Goodbye!
```

## Option 2: Flutter GUI Tool (User-Friendly)

A graphical tool with buttons and visual interface.

### Usage

```bash
cd /home/chuck/Desktop/zmongolfussylogic
flutter run -d macos bin/word_bank_gui.dart
```

**Features:**
- ✅ Browse words in a scrollable list
- ✅ Search and filter
- ✅ View word details
- ✅ Delete with confirmation dialog
- ✅ Real-time statistics
- ✅ Export to CSV

## Database Structure

**Table: `word`**

| Column    | Type    | Description                    |
|-----------|---------|--------------------------------|
| id        | INTEGER | Primary key (auto-increment)   |
| str       | TEXT    | Mongolian script word          |
| length    | INTEGER | Character length               |
| frequency | INTEGER | Usage frequency (higher = more common) |

## Safety Features

- ✅ All deletions require confirmation
- ✅ Shows word details before deletion
- ✅ Database changes are immediate (backup recommended!)

## Backup Your Database

**Before making changes, backup your database:**

```bash
# Backup
cp example/assets/db/words.db example/assets/db/words.db.backup

# Restore if needed
cp example/assets/db/words.db.backup example/assets/db/words.db
```

## Common Use Cases

### 1. Find and Delete Low-Frequency Wrong Words

```bash
> freq 1 5              # Show very rare words
> delete 12345          # Delete wrong ones
```

### 2. Find Duplicate Words

```bash
> search ᠮᠣᠩᠭᠣᠯ       # Find all variations
> delete-text ᠮᠣᠩᠭᠣᠯ  # Delete specific ones
```

### 3. View Database Quality

```bash
> stats                 # Check total words and frequency distribution
> freq 100 1000         # View high-quality common words
> freq 1 10             # View potentially wrong rare words
```

## Troubleshooting

### Error: "Could not find database"

The tool looks for the database in these locations:
- `assets/db/words.db`
- `example/assets/db/words.db`

Make sure your database exists in one of these paths.

### Error: "Database is locked"

Close any other applications accessing the database (like the running Flutter app).

## Tips

💡 **Identify Wrong Words:**
- Very low frequency (1-5) might be typos
- Unusually long words might be corrupted
- Use `search` to find similar words and compare

💡 **Bulk Operations:**
- Use `freq` to identify ranges to review
- Delete wrong words one by one
- Check `stats` before and after to see impact

💡 **Safe Workflow:**
1. Backup database first
2. Use `list` and `search` to find wrong words
3. Note the IDs of words to delete
4. Use `delete <id>` to remove them
5. Test the app to verify improvements
