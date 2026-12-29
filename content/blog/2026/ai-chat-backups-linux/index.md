---
title: "Can I read my old Claude Code chats without a subscription?"
images: ["social-fallback.webp"]
date: 2026-12-29T21:32:50+05:30
draft: false
description: "I cancelled Claude Code and tried to find one old answer on Linux. Here's what I backed up, how I restored it and where I found the reply."
summary: "Both backups kept all 120 project notes. Only the full backup kept my chats. Could I still find the reply that explained a Kubernetes error?"
tags: ["claude-code", "antigravity", "gemini", "linux", "backups"]
categories: ["Tutorials"]
slug: "ai-chat-backups-linux"
---

{{< lead >}}
When I cancelled my Claude Code subscription, I wanted to try Codex and a few other AI tools to see how each one handled the same work.
{{< /lead >}}

I thought one prompt would be enough. I could ask the next assistant to go through my Claude Code files and pick up where I left off.

Then I wondered, what if I don't subscribe to any of them?

Say I take a break from IT for a year. When I come back, I can get my code from GitHub. But where do I find the conversation that helped me fix a problem?

**I could read my saved Claude Code chats in a Linux terminal without signing in.** I tried it with an error I remembered from setting up a Kubernetes cluster on AWS.

My machine said `no such host`. Four minutes later, it found the cluster's address.

I could write "wait four minutes and try again" in my notes. But what if I wait four minutes next time and still get the error? **What do I check then?**

That's the reply I wanted to find.

**Already have your Claude Code chats on this machine?**

Open a Linux terminal. Replace `no such host` with a phrase you remember.

```bash
cd ~/.claude/projects &&
  LC_ALL=C grep -ilF -- \
    'no such host' */*.jsonl
```

The first line takes you to Claude Code's projects folder. Then `grep` searches the chat files for your phrase. It prints each matching filename once, even if the phrase appears ten times in that file.

{{< accordion >}}
{{< accordionItem title="How does this command find my chats?" >}}

Suppose you have three chat files in two project folders. Here are some made-up filenames.

```text
~/.claude/projects/
├── shop/
│   ├── chat-1.jsonl
│   └── chat-2.jsonl
└── blog/
    └── chat-3.jsonl
```

In `*/*.jsonl`, the first `*` matches `shop` and `blog`. The second part, `*.jsonl`, matches the chat files inside each folder. The shell skips files in deeper folders.

If only the second chat in `shop` contains `no such host`, you'll see one line.

```text
shop/chat-2.jsonl
```

`-ilF` combines three options. Here is what each part of the command does.

