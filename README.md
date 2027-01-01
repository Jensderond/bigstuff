# Bigstuff

Free up disk space on your Mac by cleaning up what your projects leave behind:
`node_modules`, `vendor`, and `target` folders, builds, caches, logs, finished
Git worktrees, and unused Docker data. Run it in a folder, pick what can go from
the list, and watch your free space grow. It never touches what Git tracks, it
works with touch in a terminal on your phone, and it is written in
[Blood](https://github.com/anomalyco/blood).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/desktop-dark.png">
  <img src="docs/desktop-light.png" alt="The list on a big terminal: how much is selected in big figures, a bar for each kind, a bar for the disk, and below that the items with their size, age and name">
</picture>

On a phone, tap what you want to clean up:

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/phone-dark.png">
  <img src="docs/phone-light.png" alt="Three phone screens: choosing items, the question before anything is deleted, and the progress while cleaning up">
</picture>

## Installation

Bigstuff runs on macOS 15 or newer on Apple Silicon.

```bash
curl -fsSL https://github.com/Jensderond/bigstuff/releases/latest/download/install.sh | sh
```

This puts one file, `bigstuff`, in `~/.local/bin`. Delete that file to
uninstall. Set `BIGSTUFF_DIR` to install somewhere else.

You can also get the files from the
[releases](https://github.com/Jensderond/bigstuff/releases). Apple hasn't
notarized the program, so macOS can block it when you download it with a
browser. The command above doesn't have that problem.

### Updates

Bigstuff keeps itself up to date. When you open the list, it asks GitHub for the
newest version, at most once an hour. It downloads a new version in the
background and says so at the top of the screen, and you get it the next time
you start Bigstuff.

Run `bigstuff --update` to update right away. Set the environment variable
`BIGSTUFF_NO_UPDATE=1` to turn off the automatic updates. A copy that you built
from source never updates itself.

## Usage

Open the list for the folder you are in, or for another one:

```bash
bigstuff
bigstuff ~/Projects
```

You can tap items, tabs, and the bottom line, or use these keys:

| Key          | Action                              |
| ------------ | ----------------------------------- |
| Up, Down     | Move through the list               |
| Space        | Select an item                      |
| `a`          | Select everything in this tab       |
| Tab, `1`–`7` | Show one kind, such as dependencies |
| `s`          | Sort by age or by size              |
| Enter        | Clean up what you selected          |
| `q`          | Quit                                |

Bigstuff asks before it deletes anything, and then lists only what will go, with
what can't be made again on top. You can keep using the list while it cleans up.

These options change what you see:

| Option             | What it does                                        |
| ------------------ | --------------------------------------------------- |
| `-s`, `--size MB`  | Only show what is larger than this, 10 by default   |
| `-p`, `--projects` | Leave out Docker and the caches in your home folder |
| `-l`, `--list`     | Print the list and exit, without deleting anything  |
| `--update`         | Install the newest version                          |

When you mistype an option, such as `--updatw`, `-list`, or `update`, Bigstuff
asks if you want to run the command you meant. A script just gets the error, and
a folder with that name goes first.

### What it finds

A name alone is not enough. A folder counts only when the project file that
explains it is next to it:

| Next to                                          | Folders                                                                        |
| ------------------------------------------------ | ------------------------------------------------------------------------------ |
| `package.json`                                   | `node_modules`, `dist`, `build`, `out`, `.next`, `.nuxt`, `.turbo`, and others |
| `composer.json`, `go.mod`                        | `vendor`                                                                       |
| `Cargo.toml`                                     | `target`                                                                       |
| `pyproject.toml`, `setup.py`, `requirements.txt` | `venv`, `dist`, `build`                                                        |
| `pom.xml`, `build.gradle`                        | `target`, `build`, `.gradle`                                                   |
| `Package.swift`, `Podfile`                       | `.build`, `Pods`                                                               |
| `build.zig`, `pubspec.yaml`                      | `zig-out`, `.zig-cache`, `build`, `.dart_tool`                                 |

It also finds:

- **Logs** — Live logs are emptied, so the program that writes them keeps
  working. Rotated and compressed ones are deleted.
- **Caches in your home folder** — Such as those of Homebrew, npm, Composer,
  Cargo, and Xcode.
- **Git worktrees** — Only those that are clean, merged, unlocked, and not in
  use. Git removes them, and their branches stay.
- **Docker and [DDEV](https://ddev.com)** — Unused images, volumes, and build
  cache, with the name of the DDEV project that a volume belongs to.

### What keeps your work safe

- **Git decides** — What Git tracks is never in the list. Bigstuff checks this
  again right before it deletes a folder.
- **A ◇ instead of a ○** — This may be something that can't be made again, such
  as a database, a `dist` that Git doesn't ignore, or a dependency with unpushed
  commits. "Select all" skips these, so you can only select them one by one.
- **Links stay links** — Bigstuff never follows a symbolic link when it deletes,
  and searches only the disk you started on.
- **A log** — `~/Library/Logs/bigstuff.log` has a line for everything that was
  cleaned up.

> [!warning]
>
> Deleted means deleted. Bigstuff doesn't move anything to the Trash.

### Light and dark

Bigstuff follows the background of your terminal, also when that changes while
it is open.

## Related projects

- **[Vitals](https://github.com/Jensderond/vitals)** — A system monitor with the
  same look, for Linux and macOS. It shows which apps use your CPU and memory,
  and finds programs you forgot about.

## Building from source

You need [Blood](https://github.com/anomalyco/blood) 0.0.28 and the Xcode
Command Line Tools:

```bash
git clone https://github.com/Jensderond/bigstuff.git
cd bigstuff
blood pkg fetch
blood build -o ./bigstuff
```

Check the code and run the tests after a change:

```bash
blood check
blood lint
blood test
```

To release a version, change it in `package.blood`, `main.blood`, and
`update.blood`, and push a tag such as `v0.5.0` with the release notes as its
message. The [roadmap](ROADMAP.md) has the plans and what we learned so far.

## License

[MIT](LICENSE)
