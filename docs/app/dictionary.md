---
title: Dictionary
sidebar_position: 7
description: Use your own pre-translated lines, offline, before the translator runs.
---

# Dictionary

A dictionary is a file of lines that you already have translated, for example the script of a game. The app looks a line up in the dictionary **before** it asks the translator.

The order is:

1. **Your dictionary.** A line you already translated.
2. **The app's cache.** A line the app translated before on this computer.
3. **The translator.** Machine translation.

A dictionary lookup is immediate, so a line from your dictionary costs no translation time. The match is exact: there is no fuzzy matching.

## Import a dictionary

1. Open **Settings**.
2. Select **Import dictionary** and pick a `.tsv`, `.txt` or `.json` file.
3. The dictionary is active until you select **Forget dictionary**.

The app never writes to the file. A dictionary is not bundled with the app: it is your own file.

## File formats

In both formats the language pair comes from the file, or from the file name (for example `ja-en.tsv`). If both say something, the file wins.

### TSV (`ja-en.tsv`)

```
# Ja-En dialogue
ja-en
こんにちは<TAB>Hello
```

- The first non-comment line is the pair, for example `ja-en`. A file named `ja-en.tsv` can start with entries instead.
- Each entry is `source<TAB>translation`.
- `#` starts a comment. Blank lines are skipped.
- Inside a cell, `\t`, `\n` and `\\` are escapes.

### JSON (`ja-en.json`)

```json
{
  "pair": "ja-en",
  "entries": {
    "こんにちは": "Hello"
  }
}
```

The `pair` member is optional when the file name gives the pair.

## Errors

The app loads a dictionary as a whole or not at all. A half-loaded file is worse than none. When a file cannot be used, the app says why and names the line number where there is one:

- the file is missing or unreadable;
- the extension is not `.tsv`, `.txt` or `.json`;
- the language pair is not one of the app's pairs;
- a line is malformed;
- the same source line appears twice with two different translations.

## Which lines match

- The pair of the dictionary must equal the current source and target language.
- Text is normalised the same way as the recogniser's output, so spaces between CJK characters do not stop a match.
