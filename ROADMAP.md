# Bigstuff Roadmap

This page says what `bigstuff` is for, what comes next, and what we learned
while building the first version. It is for anyone who picks up the work.

## Goal

Free disk space from software projects without risk. General Mac cleaners
already exist, and some also remove project artifacts. `bigstuff` stands apart
by knowing what is safe to delete, because it understands Git.

## Done

These work since version 0.3.0:

- **Instant list** — Items show while the search still runs, first with the
  sizes of the last run.
- **Worktrees** — Offered only when clean, merged, unlocked, and not in use. Git
  removes them, without `--force`.
- **Docker and DDEV** — Unused images, volumes, and build cache, each with the
  project it belongs to.
- **Cleaning in the app** — Items show how it goes, and the list stays usable.
- **Automatic updates** — As in Vitals. A small task wakes the screen when one
  is in, because an idle screen is never drawn.
- **The look of Vitals** — Big figures, a meter per kind, and a light and a dark
  version.

## Features

These are in order of value:

1. **Honest sizes** — Show what deleting really frees. APFS clones make a folder
   look bigger than that.
2. **Project age** — Show the last commit next to the last install or build.
3. **Database snapshots** — Say whether DDEV has a snapshot before someone
   removes a database.
4. **Squashed branches** — A branch that was merged by squashing counts as not
   merged now.

> [!warning]
>
> Docker calls the volume of a stopped DDEV project reclaimable, but it can hold
> that project's database. "Select all" has to keep skipping whatever cannot be
> made again.

## Performance

What still takes time is measuring sizes:

- **Skip what did not change** — A change time does not tell that a file grew.
  FSEvents could, but nobody tried that yet.
- **First run** — Without remembered sizes, projects can show below the home
  caches for a few seconds.

## Safety and Configuration

- **A list of folders to never touch** — And an optional move to the Trash.
- **Rules in a file** — The rule for `kache` and the list of home caches are
  hardcoded now.
- **Other systems** — Linux and Intel Macs are untested.
- **Homebrew** — Install with `brew`.

> [!caution]
>
> Blood is pre-alpha and most releases break something. Users of a ready-made
> binary do not notice, but expect upkeep.

## Lessons Learned

Keep these in mind when changing the code:

- **A name is not enough** — Many `dist` and `vendor` folders are committed
  source. An item needs its project file next to it and no files tracked by Git.
  When Git fails, the item counts as tracked.
- **Stay on one volume** — OrbStack mounts running containers in the home
  folder.
- **Leave local state alone** — `.wrangler` and `.terraform` can hold databases
  or state.
- **`kache` empties itself** — Its daemon keeps an index open, so we run
  `kache clean --cache`. Only its dry run was tested.
- **Ignored files in a worktree** — `git worktree remove` deletes `.env` and
  `data/` without a word, so we say so and never include such a worktree in
  "select all".
- **One process per folder is slow** — Asking `git` about 2,000 folders took 7
  seconds of CPU time. We read its index, and ask `git` only when that has a
  form we do not know.
- **The counts are running totals** — Change marks, states, and sizes only
  through the methods of `Picker`, or the totals go wrong.
- **Check again before deleting** — A list can be open for hours, so `clean`
  asks once more whether Git tracks a folder or a worktree is still finished.
- **Not tracked is not the same as not yours** — Someone can have a new `build`
  folder that was never committed. Folders with such common names are only
  ordinary items when Git ignores all of it.
- **Quiet folders** — The search skips folders without subfolders and logs while
  they are unchanged. Change `QUIET_HEAD` in `sizes.blood` when the rules for
  logs or generated folders change.
- **`on_click` in `tui`** — It attaches to the node that closed last, so call it
  after the block, not inside it.
- **Taps on exit** — The picker closes when a tap starts, so `drain_input` reads
  away the end of the tap. A child process with `timeout_ns` cannot read the
  terminal.
- **Reading an extra chunk** — Skipping the last `getdirentries` call per folder
  made no measurable difference.
