# ParseString

A lightweight **multilingual placeholder string formatter** addon for Godot 4.

Write UI text, dialogue, or log templates once per language using `$n` placeholders, then fill them at runtime with any `str()`-formattable value.

> Engine: **Godot 4.4+** (developed on 4.7, GL Compatibility) · License: **MIT** · Repo: [Godot-Parse-String](https://github.com/InterAsiree/Godot-Parse-String.git)

🌐 **English** | [中文](README_zh-CN.md)

---

## Highlights

- **Per-instance multilingual templates** — one `ParseString` resource holds templates for many languages (`US` / `zh-cn` / `jp` / ...)
- **Any `str()`-formattable type** — `$1`… placeholders accept String, numbers, `bool`, `Vector2/3`, `Color`, `Object`, and more
- **Language fallback** — `override → global → default → first available`
- **Missing-argument fallback** — uses `missing` instead of crashing
- **`$$` escape** — outputs a literal `$`
- **Side-effect-free parsing** — `parse_lang()` parses in a specific language without touching the global language
- **Editor self-test** — `Project → Tools → ParseString Self-Test` verifies everything in the Output panel

## Install

1. Copy the contents of this folder into your project's `res://addons/parse_string/`
2. In the editor: `Project → Project Settings → Plugins`, enable **ParseString**

Once enabled, `ParseString` is globally available (it also appears in `Resource → New Resource`).

## Quick start

```gdscript
# 1. Create an instance with a template for the default language (US)
var ps := ParseString.new("hello, world! $1")
ps.set_language_str("zh-cn", "你好$1,$2世界!")
ps.set_language_str("jp", "$1、こんにちは $2")

# 2. Switch the global language and parse
ParseString.set_language("zh-cn")
print(ParseString.parse(ps, "Xiao Ming", 3.14))   # 你好Xiao Ming,3.14世界!
print(ParseString.parse(ps, true, false))         # 你好True,False世界!

# 3. Parse in a specific language without changing the global one
print(ParseString.parse_lang(ps, "jp", "Taro"))   # Taro、こんにちは

# 4. Any str()-formattable type works
var pos := ParseString.new("pos: $1")
print(ParseString.parse(pos, Vector2(1.5, 2.5)))  # pos: (1.5, 2.5)

# 5. $$ escape and missing-argument fallback
var price := ParseString.new("cost: $$1 = ￥$1")
print(ParseString.parse(price, 10))               # cost: $1 = ￥10
print(ParseString.parse(ps, "only one arg"))      # 你好only one arg,   世界!
```

Templates can also live in a `.tres` resource so the dictionary is editable in the inspector.

## Syntax

| Syntax | Meaning |
| --- | --- |
| `$n` | placeholder, 1-based argument index (`$1`, `$12`) |
| `$$` | escaped literal `$` |
| other `$` | output as-is |

Arguments are converted with `str()`, so **every `str()`-formattable type** is supported; a missing argument falls back to `missing` (3 spaces by default).

## API

| Member | Type | Description |
| --- | --- | --- |
| `default_language` | `static String` | default language key, 3rd level of fallback (`"US"`) |
| `language` | `static String` | current global language (`"US"`) |
| `missing` | `static String` | fallback text for missing args (`"   "`) |
| `collection` | `@export Dictionary[String,String]` | per-language templates, keyed by language code |
| `ParseString.new(template := "")` | ctor | template for the default language; empty = empty instance |
| `set_language_str(lang, template)` | method | set a template for a language |
| `set_language(lang)` | `static` | set the global language |
| `parse(ps, ...args)` | `static` | parse with the global language |
| `parse_lang(ps, lang, ...args)` | `static` | parse with a specific language, no global side effects |

Fallback order: override → global → `default_language` → first available key; an empty dictionary parses to `""`.

## Changelog

### v1.1.0
- **Any `str()`-formattable type** can be passed as an argument (previously limited to `String` / `int` / `float` / `bool`)
- Migrated to a standalone repository; MIT licensed; bilingual docs

### v1.0.0
- Fixed out-of-bounds crash when a template ends with `$`
- Fixed `$0` misreading `args[-1]` (or crashing on an empty args array); now treated as missing
- Unified all type output through `str()` (removed the hardcoded `['False','True']` branch)
- Added `$$` escape for literal `$`
- Added `parse_lang()` — parse in a specific language without changing the global one
- Refactored core into `_parse_impl` / `_select_lang_string`; cleaner fallback chain
- Added GDScript doc comments for every public member

## License

MIT — see [LICENSE](LICENSE).