| Part | What it does |
|---|---|
| `cd ~/.claude/projects` | Changes folders. The `~` stands for your home folder. |
| `&&` | Runs the search only if the folder change succeeds. |
| `LC_ALL=C` | Limits case matching to the letters A to Z. Leave it out when searching in other languages. |
| [`grep`](https://manpages.debian.org/trixie/grep/grep.1.en.html) | Looks for the phrase inside the files. |
| `-i` | Ignores case, so `No such host` matches too. |
| `-l` | Prints filenames instead of matching lines. |
| `-F` | Treats the phrase as ordinary text. A full stop matches a full stop. |
| `--` | Ends the options so a phrase starting with a dash still works. |
| `\` | Continues the command on the next line. |
| `'no such host'` | The quotes keep all three words together as one search phrase. |

{{< /accordionItem >}}
{{< /accordion >}}

Stay in the same terminal. Replace `project/chat.jsonl` with one of the filenames `grep` printed.

```bash
less -i -- 'project/chat.jsonl'
```

`less` opens that file for reading, one screen at a time. You can look through the chat without changing it.

Type `/no such host` and press Enter to find the phrase inside the file. Press `n` for the next match and `q` to quit.

{{< accordion >}}
{{< accordionItem title="How do I read a chat with less?" >}}

Suppose `grep` printed `shop/chat-2.jsonl`, as in the example above. Here's what you'd run.

```bash
less -i -- 'shop/chat-2.jsonl'
```

| Part | What it does |
|---|---|
| [`less`](https://manpages.debian.org/trixie/less/less.1.en.html) | Lets you move through a long file and search inside it. |
| `-i` | A lowercase search for `no such host` also finds `No such host`. If you type a capital letter, the case has to match. |
| `--` | Ends the options so `less` can open a filename that starts with a dash. |
| `'shop/chat-2.jsonl'` | Opens `chat-2.jsonl` inside the `shop` folder. The quotes keep the path together even if it contains spaces. |

Once the file opens, use these keys.

| Key | What it does |
|---|---|
| `/` | Starts a search. Type the words you remember and press Enter. |
| `n` | Jumps to the next match. |
| `N` | Goes back to the previous match. |
| Space | Moves forward one screen. |
| `b` | Moves back one screen. |
| `q` | Closes the file and returns you to the terminal prompt. |

If you see `(END)` at the bottom, you've reached the end of the file. You can still scroll back or press `q` to leave.

{{< /accordionItem >}}
{{< /accordion >}}

1. [How I found one reply in 32 files](#how-would-i-find-a-chat-a-year-later)
2. [Which backup had my chats?](#which-backup)
3. [How to back up and restore your AI chats on Linux](#make-a-copy)

## Which backup had my conversations? {#which-backup}

On December 7, 2026, I made two backups and named them `portable` and `full`. The tutorial below makes a separate copy of the chat folders you choose.

My portable backup had **351 files and no chats**.

| What I counted on December 7 | Portable | Full |
|---|---:|---:|
| All files | 351 | 4,130 |
| Memory files | 120 | 120 |
| Main chat logs | 0 | 70 |
| Logs from tasks Claude handed to other assistants | 0 | 143 |

The first row includes the rows below it. Those 351 files include all 120 notes.

What would I use a memory file for?

When I'm practising DevOps, I want to write the Dockerfile myself. A note can tell the next assistant to let me try first.

But which commands did I run when my machine couldn't find the cluster? For the commands and Claude's replies, I needed the full backup.

I can take my notes to another machine with the portable copy. I still keep it private because those notes can reveal project names and details of my work.

### Did those 70 files cover every conversation?

I could see 70 chat files. How could I tell if any were missing? I needed something to compare them with.

Claude Code kept a separate record of what I typed in `~/.claude/history.jsonl`. The `~` stands for my home folder. Each entry had a session ID, a label that tied it to a chat.

Why count IDs? I could ask ten questions in one chat. That would give me ten entries in my history, all with the same ID.

A Python script counted each ID once and compared it with the filenames. If the ID was `abc123`, the script looked for `abc123.jsonl` inside a project folder.

| What I found | Session IDs |
|---|---:|
| Different IDs in my history | 287 |
| With a matching chat file | 70 |
| Without a matching chat file | 287 - 70 = 217 |

**Had I lost 217 conversations?**

Some entries were commands like `/resume`. I wanted to know how many of those 217 IDs had a question I might want to read again. So I tried a shortcut. I skipped blank entries and anything starting with `/`.

For **94 IDs**, at least one entry remained. Sometimes the only word left was `hi`.

For the other **123 IDs**, every nonblank entry started with `/`. For some, all I found was `/resume`.

Then I spotted a problem. One of my questions started with `/tmp`, a Linux folder. My shortcut skipped it along with the commands.

**So, did I lose 217 conversations?** I don't know. Even when I found a question in `history.jsonl`, I could only see what I typed. Without the matching chat file, I couldn't tell whether Claude had replied or what it had said.

{{< accordion >}}
{{< accordionItem title="How can I check my own session IDs with Python?" >}}

This Python 3 example combines the two checks in one script. It reads your input history and looks at filenames. It prints counts only. It doesn't change your files or print your messages.

To check the files on your machine, open a Linux terminal and run this command.

```bash
cd ~/.claude
```

To check a restored backup instead, open a terminal in its `.claude` folder. You need both `history.jsonl` and `projects/` from the same copy. If you follow the [backup steps below](/blog/ai-chat-backups-linux/#make-a-copy), include the optional history file.

Paste the whole block into that terminal, including the first line and the last `PY`.

```bash
python3 - <<'PY'
import json
from pathlib import Path

history = Path("history.jsonl")
projects = Path("projects")
if not history.is_file() or not projects.is_dir():
    raise SystemExit(
        "Open the .claude folder containing "
        "history.jsonl and projects."
    )

chat_ids = {
    path.stem for path in projects.glob("*/*.jsonl")
    if path.is_file()
}
if not chat_ids:
    raise SystemExit(
        "No main chat files found. "
        "Check the folder layout."
    )

all_ids = set()
with_text = set()
kept = set()

with history.open(encoding="utf-8") as lines:
    for number, line in enumerate(lines, 1):
        if not line.strip():
            continue
        try:
            row = json.loads(line)
            session_id = row["sessionId"]
            text = row["display"].strip()
            if (
                not isinstance(session_id, str)
                or not session_id
            ):
                raise ValueError
        except (
            ValueError, KeyError,
            TypeError, AttributeError,
        ):
            raise SystemExit(
                f"Check history.jsonl line {number}."
            ) from None

        all_ids.add(session_id)
        if text:
            with_text.add(session_id)
            if not text.startswith("/"):
                kept.add(session_id)

unmatched = all_ids - chat_ids
print("IDs in history:", len(all_ids))
print("With a chat file:", len(all_ids & chat_ids))
print("Without a chat file:", len(unmatched))
print("  Other text found:", len(unmatched & kept))
print(
    "  Slash entries only:",
    len((unmatched & with_text) - kept),
)
print(
    "  Blank entries only:",
    len(unmatched - with_text),
)
PY
```

Here are the counts for my files. Yours will depend on what Claude Code saved.

```text
IDs in history: 287
With a chat file: 70
Without a chat file: 217
  Other text found: 94
  Slash entries only: 123
  Blank entries only: 0
```

**The last three lines divide up the 217 IDs.** If one ID has both `/resume` and `hi`, it counts once under `Other text found`. If it has only `/resume`, it counts under `Slash entries only`.

| Part of the script | What it does |
|---|---|
| `*/*.jsonl` | Looks one folder down and skips logs in deeper folders. |
| `path.stem` | Takes `abc123.jsonl` and gives me `abc123`. |
| `set()` | Keeps each ID once, even if it appears on several lines. |
| `sessionId` | Identifies the session an entry belongs to. |
| `display` | Holds the text I typed. |
| `startswith` | Checks whether the text starts with `/`. A command and a file path can both pass this test. |
| `-` | Subtracts the IDs with chat files from the IDs in my history. |
| `&` | Keeps only the IDs that appear in both groups. |

If the script stops at a line number, check that line privately. It may contain a message or command you typed. The script expects the same history format and folder layout I found on my machine.

{{< /accordionItem >}}
{{< /accordion >}}

If I want to read an old answer, I need to save the chat files in `projects/`. Keeping `history.jsonl` alone would leave me with my side of the conversation.

## What did my first backup miss?

When I tried Codex, I wanted the yellow line I was used to seeing at the bottom of my terminal. In Claude Code, it showed how much of the available space my conversation had used.

I went looking for the settings so I could set up something similar in Codex. That's when I realised my backup script had missed them.

My script copied `~/.claude/` and `~/.claude.json`. The yellow line had its own settings folder under `~/.config/`.

I also found [skills](https://code.claude.com/docs/en/skills) in two of my projects. These are instructions Claude can reuse for a task. Each project had its own `.claude/skills/` folder.

| What I wanted to save | Where I found it on my Linux machine |
|---|---|
| [Claude Code conversations](https://code.claude.com/docs/en/how-claude-code-works) | `~/.claude/projects/` |
| History of what I typed | `~/.claude/history.jsonl` |
| Other Claude Code settings | `~/.claude.json` |
| Yellow status line settings | `~/.config/ccstatusline/` |
| Project-specific skills | `.claude/skills/` inside each project |

Some files were symbolic links. Think of a shortcut on your desktop. If you copy the shortcut to another computer and leave the file behind, the shortcut has nothing to open.

I added the status line settings to my backup and made sure I also saved the files those links pointed to.

| Full backup | All files | Main chat files |
|---|---:|---:|
| December 7 | 4,130 | 70 |
| December 26 | 4,149 | 70 |

The newer backup had 19 more files. Both had the same number of main chat files.

**Before you make your own backup, check where your assistant saves its settings and where each project keeps its instructions.**

## Where did Antigravity keep my conversations?

Finding the settings for that yellow line made me wonder what else I might have missed. I had used Antigravity too. Where had it saved my chats?

On December 26 I found SQLite databases in three folders. SQLite lets an app store tables of information in a file.

| Folder under `~/.gemini/` | Databases |
|---|---:|
| `antigravity/conversations/` | 20 |
| `antigravity-cli/conversations/` | 1 |
| `antigravity-ide/conversations/` | 16 |
| Total | 37 |

The `cli` in `antigravity-cli` stands for command-line interface. The `antigravity-ide` folder belonged to the code editor.

I counted 21 conversation IDs across 37 files. All 16 editor files shared IDs with files in another folder.

Could I keep one from each pair?

I compared the contents. All 16 pairs differed, so I kept all 37 files.

### Could I read the replies without opening Antigravity?

Yes. I found readable text under `brain`. I would have missed it if I had saved only the `conversations` folders.

Here's one path with the conversation ID replaced.

```text
~/.gemini/antigravity/brain/<id>/.system_generated/logs/transcript_full.jsonl
```

The December 26 archive held **21 text logs** with questions and replies. On December 28 my machine had 23. Had the backup missed two?

The first entry in each of the two extra logs came after the backup. All 21 archived logs matched their local copies byte for byte.

Did those 21 logs belong to the same 21 conversations?

In the December 26 backup, the database filenames contained the conversation IDs. Under `brain`, each log sat inside a folder named after its conversation ID. **All 21 IDs matched.**

I could read the replies in those logs. I haven't tested whether Antigravity can reopen the restored databases.

{{< accordion >}}
{{< accordionItem title="How can I search my Antigravity chats?" >}}

Open a terminal in the restored `.gemini` folder. Replace `no such host` with a phrase you remember.

```bash
LC_ALL=C grep -rilF \
  --include=transcript_full.jsonl \
  -- 'no such host' .
```

`grep` starts here (`.`) and searches subfolders (`-r`). The `--include` option limits the search to files named `transcript_full.jsonl`.

Only one of the 21 logs in my December 26 backup contained `no such host`. The matching entry said `VIEW_FILE`. The words came from a file Antigravity had opened.

That match alone couldn't tell me whether I'd asked Antigravity about the error.

Open a matching log in a text editor and search for the phrase again. Read the lines around it to see whether the words came from a question, a reply or a file the assistant read.

The Python example later in this post expects Claude Code's chat format.

{{< /accordionItem >}}
{{< /accordion >}}

### What about other assistants?

| Assistant | Where to look |
|---|---|
| Codex CLI | I found logs in `~/.codex/sessions/`. |
| [Gemini CLI](https://geminicli.com/docs/cli/session-management/) | Look in `~/.gemini/tmp/<project-folder>/chats/`. Replace `<project-folder>` with the folder name Gemini CLI gave your project. |
| [ChatGPT](https://help.openai.com/en/articles/7260999-exporting-your-chatgpt-history-and-data) or [Claude](https://support.claude.com/en/articles/9450526-export-your-claude-data) in a browser | Request an export while you have access. |

Notice the `~` at the start of `~/.gemini/tmp/`. That folder is inside your home folder. Linux's `/tmp/` is a separate folder.

Whichever tool you use, try to find a question and the reply in your copy.

## How can I back up and restore my AI chats on Linux? {#make-a-copy}

This example saves the chat folders you choose. My full backup also included settings and project instructions.

**Close the apps first.** A database can change while you're copying it. If an app has to stay open, use a [backup method SQLite supports](https://www.sqlite.org/backup.html).

Chats can include private code and command output. Use a private folder outside the folders you're copying. Leave room for the archive and the restored files.

### 1. Choose what goes in

On Debian, you can install the tools with `sudo apt install tar zstd gnupg`. Open Bash in your private folder and run this line once.

```bash
folders=()
```

That creates an empty list called `folders`. Bash calls this list an array. Each `+=` adds one folder to it.

In the same terminal, run only the lines you need. **If you only want your Claude Code chats, run the first line of the next code block.**

```bash
folders+=(.claude/projects)
folders+=(.gemini/antigravity/conversations)
folders+=(.gemini/antigravity-cli/conversations)
folders+=(.gemini/antigravity-ide/conversations)
folders+=(.gemini/antigravity/brain)
folders+=(.gemini/antigravity-cli/brain)
folders+=(.gemini/antigravity-ide/brain)
```

For Antigravity, choose both `conversations` and `brain` if available. Check what else is in `brain` first. You're copying that whole folder.

{{< accordion >}}
{{< accordionItem title="Can I put all the folders in one list?" >}}

Yes. You can use this block instead of adding the folders one at a time. **Running it replaces your current list.** It leaves the files on your computer untouched.

Before you run it, remove any lines for folders you don't have or don't want to back up.

```bash
folders=(
  .claude/projects
  .gemini/antigravity/conversations
  .gemini/antigravity-cli/conversations
  .gemini/antigravity-ide/conversations
  .gemini/antigravity/brain
  .gemini/antigravity-cli/brain
  .gemini/antigravity-ide/brain
)
```

To see what you selected, run this in the same terminal.

```bash
printf '%s\n' "${folders[@]}"
```

Bash prints one path per line. If you kept all seven folders, you should see seven lines.

{{< /accordionItem >}}
{{< /accordion >}}

If you also want Claude's input history, run `folders+=(.claude/history.jsonl)` after you choose your folders.

### 2. Make the encrypted backup

The script below makes a private copy of the files you chose in step 1. It packs them into one archive and compresses it. Then [GPG](https://manpages.debian.org/trixie/gpg/gpg.1.en.html) encrypts the archive on your computer with a password you choose. Your AI account isn't involved.

When GPG asks for a password, choose a long, unique one for this backup. Save it separately, for example in a password manager.

**If you lose the backup password, signing in to your AI account won't unlock the backup.**

If you made a list in step 1, **run the whole script below in the same terminal**, including the parentheses. If you prefer to type the paths yourself, skip the script and expand "Can I use the backup command on its own?" below.

```bash
(
  set -euo pipefail
  umask 077
  if (( ${#folders[@]} == 0 )); then
    echo 'Choose at least one item first.' >&2
    exit 1
  fi
  for item in "${folders[@]}"; do
    if [[ ! -e "$HOME/$item" || -L "$HOME/$item" ]]; then
      printf 'Check this path: %s\n' "$item" >&2
      exit 1
    fi
  done
  out=$(mktemp -d ./chat-backup.XXXXXXXX)
  tar -C "$HOME" -cf - "${folders[@]}" |
    zstd -q -3 |
    gpg --symmetric --no-symkey-cache --compress-algo none \
      -o "$out/chats.tar.zst.gpg"
  printf 'Backup saved in %s\n' "$out"
)
```

The script stops if your list is empty or a selected path is missing or is itself a symbolic link. Links inside folders stay links. Save their targets separately if they're outside your selection.

`mktemp` makes a fresh output folder each time. Here's how to read the filename `chats.tar.zst.gpg`.

| Part | What happened to my files? |
|---|---|
| `.tar` | `tar` packed the selected files together, starting in my home folder. |
| `.zst` | Zstandard compressed the result. |
| `.gpg` | GPG encrypted it with my backup password. |

Each pipe, `|`, passes data to the next program. Wait for `Backup saved in` and the folder name. If the command stops with an error, a partly written file can still be there.

{{< accordion >}}
{{< accordionItem title="Can I use the backup command on its own?" >}}

Yes. If you already ran the script, go straight to step 3. Otherwise, open Bash in a private folder outside the folders you're backing up. You don't need the `folders` array for this version.

Here's the syntax. Replace `SOURCE_PATH` and `OUTPUT_FILE`. Leave `$HOME` as it is. The `--` tells `tar` that the paths come next.

```text
tar -C "$HOME" -cf - -- \
  "SOURCE_PATH" |
  zstd -q -3 |
  gpg --symmetric \
    --no-symkey-cache \
    --compress-algo none \
    -o "OUTPUT_FILE"
```

| Replace | With |
|---|---|
| `SOURCE_PATH` | A file or folder relative to your home folder. For `~/.claude/projects`, use `.claude/projects`. |
| `OUTPUT_FILE` | A new filename such as `chats.tar.zst.gpg`. GPG saves it in the folder where you run the command. |

This example backs up Claude Code chats and your input history. For chats alone, remove only `".claude/history.jsonl"` and keep the pipe `|` after it. Keep the quotes around each path, especially if it contains spaces.

The short command skips the script's checks. Make sure the paths exist and choose an unused output filename.

```bash
set -o pipefail
tar -C "$HOME" -cf - -- \
  ".claude/projects" \
  ".claude/history.jsonl" |
  zstd -q -3 |
  gpg --symmetric \
    --no-symkey-cache \
    --compress-algo none \
    -o "chats.tar.zst.gpg" &&
  printf 'Backup saved in %s\n' \
    "$PWD"
```

`set -o pipefail` lets Bash catch an error in any part of the command. The `&&` runs `printf` only if the backup succeeded. If you see an error, the output file may be incomplete.

{{< /accordionItem >}}
{{< /accordion >}}

{{< accordion >}}
{{< accordionItem title="What do the other options do?" >}}

| Part | Why it's there |
|---|---|
| `( ... )` | Keeps these shell settings inside the example. |
| `set -euo pipefail` | Stops this block on an error, including a failed command in a pipe, and catches unset variables. |
| `umask 077` | Restricts access to the files and folders this example creates. |
| `tar -C "$HOME" -cf -` | Starts in my home folder and writes the archive into the pipe. |
| `zstd -q -3` | Uses compression level 3 and prints fewer messages. |
| `--symmetric` | Uses the backup password for encryption and decryption. |
| `--no-symkey-cache` | Tells GPG to skip its password cache for this operation. |
| `--compress-algo none` | Skips a second compression step inside GPG. |
| `-o` | Names the file GPG writes. |

{{< /accordionItem >}}
{{< /accordion >}}

### 3. Open the copy

**If you used the script**, replace `chat-backup.ABC12345` with the folder name printed after `Backup saved in` and run this in the same terminal.

```bash
cd ./chat-backup.ABC12345
```

**If you used the standalone command**, skip the `cd` line. You're already in the folder with the backup. If you chose a different filename, replace `chats.tar.zst.gpg` in the block below. Put quotes around the filename if it contains spaces.

Run the next block and enter your backup password. **Anyone with access to the extracted files can read them.** Keep the folder private.

```bash
(
  set -euo pipefail
  umask 077
  dest=$(mktemp -d ./restored-chats.XXXXXXXX)
  gpg --no-symkey-cache --decrypt chats.tar.zst.gpg |
    zstd -dq | tar -xf - -C "$dest"
  printf 'Restored files: %s\n' "$dest"
)
```

GPG unlocks the archive, Zstandard decompresses it and `tar` extracts the files.

To see your restored files, open the folder printed after `Restored files:` in your file manager. Turn on hidden files to see `.claude` or `.gemini`.

| Where to find Claude Code chats | Inside the restored folder |
|---|---|
| Your copy from this example | `.claude/projects/` |
| My full backup | `data/.claude/projects/` |

My restore guide created that extra `data` folder.

Keep a second copy of the encrypted archive on another drive. You can [try the whole process with two sample files](/blog/linux-backups-zstd-gpg-par2/) before using your chats.

## How did I check whether my backup worked? {#one-file-didnt-match}

I could open all three backups. But had every file come back exactly as it was?

I restored each backup into a separate empty folder and compared the files with the originals. **One file didn't match.**

| Backup from December 26 | Files that matched the originals |
|---|---:|
| Claude Code portable | 351 out of 351 |
| Claude Code full | 4,149 out of 4,149 |
| Antigravity and Gemini | 38,764 out of 38,765 |

How did I compare the contents of so many files?

Think of a SHA-256 checksum as a fingerprint for a file. The [`sha256sum` command](https://manpages.debian.org/trixie/coreutils/sha256sum.1.en.html) prints that fingerprint as a string of 64 characters, followed by the filename.

For each original file and its restored copy, I compared **all 64 characters of the SHA-256 checksum**.

An empty folder has no file to check, so I compared folder names too. For each symbolic link I checked where it pointed.

{{< accordion >}}
{{< accordionItem title="What happens to the checksum if I change one letter?" >}}

Try changing `Hello` to `Hallo`. Each `printf` sends five letters to `sha256sum` without adding a line break. You can run these commands in any folder. They don't create any files.

```bash
printf 'Hello' |
  sha256sum | cut -c1-12
printf 'Hallo' |
  sha256sum | cut -c1-12
```

```text
185f8db32271
753692ec36ad
```

Both words take five bytes, but their checksums differ. I used `cut -c1-12` here to show only the first 12 characters. Remove `| cut -c1-12` from each line to see all 64.

{{< /accordionItem >}}
{{< /accordion >}}

### Why did one Antigravity log file differ? {#why-did-one-file-differ}

Every file in both Claude Code backups matched. The one mismatch was in a log where Antigravity recorded what it was doing.

The restored log was smaller than the one on my machine. Had I lost part of the file?

First I checked the size of each file. You can do the same with two logs. Open a terminal in the folder containing them and replace `restored.log` and `live.log` with your filenames.

```bash
wc -c < restored.log
wc -c < live.log
```

`wc -c` counts bytes. My restored log had 27,327 bytes and the live log had 35,526. I subtracted the smaller number from the larger one.

**35,526 - 27,327 = 8,199 extra bytes**

That told me how much bigger the live log was. But had anything changed in the part I backed up?

If the app had only added lines at the end, the first 27,327 bytes of the live log would still match the entire restored log.

{{< figure src="media/log-comparison.svg" alt="The restored log contains 27,327 bytes. The live log has the same 27,327 bytes followed by 8,199 extra bytes, for a total of 35,526." >}}

To check the contents, I compared two checksums. One covered the whole restored log. The other covered only the first 27,327 bytes of the live log.

```bash
set -o pipefail
bytes=$(wc -c < restored.log)
sha256sum restored.log
head -c "$bytes" live.log | sha256sum
```

**I didn't create a separate file for the extra 8,199 bytes.** The `head` command sent the first 27,327 bytes straight to `sha256sum` through the pipe. The extra bytes stayed in `live.log`. Neither file changed.

Here's the output for two sample logs. Both start with a line that says `App started`. Only `live.log` has a second line that says `App stopped`.

```text
602c4066b736df19e0dafd5af8d242ea699d9dc1769c70bf78d2dc1508755623  restored.log
602c4066b736df19e0dafd5af8d242ea699d9dc1769c70bf78d2dc1508755623  -
```

Compare the first column on both lines. All 64 characters match. The first line ends with `restored.log` because `sha256sum` read that file directly. The second ends with `-` because it read the first part of `live.log` through the pipe.

The checksums matched for my backup too. The live log contained the entire restored log followed by 8,199 more bytes. The comparison couldn't tell me when the app wrote them.

{{< accordion >}}
{{< accordionItem title="How did I compare only the first part of the live log?" >}}

| Command | What it does |
|---|---|
| `set -o pipefail` | Makes Bash report a failure if `head` fails, even if `sha256sum` finishes successfully. |
| `bytes=$(wc -c < restored.log)` | Counts the bytes in the restored log and saves the number in a variable called `bytes`. |
| `sha256sum restored.log` | Calculates the checksum of the whole restored log. |
| `head -c "$bytes" live.log` | Reads that many bytes from the start of the live log. In my case, that was 27,327 bytes. |
| `\| sha256sum` | Passes those bytes to `sha256sum` to calculate the second checksum. |

The `<` sends the contents of `restored.log` to `wc -c`. On its own, `wc -c < restored.log` prints the byte count in the terminal.

What happens when I put that command inside `$(...)`?

```bash
bytes=$(wc -c < restored.log)
echo "$bytes"
```

The first line saves the number in `bytes` without printing it. The second line shows what Bash saved. For my restored log, the output was

```text
27327
```

With that value in `bytes`, these two commands read exactly the same part of `live.log`.

```bash
head -c "$bytes" live.log
head -c 27327 live.log
```

You don't need to run both. On their own, they print the log contents in your terminal. In the check above, the pipe sends those bytes to `sha256sum` instead.

Your restored log may be a different size. That's why I used `"$bytes"` in the command.

{{< /accordionItem >}}
{{< /accordion >}}

### Did the Antigravity databases pass SQLite's checks? {#what-if-the-original-was-already-damaged}

All 37 restored Antigravity databases matched their originals. But what if one of the originals was already damaged?

I could make a perfect copy of a damaged database. Both checksums would still match.

So I ran [SQLite's built-in integrity check](https://www.sqlite.org/pragma.html#pragma_integrity_check) on each restored database. **All 37 returned `ok`.**

SQLite found no problems with the structure of those databases. I haven't tried opening the restored chats in Antigravity itself.

{{< accordion >}}
{{< accordionItem title="How can I check a SQLite database?" >}}

On Debian or Ubuntu, install the SQLite command-line tool if you need it.

```bash
sudo apt install sqlite3
```

Open a terminal in the folder with your restored database. Replace `conversation.db` with the name of the file you want to check.

```bash
sqlite3 -readonly conversation.db "PRAGMA integrity_check;"
```

| Part | What it does |
|---|---|
| `sqlite3` | Starts the SQLite command-line tool. |
| `-readonly` | Opens the database for reading only. |
| `conversation.db` | Tells SQLite which file to open. |
| `PRAGMA integrity_check;` | Asks SQLite to look for problems inside the database, such as missing pages or damaged records. |

If SQLite finds no problems, it prints `ok`.

{{< /accordionItem >}}
{{< /accordion >}}

## How would I find a chat a year later? {#how-would-i-find-a-chat-a-year-later}

To find the reply about the Kubernetes error, I went back to my full Claude Code backup. I could search those chats directly because Claude Code had saved them as text files.

I remembered `no such host`. I couldn't have told you the filename.

If you followed the backup and restore steps above, open a terminal in the folder containing your encrypted archive. In the command below, replace `restored-chats.ABC12345` with the folder name printed after `Restored files:`.

```bash
cd ./restored-chats.ABC12345 &&
  cd .claude/projects
```

To search the original files on your machine instead, run `cd ~/.claude/projects`.

My 70 main chat files ended in `.jsonl`, short for JSON Lines. Each line holds one record, such as a question, reply or command output.

Replace the words in single quotes with part of an error you remember.

```bash
set -o pipefail
LC_ALL=C grep -ilF -- \
  'no such host' */*.jsonl |
  wc -l
```

The search found **32 files**. Could I narrow it down without opening all 32?

I remembered two words from Claude's explanation. The DNS server my machine used had kept an earlier answer saying the cluster's name didn't exist. Keeping that answer for a while is called **negative caching**.

What if I searched for those two words instead?

```bash
set -o pipefail
LC_ALL=C grep -ilF -- \
  'negative caching' */*.jsonl |
  wc -l
```

I used `*/*.jsonl` again, so `grep` searched **all 70 files**, including the ones that didn't match the first time.

**Nine files** matched. I left out `| wc -l` to see their names.

```bash
LC_ALL=C grep -ilF -- \
  'negative caching' */*.jsonl
```

To read one of the matching files, replace `project/chat.jsonl` with a filename from your results.

```bash
less -i -- 'project/chat.jsonl'
```

In `less`, type `/negative caching` and press Enter. Press `n` for the next match and `q` to quit.

{{< accordion >}}
{{< accordionItem title="How do I count the matching files?" >}}

| Part | What it does |
|---|---|
| `set -o pipefail` | Lets Bash report a failed search even if `wc` succeeds. |
| Pipe (`\|`) | Sends the list of filenames from `grep` to `wc`. |
| `wc -l` | Counts the filenames printed by `grep`, one per line. |

{{< /accordionItem >}}
{{< /accordion >}}

### How did I get from nine files to one reply?

All nine files contained both `no such host` and `negative caching`. Did that mean Claude had explained the error in all nine chats?

Imagine I asked Claude to check a blog title. Here's a made-up conversation.

**Me**

> Would "How negative caching caused a no such host error" work as a blog title?

**Claude**

> Which DNS server answered?

Both phrases are in my question. Claude's reply contains neither. Yet both searches would find this file.

How could I search only what Claude had written?

Each message in my `.jsonl` files had a `type` field. Inside Claude's replies, each part had its own `type` too.

| What I looked for | What it told me |
|---|---|
| `"type":"user"` | I sent this message. |
| `"type":"assistant"` | Claude sent this message. |
| `"type":"text"` | This part of Claude's reply was text. |

{{< accordion >}}
{{< accordionItem title="What would those two messages look like in a JSONL file?" >}}

Here's a simplified version of the same conversation. Each line holds one message.

```text
{"type":"user","message":{"content":"Would \"How negative caching caused a no such host error\" work as a blog title?"}}
{"type":"assistant","message":{"content":[{"type":"text","text":"Which DNS server answered?"}]}}
```

Look at the second line. The first `type` tells you who replied. The second tells you that this part of the reply is text.

{{< /accordionItem >}}
{{< /accordion >}}

I used Python to read **all 70 main chat files** again. The script didn't need the list of nine filenames from `grep`.

1. It kept only messages from Claude.
2. In each message, it looked at the blocks marked `"type":"text"`.
3. It printed only the blocks that contained both phrases.

**One reply matched.** Claude was describing a diagram for my DNS blog. A DNS resolver looks up the network address for a name. Here's how Claude described what the resolver did.

> the resolver gets "no such name yet" and keeps that "no"

I found the explanation. The search couldn't tell me whether I still had the original troubleshooting chat.

**What if you remember only the error?** You can search for `no such host` on its own. The Python example below shows which line to change.

{{< accordion >}}
{{< accordionItem title="How did I use Python to search only Claude's replies?" >}}

Run this in the same `.claude/projects/` folder you searched with `grep`. You'll need Python 3. The script prints the filename, line number and matching text, which may include private details.

Use lowercase for your search terms. To search for just the error, replace the `phrases` line in the script with this one before you run it.

```python
phrases = ("no such host",)
```

Keep the comma. It tells Python that you're giving it a collection with one phrase. Without the comma, the script would check for each character separately. A reply could pass that check without ever saying `no such host`.

Here's the full script for both phrases.

```bash
python3 - <<'PY'
import json
from pathlib import Path

phrases = ("no such host", "negative caching")

def find_replies(lines):
    for number, line in enumerate(lines, start=1):
        record = json.loads(line)
        if record.get("type") != "assistant":
            continue
        for part in record["message"]["content"]:
            if part.get("type") != "text":
                continue
            text = part["text"]
            if all(p in text.lower() for p in phrases):
                yield number, text

for path in Path(".").glob("*/*.jsonl"):
    with path.open(encoding="utf-8") as lines:
        for number, text in find_replies(lines):
            print(f"{path}, line {number}")
            print(text)
PY
```

This script expects the format I found in my Claude Code files. It can miss a reply if the two phrases appear in separate blocks of text.

{{< /accordionItem >}}
{{< /accordion >}}

### Why did waiting work?

When I [set up the cluster on AWS](/blog/eks-endpoint-no-such-host/), Google and Cloudflare both returned the same two IP addresses. My DNS server still said the cluster's name didn't exist.

Remember negative caching? My DNS server had looked up the name too early and saved that first answer. By the time I tried again, the answer had expired. My DNS server looked up the name again and got both addresses.

**Four minutes was the gap between my two checks.** The answer might have changed earlier.

If this happens again, I know to check whether another DNS server already has the address. A note saying "wait four minutes" wouldn't have told me that.

I found that explanation in my backup without opening Claude Code or signing in to my account.

If I take that break, I know where to start when I come back. I left the commands in `RESTORE.md` beside the backups. I'll restore the full Claude copy and search for whatever part of the error I remember.

I can decide later whether I need another subscription.
