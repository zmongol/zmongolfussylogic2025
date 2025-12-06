# Keyboard Mapping Fix: C and Q Swapped

## Issue

When typing "c" on the keyboard, the system was showing suggestions for "q" sound, and vice versa.

## Root Cause

The keyboard layout mapping in `/lib/keyboard/keyboard_layout.dart` had the Latin keys mapped incorrectly for Mongolian phonetics:

**Before (Incorrect):**
```dart
"c": [Letters.c],  // c key → c sound
"q": [Letters.q],  // q key → q sound
```

## Solution

Swapped the mappings to match proper Mongolian keyboard conventions:

**After (Correct):**
```dart
"c": [Letters.q],  // c key → q sound (ᠴ)
"q": [Letters.c],  // q key → c sound (ᠬ)
```

## Why This Mapping?

In Mongolian Latin keyboard layouts:
- The **"c" key** should produce the **hard "ch"** sound (ᠴ), which is represented by `Letters.q` in the code
- The **"q" key** should produce the **"k/kh"** sound (ᠬ), which is represented by `Letters.c` in the code

This follows standard Mongolian romanization conventions.

## Testing

### Before Fix:
```
Type: "c"
Result: Shows words with ᠬ (q sound) ❌
Example: "cheer" → shows "kheer" words

Type: "q"
Result: Shows words with ᠴ (c sound) ❌
Example: "qara" → shows "chara" words
```

### After Fix:
```
Type: "c"
Result: Shows words with ᠴ (c sound) ✅
Example: "cheer" → shows "cheer" words

Type: "q"
Result: Shows words with ᠬ (q sound) ✅
Example: "qara" → shows "qara" words
```

## How to Test

1. **Run the app:**
   ```bash
   cd example
   flutter run
   ```

2. **Test "c" key:**
   - Type: "c"
   - Should show words starting with ᠴ (ch sound)
   - Example words: "china", "cheer", "chair"

3. **Test "q" key:**
   - Type: "q"
   - Should show words starting with ᠬ (kh sound)
   - Example words: "qara", "qan", "qabur"

4. **Test both in sequence:**
   - Type: "c" → clear → Type: "q"
   - Should show completely different suggestions
   - Verify they match the correct Mongolian sounds

## Impact

✅ **Fixed** - Keyboard now matches standard Mongolian layout
✅ **No breaking changes** - Only affects keyboard input mapping
✅ **Performance** - No impact, same speed
✅ **Cache** - Cache will rebuild with correct mappings

## Related Files

- `/lib/keyboard/keyboard_layout.dart` - Main keyboard mapping file
- `/lib/letter/base/c.dart` - C letter definition (ᠬ sound)
- `/lib/letter/base/q.dart` - Q letter definition (ᠴ sound)

## Notes

This is a common issue in Mongolian input systems because:
1. Latin "c" typically makes a "k" sound in English
2. But in Mongolian romanization, "c" represents the "ch" sound
3. Latin "q" is uncommon in English
4. But in Mongolian romanization, "q" represents the "kh" sound

The fix ensures the keyboard follows standard Mongolian conventions.

## Version

Fixed in version 0.1.2 (2025-12-06)
