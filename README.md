# Scrap Mechanic — Turkish Language Pack

An unofficial Turkish translation for [Scrap Mechanic](https://store.steampowered.com/app/387990/).
The game has no official Turkish support.

**Türkçe:** Scrap Mechanic için gayriresmî Türkçe yama. Kurulum için `install.bat`
dosyasına çift tıkla, oyunun klasörünü gir, bitti.

---

## Install

1. Download this repository (**Code → Download ZIP**) and extract it.
2. Close Scrap Mechanic if it is running.
3. Double-click **`install.bat`**.
4. Press Enter if it found your game, or paste the game folder path.

No Python, no dependencies. The installer uses PowerShell, which ships with
Windows 7 and newer.

The installer tries to locate the game through the Steam registry entry and
`libraryfolders.vdf`, so it works on any drive. If detection fails it asks you
for the path:

```
  Enter the folder that contains Release\ScrapMechanic.exe
  Example:  D:\SteamLibrary\steamapps\common\Scrap Mechanic

  Game folder: _
```

To find it yourself: in Steam, right-click **Scrap Mechanic → Manage → Browse
local files**.

## Uninstall

Run **`uninstall.bat`** — it deletes the `Turkish` folders the installer created
and puts back the `languages.json` saved in `backup\`.

If you no longer have that folder, use Steam instead:

> Right-click Scrap Mechanic → Properties → Installed Files →
> **Verify integrity of game files**

Steam replaces every modified file. Saved worlds and blueprints are untouched.

---

## What is translated

| Area | Scope |
|---|---|
| Interface | Menus, settings, key bindings, tooltips, HUD |
| Items and blocks | ~1000 Survival entries, ~180 base game entries — names and descriptions |
| Quests | Dialogue, logbook entries, quest objectives |
| Other | Loading screen tips, character customization |

## Requirements

- Windows 7 or newer
- Scrap Mechanic, with its in-game language set to **Türkçe** after installing

## Compatibility

Tested on game version **1.0.3.871**.

The patch only touches text files. It does not modify game logic, and it does
not interfere with Steam Workshop mods. A game update may overwrite the patch —
just run `install.bat` again.

---

## How it works

The translation goes into a `Turkish` folder, which the game does not ship —
`languages.json` maps the `turkish` locale to `English` out of the box:

```
Data\Gui\Language\Turkish\
Survival\Gui\Language\Turkish\
ChallengeData\Gui\Language\Turkish\
```

One shipped file is edited, `Data\Gui\Language\languages.json`, so that the
`turkish` locale points at the new folder. Pick **Türkçe** in the game's
language setting afterwards.

**Nothing else the game ships may be touched.** The client checksums its own
data files against the host's when you join a multiplayer world, and a single
modified file throws `InvalidChecksumException` and drops you back to the menu.
Single player keeps working, so a bad install looks fine until a friend invites
you. That rules out two things earlier versions of this patch did: copying the
translation over the `English` and `Polish` folders, and adding the native
Turkish menu label to `Data\Gui\Fonts\ManualFontDataInput.xml`.

If you are curious about why a naive file copy is *not* enough, read
[docs/TECHNICAL.md](docs/TECHNICAL.md). It documents four non-obvious traps in
the game's data pipeline — the timestamp cache in particular will silently make
your changes appear to do nothing.

---

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Nothing changed in game | The game is still running an older session, or file timestamps were preserved | Fully close the game and run `install.bat` again |
| Garbled letters (`PARÃ‡ALAR`, `SÄ°L`) | A `.txt` file lost its UTF-8 BOM | Reinstall — the shipped files have the BOM |
| Raw tag shown, e.g. `#{PART_FILTER_PARTS}` | `InterfaceTags.txt` did not copy | Reinstall |
| `InvalidChecksumException` when joining a friend's world | A file the game ships was modified — usually an old install that wrote into `English`/`Polish`, or a hand-deleted `Cache` folder | Verify game files through Steam, then run `install.bat` again |
| Game crashes when picking Turkish in the language list | Partial install — `languages.json` present without its tags | Reinstall |

If none of these fit, open an issue and include the newest file from the
`Logs\` folder inside your game directory.

---

## Contributing

Translations live in plain text and JSON under `files\`:

- `files\Data_Turkish\InterfaceTags.txt` — interface strings, `TAG_NAME value`
  per line
- `files\Data_Turkish\InventoryItemDescriptions.json` — base game items
- `files\Survival_Turkish\inventoryDescriptions.json` — Survival items
- `files\Data_Turkish\Dialog\QuestDialogs\*.json` — quest dialogue

Two rules when editing:

1. Save `.txt` files as **UTF-8 with BOM**. Save `.json` files as **UTF-8
   without BOM**. This mirrors what the game's official languages ship.
2. Never rename or translate a tag name or a UUID key — only the value.

Pull requests are welcome.

---

## License

MIT — see [LICENSE](LICENSE). Use it, fork it, ship it.

The license covers the installer scripts, the documentation and the Turkish
translation text in this repository. It does not cover Scrap Mechanic itself.
The tag names, identifiers and file structure the patch targets belong to the
game and are referenced here only so the translation loads.

## Disclaimer

Unofficial, community-made, not affiliated with or endorsed by Axolot Games.
Use at your own risk. The installer backs up the files it replaces, and Steam's
file verification restores everything either way.
