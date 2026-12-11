# Codestyle checks

Two scripts lint the repository in CI: `codestyle-cpp.py` (C++) and `codestyle-sql.py` (SQL updates). This page
documents the SQL one. The rules it enforces are the [SQL standards](https://www.azerothcore.org/wiki/sql-standards).

## Running it

```
python apps/codestyle/codestyle-sql.py [--dry-run] [PATH ...]
```

- No `PATH`: checks every file in `data/sql/updates/pending_db_*`, and fails the directory check for files changed in
  `data/sql/base` or `data/sql/archive` compared to `origin/master` (it runs `git fetch origin master`). This is what
  CI runs (`.github/workflows/sql-codestyle.yml`).
- `PATH`: checks only those files, or the `.sql` files below those directories. Nothing is fetched.
- `--dry-run`: same report, but the exit code is always 0 and git is never fetched.
- It runs from any directory, needs Python 3.10+ and no extra packages.

Every file goes through every check and every finding is printed: the script never stops at the first error, not
even for a file it can't read. Errors (❌) fail the run with exit code 1. Warnings (❗) are listed after the errors
and never fail it. The summary gives each check one status: Passed, Failed, Warnings, or Skipped when no file held
anything the check applies to.

Comments and the content of string literals are ignored by every check except the blank lines, whitespace, newline
and SQL codestyle checks, so a keyword or a `;` inside a text value is not read as SQL.

## Checks

What each check fails on:

- **Multiple blank lines**: two blank lines in a row, or a blank line at the end of the file.
- **Trailing whitespace**: spaces or tabs at the end of a line.
- **Newline**: a last line without a newline.
- **SQL codestyle**: any mention of `broadcast_text`, `EntryOrGuid` instead of `entryorguid`, `;;`, a line starting
  with a tab, a file that is not UTF-8.
- **INSERT, UPDATE & DELETE safety usage**:
  - `REPLACE INTO`.
  - An `INSERT` whose `DELETE` for the same table is not the statement directly above it. A batch split over several
    `INSERT`s shares one `DELETE`.
  - Anything but ``DELETE FROM `table` `` and ``INSERT INTO `table` `` on one line with single spaces.
  - An `INSERT` without its column list.
  - A `DELETE` on `creature_template`, `gameobject_template`, `item_template` or `quest_template`.
  - A `DELETE` or `UPDATE` on `creature` or `gameobject` that joins, uses `OR`, or doesn't filter on both `id` and
    `guid`.
- **Missing semicolon**: a statement without its `;`, a missing comma between two value rows.
- **Backtick**: a table or column name without backticks.
- **Directory**: a file added or changed in `data/sql/base` or `data/sql/archive`.
- **Table engine**, in `CREATE TABLE` / `ALTER TABLE`: an engine other than InnoDB, a `ROW_FORMAT` other than
  `DEFAULT`, a charset other than `utf8mb4`, a collation other than `utf8mb4_unicode_ci`. The `name` column of
  `characters`, `profanity_name` and `reserved_name` must use `utf8mb4_bin`.
- **Column type**, in `CREATE TABLE` / `ALTER TABLE`: an integer display width (`INT(11)`), `BOOL`, `MEDIUMINT`.
  Warns on `UNSIGNED` with `FLOAT`, `DOUBLE` or `DECIMAL`.
- **USE statement**: `USE <database>`, since the database name is configurable.
- **Bitwise mask**: an `UPDATE` assigning a number other than 0 to a flag column (`BITWISE_COLUMNS`: `unit_flags`,
  `npcflag`, `flags_extra`, ...) instead of `` `x` = `x` | N `` or `` `x` = `x` & ~N ``. Only warns for masks usually
  written whole (`BITWISE_WARNING_COLUMNS`: `spell_proc`, `phaseMask`, `spawnMask`, ...).
- **Compact queries**: back-to-back statements that differ only in the row they name: `DELETE ... WHERE x = N`,
  single-row `INSERT`s with the same columns, `UPDATE`s with the same `SET`. Only warns when they are spread over the
  file, and always only warns for `smart_scripts` and `conditions`.
- **Sniffed data**: never fails. Warns when an `UPDATE` or `INSERT` writes a sniffed column (`SNIFFED_COLUMNS`), and
  when an `UPDATE` changes `AIName` or `ScriptName`.

The lists the checks use (`NOT_DELETE_TABLES`, `COMPACT_WARNING_TABLES`, `BITWISE_COLUMNS`, `BITWISE_WARNING_COLUMNS`,
`SNIFFED_COLUMNS`) are at the top of the script. `SNIFFED_COLUMNS` mirrors `.agents/docs/systems/sniffed-fields.md`:
change both together.

When a finding is intended, say so in the pull request and ask a maintainer: there is no inline switch to silence
a check.

## Tests

```
python -m unittest discover -s apps/codestyle/tests -v
python apps/codestyle/codestyle-sql.py --dry-run apps/codestyle/tests/fixtures
```

`tests/fixtures/pending_db_world/all_errors.sql` provokes every finding, `clean.sql` passes without one. The tests
assert that a single run reports all of them, that a dry run exits 0 and that the clean file passes. A new check
needs a block in `all_errors.sql` and its message in `tests/test_codestyle_sql.py`. The fixtures hold whitespace
mistakes on purpose: `tests/fixtures/.editorconfig` keeps editors from repairing them.
