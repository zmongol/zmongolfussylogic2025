# Word Bank Manager - CORRECTED Instructions

## Your Database Location

Your database is at: **`lib/assets/mongol_words.db`**

## Step-by-Step Instructions

### 1. Backup Your Database First! ⚠️

```bash
cd /home/chuck/Desktop/zmongolfussylogic
cp lib/assets/mongol_words.db lib/assets/mongol_words.db.backup
```

### 2. Run the Command-Line Tool (Easiest)

```bash
cd /home/chuck/Desktop/zmongolfussylogic
dart run bin/word_bank_manager.dart
```

**Example commands:**
```bash
> stats                  # See database statistics
> list 50               # List top 50 words by frequency
> freq 1 10             # Show low-frequency words (likely wrong)
> search ᠮᠣᠩᠭᠣᠯ         # Search for specific text
> delete 12345          # Delete word by ID
> help                  # Show all commands
> exit                  # Quit
```

### 3. Or Run the GUI Tool (Visual)

```bash
cd /home/chuck/Desktop/zmongolfussylogic
flutter run -d linux bin/word_bank_gui.dart
```

**Note**: You need to run from the main project directory (`zmongolfussylogic`), NOT from inside `example/`.

## Quick Test

Let's verify the tools can find your database:

```bash
cd /home/chuck/Desktop/zmongolfussylogic
ls -la lib/assets/mongol_words.db
```

You should see something like:
```
-rw-r--r-- 1 chuck chuck 1234567 Dec  6 12:00 lib/assets/mongol_words.db
```

If you see this, the database exists and the tools will find it!

## Example Workflow

```bash
# 1. Go to project directory
cd /home/chuck/Desktop/zmongolfussylogic

# 2. Backup database
cp lib/assets/mongol_words.db lib/assets/mongol_words.db.backup

# 3. Run the tool
dart run bin/word_bank_manager.dart

# Inside the tool:
> stats
📊 Database Statistics:
   Total words: 12453
   Avg frequency: 45.32
   Frequency range: 1 - 850

> freq 1 5
📊 Words with frequency 1-5:
ID       Mongolian            Length   Frequency
────────────────────────────────────────────────────────
9876     ᠮᠣᠩᠭᠣᠯxxxxx        11       2        ← Wrong!
9877     ᠲᠠᠯᠠyyyyy          9        1        ← Wrong!

> delete 9876
⚠️  Delete word #9876 "ᠮᠣᠩᠭᠣᠯxxxxx" (freq: 2)? (yes/no): yes
✅ Deleted word #9876

> exit
```

## If You Get "Could not find database"

The tool automatically searches these paths:
1. `lib/assets/mongol_words.db` ✅ (your database is here)
2. `assets/db/words.db`
3. `example/assets/db/words.db`

Make sure you run the command from `/home/chuck/Desktop/zmongolfussylogic` (the main project directory).

## Restore Database if Needed

```bash
cp lib/assets/mongol_words.db.backup lib/assets/mongol_words.db
```

## Tips

- **Low frequency (1-10)** = Usually wrong words or typos
- **High frequency (100+)** = Common, correct words
- **Unusual length (15+)** = Might be corrupted
- Start by reviewing words with frequency 1-5
- Delete one at a time and confirm each deletion

## Ready to Use! 🎉

The tools have been updated to find your database at `lib/assets/mongol_words.db`.

Just run:
```bash
cd /home/chuck/Desktop/zmongolfussylogic
dart run bin/word_bank_manager.dart
```
