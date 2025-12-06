# Word Bank Manager - Simple Instructions

## Easy Python Version (No Flutter/Dart Needed!)

I've created a simple Python script that works without needing Flutter or Dart.

### Step 1: Backup Your Database

```bash
cd /home/chuck/Desktop/zmongolfussylogic
cp lib/assets/mongol_words.db lib/assets/mongol_words.db.backup
```

### Step 2: Run the Tool

```bash
python3 bin/word_manager.py
```

That's it! The tool will start and show you the database statistics.

### Step 3: Use Commands

```bash
> stats                  # Show database statistics
> list                   # List top 50 words by frequency
> list 100              # List top 100 words
> freq 1 10             # Show words with frequency 1-10 (likely wrong)
> search ᠮᠣᠩᠭᠣᠯ         # Search for specific text
> delete 12345          # Delete word by ID
> help                  # Show all commands
> exit                  # Quit
```

## Example Session

```bash
$ cd /home/chuck/Desktop/zmongolfussylogic
$ cp lib/assets/mongol_words.db lib/assets/mongol_words.db.backup
$ python3 bin/word_manager.py

=== Mongolian Word Bank Manager ===

📁 Database: lib/assets/mongol_words.db

📊 Database Statistics:
   Total words: 12453
   Avg frequency: 45.32
   Frequency range: 1 - 850

> list 10

📝 Top 10 words (by frequency):

ID         Mongolian                 Length     Frequency
──────────────────────────────────────────────────────────────────────
1234       ᠮᠣᠩᠭᠣᠯ                   6          850
1235       ᠲᠠᠯᠠ                     4          720
...

> freq 1 5

📊 Words with frequency 1-5:

ID         Mongolian                 Length     Frequency
──────────────────────────────────────────────────────────────────────
9876       ᠮᠣᠩᠭᠣᠯxxxxx             11         2          ← Wrong!
9877       ᠲᠠᠯᠠyyyyy               9          1          ← Wrong!
...

> delete 9876

⚠️  Delete word #9876 "ᠮᠣᠩᠭᠣᠯxxxxx" (freq: 2)? (yes/no): yes
✅ Deleted word #9876 "ᠮᠣᠩᠭᠣᠯxxxxx"

> stats

📊 Database Statistics:
   Total words: 12452       ← One word deleted!
   Avg frequency: 45.45
   Frequency range: 1 - 850

> exit
Goodbye!
```

## Quick Commands Reference

| Command | Description | Example |
|---------|-------------|---------|
| `list` | Show top 50 words | `list` |
| `list 100` | Show top 100 words | `list 100` |
| `freq 1 10` | Show words with freq 1-10 | `freq 1 10` |
| `search <text>` | Search for text | `search ᠮᠣᠩ` |
| `delete <id>` | Delete by ID | `delete 12345` |
| `delete-text <text>` | Delete by text | `delete-text ᠮᠣᠩᠭᠣᠯ` |
| `stats` | Show statistics | `stats` |
| `help` | Show help | `help` |
| `exit` | Quit | `exit` |

## Tips for Finding Wrong Words

### 1. Check Low-Frequency Words
```bash
> freq 1 5
```
Words with frequency 1-5 are usually typos or errors.

### 2. Check Very Rare Words
```bash
> freq 1 10
```
Review these carefully - they might be wrong.

### 3. Search for Patterns
```bash
> search xxx
```
Find words containing suspicious patterns.

### 4. View by ID Range
```bash
> list 1000
```
Browse through many words to spot obvious errors.

## Restore Database if Needed

```bash
cp lib/assets/mongol_words.db.backup lib/assets/mongol_words.db
```

## That's All! 🎉

Just run:
```bash
cd /home/chuck/Desktop/zmongolfussylogic
python3 bin/word_manager.py
```

No Flutter, no Dart, no desktop setup needed! Pure Python! 🐍
