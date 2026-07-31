# Technical notes

Notes gathered while building this patch. If you are writing your own
translation for Scrap Mechanic, these four things will cost you an evening
each.

Findings apply to game version **1.0.3.871**.

---

## 1. The timestamp cache — why your edits appear to do nothing

The game keeps a pre-parsed copy of every language file in `Cache\Data\*.dco`
and decides whether to re-read the source by comparing its **last write time**.

Every normal copy operation preserves that timestamp:

| Tool | Preserves mtime |
|---|---|
| `shutil.copytree` / `shutil.copy2` (Python) | yes |
| `Copy-Item` (PowerShell) | yes |
| `xcopy`, `robocopy` | yes |
| Explorer drag & drop | yes |

So the file on disk is correct, the game reads it as unchanged, serves the old
cached strings, and the screen never updates. This looks exactly like "the game
ignores my files", which sends you hunting in entirely the wrong direction.

After copying, force the timestamp forward:

```powershell
Get-ChildItem $target -Recurse -File | ForEach-Object { $_.LastWriteTime = Get-Date }
```

```python
os.utime(path, None)
```

The `copy /b file+,,` batch idiom does **not** work here — it leaves the
timestamp untouched when source and destination are the same file.

**Symptom to recognise:** you edit a string, restart the game, and see the value
from an earlier edit rather than either the original or the new one.

---

## 2. `.txt` files need a UTF-8 BOM, `.json` files must not have one

The three tag files —

```
InterfaceTags.txt
LogItemInterfaceTags.txt
QuestInterfaceTags.txt
```

— ship with a UTF-8 BOM (`EF BB BF`) in every official language. Without it the
game falls back to the system ANSI code page:

```
PARÇALAR  ->  PARÃ‡ALAR
SİL       ->  SÄ°L
ÇANTASI   ->  Ã‡ANTASI
```

JSON files carry no BOM in any official language. Adding one there is not
recommended.

**How to tell an encoding bug from a font bug:** an encoding bug turns one
character into *two* (`Ç` → `Ã` + `‡`). A missing glyph renders as a single box
(`□`). If you count more characters on screen than you wrote, it is the
encoding, not the font.

---

## 3. `Cache\Bundle` and the integrity check

`Cache\Bundle\core_data.cbo` packs `Data\Gui`. It is rebuilt automatically on
launch and is not something you need to manage.

Deleting it by hand is actively harmful. With the bundle gone, the game hashes
every loose data file, finds the modified ones, logs them and refuses to load a
world:

```
$GAME_DATA/Gui/Language/English/InterfaceTags.txt is modified 1356342741
InvalidChecksumException
```

Leave `Cache` alone. The correct way to revert is Steam's **Verify integrity of
game files**.

Worth knowing: this check does not fire during normal play with modified
language files present. It is the manual bundle deletion that triggers it.

---

## 4. Folder layout must stay flat

A language folder must not contain a folder named after a language, and
`Dialog` must not be nested twice:

```
Data\Gui\Language\Turkish\
    InterfaceTags.txt
    InventoryItemDescriptions.json
    Dialog\QuestDialogs\*.json
    EditorHelp\
```

Broken layouts that a careless `copytree` can produce:

```
Data\Gui\Language\Turkish\Turkish\...          <- wrong
Data\Gui\Language\Turkish\Dialog\Dialog\...    <- wrong
```

The game walks these directories and loads every file it finds, so duplicates
get parsed twice. The log fills with lines like:

```
Raw cache miss! Path: '$GAME_DATA/Gui/Language/Turkish/Turkish/InterfaceTags.txt'
```

---

## Language resolution

`Data\Gui\Language\languages.json` maps a Steam locale to a folder name. Stock
value:

```json
"turkish": "English",
```

Because Axolot never shipped Turkish, the locale points at the English folder.
Changing it to `"turkish": "Turkish"` makes the game read a `Turkish` folder.

There is a catch: the options menu builds its language list from this file and
looks up `MENU_OPTIONS_DISPLAY_LANGUAGE_NATIVE_<LOCALE>` in `InterfaceTags.txt`.
If you add the locale but not the tag, the menu shows the raw tag —

```
#{MENU_OPTIONS_DISPLAY_LANGUAGE_NATIVE_TURKISH}
```

— and selecting it can crash the game. Ship both or neither.

This patch sidesteps the whole question by writing identical content into the
`Turkish`, `English` and `Polish` folders, so the result is the same whichever
folder the game resolves to.

---

## Font atlas

`Data\Gui\Fonts\ManualFontDataInput.xml` controls which code points get baked
into the font atlas. Entries of the form

```xml
<Data type="Override" value="Allow all"/>
```

widen the range so Turkish characters are rasterised. Without this, characters
outside the default range render as boxes even when the underlying font has the
glyphs.

Note that this file is one of the integrity-checked data files (see section 3),
so keep a backup — the installer in this repository makes one automatically.

---

## Useful log lines

The game writes to `Logs\game-<timestamp>.log` inside the install folder.

| Pattern | Meaning |
|---|---|
| `Wrote bundle to disk: ... core_data.cbo` | Bundle rebuilt, with size and entry count |
| `<path> is modified <crc32>` | Integrity check found a changed file |
| `Raw cache miss! Path: ...` | File was not in the parsed cache and was read from disk |
| `Failed to load data cache for '...'` | Normal on first load after a change |
| `'<name>' already mapped to '...' found again at '...'` | Two files share a basename; first one wins |

A quick way to confirm the game is actually reading your files: put a distinct
marker in a visible string, in each language folder, and see which one shows up.

```powershell
# in Data\Gui\Language\<lang>\InterfaceTags.txt
PART_FILTER_PARTS AA-TR
```

Restart the game and check the build menu filter tabs. Whichever marker appears
tells you exactly which folder is live — far faster than reasoning about it.
