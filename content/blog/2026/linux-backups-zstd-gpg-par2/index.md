---
title: "How I compressed, encrypted and repaired my backups on Linux"
images: ["social-fallback.webp"]
date: 2026-12-29T21:31:50+05:30
draft: false
description: "Compare gzip and Zstandard, encrypt an archive with GPG, damage a test copy and use PAR2 to repair it. Try the full restore with two sample files."
summary: "My backup went from 828 MiB to 375 MiB. Then I deleted two files and damaged four more in a test folder. Could I get all six back?"
tags: ["linux", "backups", "zstd", "gnupg", "par2"]
categories: ["Tutorials"]
slug: "linux-backups-zstd-gpg-par2"
---

{{< lead >}}
I knew how to put a password on a ZIP file. Could I do the same with the backups of my AI chats?
{{< /lead >}}

I had been calling my two [Claude Code backups](/blog/ai-chat-backups-linux/) ZIP files. When I looked at their names, both ended in `.tar.gz`. I could open either one without a password. Anyone with a copy of the full backup could read my chats.

My AI assistant suggested trying Zstandard and GPG. I decided to give them a go. When I backed up Antigravity and Gemini, I ended up with this file.

```text
antigravity-gemini-full-2026-12-26.tar.zst.gpg
```

How would I open that a year later? And what if I still had the password but part of the file was damaged?

That second question led me to PAR2. It can save extra data while the files are intact and use it later to repair damage. I made copies of six files, deleted two of the copies and damaged the other four.

If you want to follow along, [start with two sample files](#try-it-with-two-files). The script creates everything you need.

You can also go straight to the question that brought you here.

- [Why was one backup less than half the size of the other?](#compare-compression)
- [How much damage could I repair?](#what-if-the-backup-gets-damaged)
- [How do I open the repaired archive myself?](#want-to-repeat-the-restore-yourself)

## How do I open a .tar.zst.gpg file?

I had seen GPG before when using APT to install software on Linux. I had imported a public key so [APT could check that the software list came from a source I trusted](https://manpages.debian.org/trixie/apt/apt-secure.8.en.html). I didn't know I could use GPG to protect my own files with a password.

The filename made more sense once I took it apart.

| Part of the name | What happened to my files |
|---|---|
| [`.tar`](https://manpages.debian.org/trixie/tar/tar.1.en.html) | I put all my files and folders together in one file. |
| [`.zst`](https://manpages.debian.org/trixie/zstd/zstd.1.en.html) | Zstandard made that file smaller. In my old backups, gzip did this part. That's where `.gz` came from. |
| [`.gpg`](https://www.gnupg.org/documentation/manuals/gnupg/Operational-GPG-Commands.html) | GPG encrypted the compressed file. I needed a password to read it again. |

**Do you have to use the same tools I did?**

No. I could have made a password-protected ZIP or RAR file. I could also have kept gzip and used GPG to protect the backup with a password. The filename would then end in `.tar.gz.gpg`.

To open my `.tar.zst.gpg` file, I read the name from right to left. GPG decrypts the archive, Zstandard decompresses it and tar gives me back my files.

**Do I need both a password and a key?**

I needed one password to open each archive. GPG calls it a *passphrase*. I could type it myself or [have GPG read it from a file](https://www.gnupg.org/documentation/manuals/gnupg/GPG-Esoteric-Options.html).

I kept calling mine a key file because its name ended in `.key`. **It held the password itself.** GPG used that password to make the encryption key. There was no second secret to save.

Anyone who had the encrypted backup and its password file could read my chats. That's why I kept them separate.

## How did my backup shrink from 828 MiB to 375 MiB? {#compare-compression}

When I backed up Claude Code again, the full backup had 19 more files and took less than half the space. Was that because of Zstandard? Did GPG help too?

I couldn't tell by comparing the two backups. The files had changed.

### Same files, two ways to compress them

I took the full backup from December 26 and compressed the same tar data twice. First I used gzip. Then I used Zstandard. The last row shows what happened when I encrypted the Zstandard copy.

| What I measured | Size |
|---|---:|
| The original tar data | 1,419.66 MiB |
| With gzip at level 6 | 828.23 MiB |
| With Zstandard at level 3 | 375.05 MiB |
| With Zstandard and then GPG | 375.22 MiB |

One MiB is 1,048,576 bytes.

GPG added 0.17 MiB. The saving came from Zstandard. Even after encryption, this backup was **54.7% smaller** than the gzip version.

### What if the files contain mostly random data?

**Repeated text often compresses well. Random data usually doesn't.**

Would Zstandard still save me that much space?

I made two files for this test. One was a short note that said `I want my notes back.` The other held 4 MiB of random data. I used the same idea for the [repair exercise](#try-it-with-two-files) later in this post.

To try it yourself, open Bash in a new, empty folder. You will need `tar`, `openssl`, `gzip` and `zstd`.

```bash
mkdir original
printf 'I want my notes back.\n' > original/notes.txt
openssl rand -out original/data.bin 4194304
tar -cf sample.tar original
```

`printf` writes the note to `notes.txt`. OpenSSL fills `data.bin` with 4,194,304 random bytes. That gives us 4 MiB. The last command packs the whole `original` folder into one file called `sample.tar`.

Now run these commands in the same folder. Each tool compresses the same archive and passes the result through the pipe `|` to `wc -c`, which counts the bytes. Neither command saves a compressed copy.

```bash
set -o pipefail
gzip -6 -n -c sample.tar | wc -c
zstd -q -3 -c sample.tar | wc -c
```

Here is what I got on one run.

```text
4195321
4195570
```

The first number is the size in bytes with gzip. The second is the size with Zstandard. This time **gzip was smaller by 249 bytes**. Neither tool saved much space because almost all the data was random.

OpenSSL generates new data each time, so your numbers may differ. To compare the two tools on your own tar file, replace `sample.tar` in the last two commands with its name.

{{< accordion >}}
{{< accordionItem title="What do the compression commands do?" >}}

| Command or option | What it does |
|---|---|
| `tar -cf sample.tar original` | `-c` creates the archive. `-f` gives tar the name of the file to write. `original` is the folder to include. |
| `set -o pipefail` | Makes Bash report a failure if the compressor fails, even if `wc` finishes successfully. |
| `gzip -6` | Runs gzip at compression level 6. |
| `-n` | Leaves the original filename and timestamp out of the gzip output. |
| `-c` in gzip and zstd | Sends the compressed data through the pipe and leaves `sample.tar` unchanged. |
| `zstd -q` | Hides routine messages and warnings. Errors still appear. |
| `-3` | Sets Zstandard's compression level to 3. |
| `wc -c` | Counts the bytes it receives and prints the total. |

{{< /accordionItem >}}
{{< /accordion >}}

## Did I get the same files back?

Compressing the same data twice explained the difference in size. But had I included everything I meant to save?

I had three backups to check. Two held my Claude Code files, one portable copy and one full copy. The third backup held my Antigravity and Gemini files.

I decrypted each archive and extracted it into its own empty folder. I checked the filenames, the empty folders and where the symbolic links pointed. Then I compared the contents of each file with the original using a SHA-256 checksum.

Think of a checksum as a fingerprint. Change one letter in a file and you can see the difference. Each file here contains only the word shown, with no spaces or line breaks.

| File contents | First 12 characters of the checksum |
|---|---|
| `Hello` | `185f8db32271` |
| `Hallo` | `753692ec36ad` |

The two files are the same size. The checksums tell me the contents changed. For the actual comparison, I used all 64 characters.

One log file had grown by 8,199 bytes. I [checked the part that existed when I made the backup](/blog/ai-chat-backups-linux/#one-file-didnt-match) and every byte matched.

### My backup was encrypted. What about the file list?

A year from now, I might no longer have the originals to compare against. I asked my AI assistant to save a list of the files, their sizes and their checksums.

Then I realised I could read those lists without entering a password.

Here are two made-up examples of what someone might see.

```text
projects/cedar-clinic/memory/appointment-reminders.md
projects/cedar-clinic/memory/billing.md
```

Even without opening a chat, you can see the project name and what I might have been working on.

I packed the lists into a separate archive, compressed it and encrypted it. That gave me a fourth file, `verification-2026-12-26.tar.zst.gpg`.

**Which password would I need a year later?**

I generated two passwords specifically for these backups. Neither was a password I used to sign in to an AI service. My restore guide says which password file goes with each archive. I keep the password files separate from the backups.

| Archive | Password I used |
|---|---|
| Claude Code full backup | Password I generated for the Claude backups |
| Claude Code portable backup | Password I generated for the Claude backups |
| Encrypted file lists and checksums | Password I generated for the Claude backups |
| Antigravity and Gemini backup | Password I generated for the Antigravity and Gemini backup |

To open the Antigravity backup, I needed only its own backup password. To check the files against my saved list, I also needed the password for the Claude backups. That was the one I used to encrypt the lists.

## What if the backup gets damaged?

Suppose I come back a year later and the checksum tells me my backup has changed. I still have the password. If part of the file is missing, where do I get those bytes back?

[PAR2](https://manpages.debian.org/trixie/par2/par2.1.en.html) divides a file into pieces called blocks. While the file is still intact, PAR2 uses those blocks to make extra ones called recovery blocks.

Say I split a 6 MiB file into three blocks of 2 MiB each. If I lose the middle block, PAR2 can use the two good blocks and one recovery block to rebuild it. The same recovery block would work if I lost the first block instead.

**What if I lose two blocks at once?** One recovery block can't rebuild both. That's why I still need a separate backup. [See what would happen if I lost my largest archive](#could-i-delete-the-largest-archive-and-get-it-back-too).

I ran PAR2 after encrypting my backups. Anyone who repairs a copy still needs the password to open it. If I lose the password, PAR2 can't get it back for me.

**Did I get all six files back?** Yes. After the repair, every checksum matched. [See what I damaged and how I checked the repair](#how-many-recovery-blocks-did-i-need).

### Which files did I protect?

I had four encrypted archives. The portable Claude copy held my notes and settings. The full copy included the chats too. The third archive held my Antigravity and Gemini backup. The fourth held the file lists and checksums. I also wanted to keep the instructions for restoring everything, `RESTORE.md`, and a small text file called `SHA256SUMS`.

**Why keep a second set of checksums?**

The checksums I encrypted let me check individual files after I restored them. The ones in `SHA256SUMS` let me check the four archives before I opened them.

For example, I could check whether my full Claude backup had changed without entering a password. Anyone reading `SHA256SUMS` could see the four archive names, but none of the filenames inside them.

### Why did I use 2 MiB blocks?

If one byte changes, PAR2 has to rebuild the whole block containing that byte. So how big should each block be?

I tried three sizes. I divided each file's size by the block size and rounded up before adding the six counts. Even a few leftover bytes need their own block.

| Block size | Blocks across six files | Recovery data for one bad block |
|---|---:|---:|
| 1 MiB | 1,404 | 1 MiB |
| 2 MiB | 704 | 2 MiB |
| 4 MiB | 354 | 4 MiB |

{{< accordion >}}
{{< accordionItem title="How did six files take 1,404 blocks at 1 MiB each?" >}}

Take my full Claude backup. It was 375.22 MiB. With 1 MiB blocks, I could fit 375 MiB into 375 blocks. Where would the remaining 0.22 MiB go? It needed one more block. That gave me 376 blocks for this file.

Could I use the space left in that last block for the next file? No. PAR2 starts a new block for each file. Even `SHA256SUMS`, at only 421 bytes, needed its own block.

So I divided each file's size by the block size, **rounded up for each file** and then added the results. I used the exact sizes in bytes for the calculation. The MiB values below are rounded for readability.

| File and size | 1 MiB | 2 MiB | 4 MiB |
|---|---:|---:|---:|
| Antigravity and Gemini backup<br>1,021.90 MiB | 1,022 | 511 | 256 |
| Claude Code full backup<br>375.22 MiB | 376 | 188 | 94 |
| Claude Code portable backup<br>765,915 bytes | 1 | 1 | 1 |
| Encrypted file lists and checksums<br>2.38 MiB | 3 | 2 | 1 |
| `RESTORE.md`<br>3,596 bytes | 1 | 1 | 1 |
| `SHA256SUMS`<br>421 bytes | 1 | 1 | 1 |
| **Total blocks** | **1,404** | **704** | **354** |

Adding the numbers in the 1 MiB column gave me **1,022 + 376 + 1 + 3 + 1 + 1 = 1,404 blocks**.

**Why did doubling the block size give me 704 blocks instead of 702?**

Look at the four smallest files. With 1 MiB blocks, they needed six blocks between them. With 2 MiB blocks, they still needed five. The 2.38 MiB archive went from three blocks to two, and the other three files still needed one each.

{{< /accordionItem >}}
{{< /accordion >}}

With 1 MiB blocks, a small repair takes less recovery data, but PAR2 has more blocks to keep track of. With 4 MiB blocks, even one changed byte costs me 4 MiB of recovery data. I chose 2 MiB as a middle ground.

### How much space did I set aside for repairs?

I had 704 blocks to protect. If I lost 10 of them, I would need 10 good recovery blocks to get them back. The more recovery blocks I kept, the more damage I could repair. But how much space would that take?

I chose about 10% for this experiment. Ten percent of 704 is 70.4. I wanted to split the recovery blocks evenly across four files, so I rounded up to 72.

**How many recovery blocks went into each file?**

72 ÷ 4 = **18 recovery blocks per file**.

If I lost one of those four files, I would lose the 18 blocks it held. That would leave me with **72 − 18 = 54 recovery blocks** in the other three.

| Recovery files lost | Recovery blocks left |
|---|---:|
| None | 72 |
| 1 | 54 |
| 2 | 36 |
| 3 | 18 |
| 4 | 0 |

If I had kept all 72 blocks in one file, losing that file would have left me with none. That's why I split them up.

What if I chose a different percentage? I repeated the calculation for each row below, rounding up to a multiple of four and allowing 2 MiB per block.

| Target | Recovery blocks | Space for the blocks |
|---|---:|---:|
| 5% | 36 | 72 MiB |
| **10%** | **72** | **144 MiB** |
| 20% | 144 | 288 MiB |
| 50% | 352 | 704 MiB |
| 100% | 704 | 1,408 MiB |

**Why stop at 10%?**

I wanted to repair small amounts of damage. With 144 MiB of recovery data, I could rebuild up to 72 blocks if all four recovery files were intact.

Remember the six files I wanted to protect? The four encrypted archives, the restore guide and the checksum file together took about 1,400 MiB.

Now look at the last row. At 100% recovery, PAR2 would create 1,408 MiB of recovery data. That would take slightly more space than a second copy of all six original files.

But if the drive fails, I lose everything on it, including the recovery files.

**For files I can't replace, I would keep another copy on a different drive first.** I would store that drive in a different location and keep a spare copy of my password files somewhere secure, separate from the backups.

There is no fixed percentage that works for everyone. It depends on how important your files are, how difficult they would be to replace and how much storage you can spare.

### How did I create the recovery files?

I copied the six files into a test folder. I planned to damage the copy of `SHA256SUMS` too, so I saved a checksum for each of the six files outside that folder. That gave me a way to check the repairs afterwards.

I opened a terminal in the test folder and ran these commands while all six copies were still intact.

```bash
mkdir recovery
par2 create -B"$PWD" \
  -s2097152 -c72 -u -n4 \
  recovery/backup.par2 \
  *.tar.zst.gpg RESTORE.md SHA256SUMS
```

{{< accordion >}}
{{< accordionItem title="What do the PAR2 options mean?" >}}

| Command or option | What it does and why I used it |
|---|---|
| `mkdir recovery` | Creates a folder to keep the recovery files together. |
| `par2 create` | Creates the files PAR2 will need to check and repair my copies. |
| `-B"$PWD"` | Sets the folder containing my six files. Bash replaces `$PWD` with the path of the current folder. |
| `-s2097152` | Sets the block size in bytes. I chose 2 MiB, which is 2,097,152 bytes. |
| `-c72` | Creates 72 recovery blocks in total, about 10% of my 704 data blocks. |
| `-u` | Makes the recovery files equal in size so each holds the same number of blocks. |
| `-n4` | Splits the recovery blocks across four files. Losing one still leaves me three. |
| `recovery/backup.par2` | Names the index file and tells PAR2 where to save the recovery files. |
| `*.tar.zst.gpg` | Bash replaces this pattern with the names of all four encrypted archives in my test folder. |
| `RESTORE.md SHA256SUMS` | Includes the restore guide and the checksums for the four archives. |

For more examples, see the [PAR2 manual](https://manpages.debian.org/trixie/par2/par2.1.en.html) or run `man par2` in your terminal.

{{< /accordionItem >}}
{{< /accordion >}}

I used `-n4` in the command above to ask for four recovery files. So why did PAR2 create five `.par2` files?

```text
backup.par2
backup.vol00+18.par2
backup.vol18+18.par2
backup.vol36+18.par2
backup.vol54+18.par2
```

The small `backup.par2` file is the index. It tells PAR2 how to check my six files. It holds no recovery blocks. The `+18` in each of the other four names tells me that file holds 18 recovery blocks.

At 2 MiB each, the 72 recovery blocks took 144 MiB. With the index and the information PAR2 stores alongside the blocks, the five files took **144.32 MiB** altogether.

### What happens if I lose the index file?

Could I still use the four recovery files without `backup.par2`? And what could I do if the index was the only file I had left?

I tested this separately with a dummy file. I deliberately damaged 11 blocks, fewer than the 18 in one recovery file. Each time I started with the same damage and changed only which `.par2` files PAR2 could use.

| Files available | Damage detected? | File repaired? |
|---|---|---|
| Index and all four recovery files | Yes | Yes |
| Index alone | Yes | No |
| All four recovery files without the index | Yes | Yes |
| One recovery file without the index | Yes | Yes |

**The index alone could tell me what was wrong.** To fix the damage, I needed recovery blocks.

The recovery files also contained the information PAR2 needed to check my dummy file. Even one recovery file worked on its own because it held 18 blocks and I needed only 11.

{{< accordion >}}
{{< accordionItem title="How did I check and repair the file without the index?" >}}

I used smaller blocks of 4 KiB to keep this test quick. I kept the same counts as before, with 704 data blocks and 72 recovery blocks split across four files.

I put a fresh copy of the damaged dummy file in a separate test folder for each run. For the tests without the index, I gave PAR2 the name of one of the recovery files instead.

```bash
par2 verify -B"$PWD" recovery/backup.vol00+18.par2
par2 repair -B"$PWD" recovery/backup.vol00+18.par2
```

The first command checked the file. The second repaired it. I compared each successful repair in the table with the original dummy file. All three matched byte for byte.

I tried one more test with only that one recovery file. This time I damaged 19 blocks. PAR2 could still see the damage, but its 18 recovery blocks fell one short.

{{< /accordionItem >}}
{{< /accordion >}}

Now I wanted to see what PAR2 could do with the six test copies of my backup files.

### How did I damage a file without deleting it?

Remember when I changed `Hello` to `Hallo`? I changed one byte and the file stayed the same size.

I could change a letter in a text editor. For the two large encrypted archives, I wanted to choose exactly which bytes to change. Python let me go straight to those places in each test copy.

I picked one byte from the first block, one from the tenth and one from the last. Each byte is made up of eight bits. Each bit is either a 0 or a 1.

Here is what happens if I start with a byte whose value is zero and change the last bit.

| | Eight bits | Decimal value |
|---|---|---:|
| Before | `00000000` | 0 |
| After | `00000001` | 1 |

Only the last bit changed. In each test copy, I flipped that bit in each of the three bytes. If it was 0, I changed it to 1. If it was 1, I changed it to 0. Then I wrote each byte back in the same place.

Why spread them out? If I changed three bytes in the same block, PAR2 would need to rebuild only one block. I wanted it to rebuild three.

{{< accordion >}}
{{< accordionItem title="Try changing three bytes with Python" >}}

**You don't need to supply any files.** The script creates a new temporary folder each time you run it. It writes two sample files there and leaves your existing files alone.

Each file contains 12 blocks of 2 MiB. You will need about 48 MiB of free space for the two files.

If you have Python 3, paste the whole block into a Linux terminal.

```bash
python3 - <<'PY'
from hashlib import sha256
from pathlib import Path
from tempfile import mkdtemp

folder = Path(mkdtemp(prefix="byte-demo-"))
print("Demo folder:", folder)

block = 2 * 1024 * 1024
data = bytearray(12 * block)
original = folder / "original.bin"
damaged = folder / "damaged.bin"
original.write_bytes(data)

positions = (5000, 9 * block + 300, len(data) - 25)
for pos in positions:
    before = data[pos]
    data[pos] ^= 1
    n = pos // block + 1
    print(f"Block {n}:", before, "->", data[pos])

damaged.write_bytes(data)
for file in (original, damaged):
    print(file.name, file.stat().st_size, "bytes")
    print(sha256(file.read_bytes()).hexdigest())
PY
```

The first line of output tells you where to find the files. Python saves 24 MiB of zeros as `original.bin`. It then changes three bytes in memory and saves the result as `damaged.bin`.

I could have picked other positions. What mattered was that each change landed in a different block. Python starts counting at zero.

| Position in the code | Where the byte is |
|---|---|
| `5000` | Block 1, 5,000 bytes from the start. |
| `9 * block + 300` | Block 10. Skip nine whole blocks, then move another 300 bytes. |
| `len(data) - 25` | Block 12, 25 bytes from the end of the sample. |

The line `data[pos] ^= 1` flips the last bit of the byte at each position. Here is what the script prints for those three changes.

```text
Block 1: 0 -> 1
Block 10: 0 -> 1
Block 12: 0 -> 1
```

Block 12 is the last block in this example. In my two large backups, the last blocks were 188 and 511.

Look at the sizes and checksums printed below those lines. Both files are 25,165,824 bytes long, but their SHA-256 checksums differ. How can you check that only three bytes changed?

Open a terminal in the folder shown after `Demo folder:` and run this command. The `-l` is a lowercase L. It tells `cmp` to list every byte that differs.

```bash
cmp -l original.bin damaged.bin
```

```text
    5001   0   1
18874669   0   1
25165800   0   1
```

Each line shows the byte number and the two values. `cmp` prints those values in octal (base eight). Zero and one look the same in octal and decimal. Why does the first line say 5,001 when I wrote 5,000? `cmp` counts from one. Python counts from zero.

When you finish, you can delete the `byte-demo-` folder the script printed. The repair exercise later in this post creates its own files.

{{< /accordionItem >}}
{{< /accordion >}}

### How many recovery blocks did I need?

Could PAR2 bring back two missing files and repair four damaged ones in the same run? I tried this on copies of my six backup files. Each block was 2 MiB.

| File | What I did | Blocks to rebuild |
|---|---|---:|
| Claude Code portable backup | Deleted the file | 1 |
| Encrypted file lists and checksums | Deleted the file | 2 |
| Claude Code full backup | Changed one byte in each of blocks 1, 10 and 188 | 3 |
| Antigravity and Gemini backup | Changed one byte in each of blocks 1, 10 and 511 | 3 |
| `RESTORE.md` | Changed one byte | 1 |
| `SHA256SUMS` | Changed one byte | 1 |
| **Total** | | **11** |

The two missing files cost me **1 + 2 = 3 blocks**. The six changed bytes in the large archives cost twice as much, **3 + 3 = 6 blocks**. Each text file needed one block.

That gave me **3 + 6 + 2 = 11 blocks** to rebuild.

Would PAR2 agree with my count?

Remember the small index file, `backup.par2`? I gave PAR2 its name so it could check my six test copies. PAR2 found the four matching recovery files in the same folder on its own. I only had to type one filename.

```bash
par2 verify -B"$PWD" recovery/backup.par2
```

```text
...
Repair is required.
2 file(s) are missing.
4 file(s) exist but are damaged.
You have 693 out of 704 data blocks available.
You have 72 recovery blocks available.
Repair is possible.
You have an excess of 61 recovery blocks.
11 recovery blocks will be used to repair.
```

PAR2 found 693 good blocks out of 704. That left **704 − 693 = 11 blocks** to rebuild, exactly what I had counted. PAR2 also reported 61 extra recovery blocks.

I ran the repair.

```bash
par2 repair -B"$PWD" recovery/backup.par2
```

All six files matched the checksums I had saved separately. Even the file containing the checksums came back correctly.

{{< accordion >}}
{{< accordionItem title="What do the PAR2 verification and repair commands do?" >}}

I ran both commands from the test folder containing my six files. The five `.par2` files were in the `recovery` folder inside it.

| Part | What it does |
|---|---|
| `par2 verify` | Checks which files are missing or damaged and whether PAR2 can repair them. It leaves the files alone. |
| `par2 repair` | Checks the files again. If enough recovery blocks are available, it rebuilds the missing files and fixes the damaged ones. |
| `-B"$PWD"` | Tells PAR2 where to look for the six files. Bash replaces `$PWD` with the path of the folder I am in. |
| `recovery/backup.par2` | Points PAR2 to the index. PAR2 looks in the same folder for the matching recovery files. |

{{< /accordionItem >}}
{{< /accordion >}}

### Did that leave me with only 61 recovery blocks?

I had 72 recovery blocks and needed 11. So what did **72 − 11 = 61** tell me?

It meant I had 61 more blocks than I needed for that repair. PAR2 reads the recovery blocks without using them up. **All 72 were still available.**

I checked this with dummy files. I damaged them, repaired them and then repeated the same test using the same recovery files. Both repairs worked. The recovery files themselves stayed unchanged.

### Could I delete the largest archive and get it back too?

My largest archive was the Antigravity and Gemini backup. It took about 1,022 MiB and occupied 511 blocks. If I deleted it, I would lose all 511 blocks at once.

| What I counted | Blocks |
|---|---:|
| Blocks needed to rebuild the archive | 511 |
| Recovery blocks available | 72 |
| **Blocks short** | **439** |

I would be **511 − 72 = 439 blocks short**. I would need another copy of the archive.

{{< alert icon="triangle-exclamation" cardColor="#fff1ce" iconColor="#914100" textColor="#49260a" >}}
<strong style="color: #49260a">Can I keep running the repair command until I get the whole file back?</strong>

No. Running the repair ten times with the same 72 recovery blocks won't give me 720 blocks. I still have only 72, and I need 511 to rebuild this archive.

<strong style="color: #49260a">PAR2 cannot replace a separate backup.</strong> Keep another encrypted copy on a different drive. Store a spare copy of your password files somewhere secure, separate from the backups.
{{< /alert >}}

## Back up two files and recover them from a damaged archive {#try-it-with-two-files}

You can try the same experiment without touching your chats. I wrote a Bash script that creates its own sample files and a random password. **You don't need to provide any files or passwords. You won't need Python either.**

Here is what the script does.

1. Creates a temporary folder and puts two sample files inside it.
2. Packs both files into one archive, compresses it and encrypts it.
3. Saves the archive's checksum and creates PAR2 recovery files.
4. Makes a copy of the encrypted archive and deliberately damages that copy.
5. Checks that the damage shows up, repairs the copy with PAR2 and checks it again.
6. Decrypts the repaired archive, extracts both files and compares them with the originals, byte for byte.

These are the two files you will get back.

| File | Contents |
|---|---|
| `notes.txt` | One line that says `I want my notes back.` |
| `data.bin` | 4 MiB of random data |

{{< alert icon="circle-info" cardColor="#e0f2fe" iconColor="#075985" textColor="#173554" >}}
<strong style="color: #173554">A note about the password.</strong> The script saves the test password in `demo.key` beside the archive so you can repeat the restore. Anyone with both files can open the backup. Keep your real backup password somewhere safe and separate.
{{< /alert >}}

### What do I need to install?

I tested the script on Debian 13. On Debian or Ubuntu, you can install the extra tools with these commands.

```bash
sudo apt update
sudo apt install par2 zstd gnupg openssl
```

{{< accordion >}}
{{< accordionItem title="What does each tool do?" >}}

| Tool | How the script uses it |
|---|---|
| `bash` | Runs the commands in the script. |
| `openssl` | Generates the random data and the temporary password. |
| `tar` | Packs the two files into one archive and extracts them later. |
| `zstd` | Compresses the archive and decompresses it during the restore. |
| `gpg` | Encrypts and decrypts the archive using the test password. |
| `sha256sum` | Checks whether the archive has changed. |
| `par2` | Creates the recovery files and repairs the damaged copy. |
| `dd` | Overwrites six bytes in the test copy with the word `BROKEN`. |
| `cmp` | Compares the repaired archive and both restored files with their originals. |

{{< /accordionItem >}}
{{< /accordion >}}

### Run the experiment

Save [the Bash script](./repair-demo.sh) as `repair-demo.sh` and read it in a text editor before you run it.

Open a terminal in the folder where you saved the script and run it once.

```bash
bash repair-demo.sh
```

The first line starts with `Demo directory:`. On my run it looked like this.

```text
Demo directory: /tmp/backup-repair-demo.KUu5YQUaH5
```

The script adds random characters after `backup-repair-demo.` so each run gets its own folder. Keep the path your terminal prints. That's where you'll find the originals, the repaired archive and the restored files.

I used `/tmp` because these are practice files. Linux may clear that folder during cleanup or a restart. Keep your real backups somewhere permanent.

Look for these three messages in order.

1. **`FAILED`** is expected the first time the script checks the archive. The script deliberately damaged a copy of the archive, and the check caught it.
2. **`OK`** means the repaired archive matches the checksum the script saved before it damaged the copy.
3. **`Both restored files match.`** is the last line. The script compared both restored files with the originals, byte for byte.

If you see `FAILED` again or the script stops before the last line, check the error message before assuming your files are back.

**The script has already done the work.** You can read the next few sections without running any more commands. If you want to try the restore yourself, [start here](#want-to-repeat-the-restore-yourself).

### Where did the password come from?

You ran the script without typing a password. So what did GPG use to encrypt the backup?

**Read this line without running it again.** The script already created `demo.key`. Running it again in the demo folder would replace the password you need to open the archive.

```bash
openssl rand -hex 32 > demo.key
```

OpenSSL generates 32 random bytes. The `-hex` option writes each byte as two characters using the digits 0 to 9 and the letters a to f. That gives us a 64-character password.

The `>` tells Bash to save that password in `demo.key`. Each run gets a new password in its own temporary folder.

Where does GPG come in? It reads the password from `demo.key` and uses it to make an encryption key. It then encrypts the compressed archive.

{{< mermaid >}}
%%{init: {"flowchart":{"nodeSpacing":22,"rankSpacing":32,"padding":10,"curve":"linear"}}}%%
flowchart TD
    accTitle: How GPG gets the password for the demo backup
    accDescr: OpenSSL generates a password saved in demo.key. Tar and Zstandard pack and compress the files. GPG uses the password to encrypt the compressed archive.
    A["OpenSSL"] --> B["Password in<br/>demo.key"]
    C["tar + zstd"] --> D["Compressed<br/>archive"]
    B --> E["GPG encrypts<br/>the archive"]
    D --> E
    E --> F["copy.tar.zst.gpg"]
    classDef password fill:#def7ed,stroke:#168264,color:#103e34
    classDef archive fill:#e4efff,stroke:#356bc0,color:#143968
    classDef encrypted fill:#183456,stroke:#517bab,color:#ffffff
    class A,B password
    class C,D archive
    class F encrypted
{{< /mermaid >}}

**Where did the passwords for my chat backups come from?**

I used Python's `secrets.token_urlsafe(48)` twice. It gave me two different 64-character passwords. I used one for Claude Code and the other for Antigravity and Gemini.

I saved each password in its own `.key` file and told GPG which file to read.

You might see GPG mention a file called `pubring.kbx` in your terminal. That's where it can store public keys. **GPG got my password from the `.key` file.** If you type a password yourself, GPG gets it from you instead.

{{< accordion >}}
{{< accordionItem title="Can I use my own password instead of generating one?" >}}

Yes. I used `demo.key` so the script could run from start to finish without stopping to ask for a password. If you make a backup by hand, you can [ask GPG to prompt you](https://www.gnupg.org/documentation/manuals/gnupg/Operational-GPG-Commands.html) instead.

| How you give GPG the password | When it helps |
|---|---|
| Type it when GPG asks. | You're at the keyboard and want to choose your own password. |
| Let GPG read it from a file. | You want a script to run while you're away. Keep the password file somewhere private, separate from the backup. |

**Try it with the same two sample files.** Open a terminal in the folder shown after `Demo directory:`. This creates a second backup called `my-backup.tar.zst.gpg`. The script's backup stays untouched.

```bash
(
  set -euo pipefail
  export GNUPGHOME="$PWD/gnupg"
  tar -cf - original | zstd -q -3 |
    gpg --symmetric --no-symkey-cache \
      --cipher-algo AES256 --compress-algo none \
      -o my-backup.tar.zst.gpg
)
```

GPG asks you to enter a password and confirm it. Type it in the prompt. If you put it in the command, your shell could save it in its history.

**Now try opening your backup.** Run this in the same folder. The `--no-symkey-cache` option makes GPG ask for the password again.

```bash
(
  set -euo pipefail
  export GNUPGHOME="$PWD/gnupg"
  mkdir restored-by-hand
  gpg --no-symkey-cache --decrypt my-backup.tar.zst.gpg |
    zstd -dq | tar -xf - -C restored-by-hand
  cmp original/notes.txt restored-by-hand/original/notes.txt
  cmp original/data.bin restored-by-hand/original/data.bin
  cat restored-by-hand/original/notes.txt
)
```

The two `cmp` commands compare the restored files with the originals. If they both match, `cat` prints `I want my notes back.`

Which password opens which backup? The script's `copy.tar.zst.gpg` still needs the password in `demo.key`. Your new `my-backup.tar.zst.gpg` needs the password you typed.

For a real backup, choose a long, unique password and save it in a password manager. If you lose it, PAR2 can't bring it back.

{{< /accordionItem >}}
{{< /accordion >}}

### How do two files become one encrypted backup?

The script puts `notes.txt` and `data.bin` in a folder called `original`. Look for `--passphrase-file demo.key` in the command below. That's where GPG gets the password.

```bash
tar -cf - original | zstd -q -3 |
  gpg --batch \
    --pinentry-mode loopback \
    --no-symkey-cache \
    --passphrase-file demo.key \
    --symmetric \
    --cipher-algo AES256 \
    --compress-algo none \
    -o copy.tar.zst.gpg
```

Read the command from left to right.

1. `tar` puts the folder and both files into one archive.
2. `zstd` compresses the archive. The random data in this demo hardly shrinks.
3. `gpg` encrypts the compressed data and saves it as `copy.tar.zst.gpg`.

Each pipe `|` passes the output of one program to the next. That way I can make the backup without saving an unencrypted archive on disk first.

{{< accordion >}}
{{< accordionItem title="What does each option do?" >}}

Why is there a dash on its own after `tar -cf`? The `-cf` combines two options, `-c` and `-f`. The next dash tells tar where to send the archive.

| Command or option | What it does |
|---|---|
| `tar -c` | Creates an archive. |
| `-f -` | I used `-` in place of a filename to send the archive through the pipe. |
| `original` | Names the folder I want to back up. |
| `zstd -q` | Hides routine messages and warnings. Errors still appear. |
| `-3` | Sets the compression level to 3, the default. |
| `--batch` | Runs GPG without stopping to ask questions. |
| `--pinentry-mode loopback` | Lets the script supply the password without opening a password prompt. |
| `--no-symkey-cache` | Stops GPG from remembering this password for the next run. |
| `--passphrase-file demo.key` | Reads the password from the first line of `demo.key`. |
| `--symmetric` | Lets me use the same password to encrypt the backup and open it later. |
| `--cipher-algo AES256` | Selects AES with a 256-bit key to encrypt the data. |
| `--compress-algo none` | Skips GPG's own compression because Zstandard already compressed the archive. |
| `-o copy.tar.zst.gpg` | Gives the encrypted file its name. |

The backslash `\` at the end of a line tells Bash that the command continues on the next line.

You can look up the other options in the manuals for [tar](https://manpages.debian.org/trixie/tar/tar.1.en.html), [Zstandard](https://manpages.debian.org/trixie/zstd/zstd.1.en.html) and [GPG](https://manpages.debian.org/trixie/gpg/gpg.1.en.html).

{{< /accordionItem >}}
{{< /accordion >}}

### How did the script prepare for recovery?

Before changing anything, the script saves a checksum of the encrypted archive and creates the PAR2 recovery files.

```bash
sha256sum copy.tar.zst.gpg > SHA256SUMS
par2 create -q -s65536 -r10 -n1 copy.par2 copy.tar.zst.gpg
```

The checksum tells me whether I got the original archive back. The recovery files give me the data to repair it.

**Why did I switch from 2 MiB to 64 KiB blocks?**

The demo archive was a little over 4 MiB. With 2 MiB blocks, it would take only three blocks. Changing one byte would mean rebuilding a whole 2 MiB block.

With 64 KiB blocks, the first 64 blocks hold 4 MiB. The remaining bytes need one more block. That's where the **65 data blocks** in the terminal output come from. A one-byte change now takes 64 KiB of recovery data to fix.

**Why did I use `-r10` this time instead of `-c72`?**

I could choose a block count, a percentage or a target size. **Pick one per command.**

| Option | What the number means | Example |
|---|---|---|
| `-c` | The exact number of recovery blocks. | `-c72` creates 72 recovery blocks. |
| `-r` | The percentage of extra recovery data you want. | `-r10` asks for about 10% extra recovery data. |
| `-rk` | A target size in KiB. | `-rk512` aims for 512 KiB. |
| `-rm` | A target size in MiB. | `-rm1` aims for 1 MiB. |
| `-rg` | A target size in GiB. | `-rg1` aims for 1 GiB. |

For my own backups, I knew how many recovery blocks I wanted. I chose `-c72` so I could split 72 blocks evenly across four files.

For this demo, I wanted about 10% extra. I used `-r10` and let PAR2 work out the number of blocks. With 65 data blocks, that gave me **seven recovery blocks**.

If I wanted about 1 MiB of recovery files, I could use `-rm1`. PAR2 works in whole blocks, so the recovery files might take a little more or less than 1 MiB.

You can find more options and examples in the [PAR2 manual](https://manpages.debian.org/trixie/par2/par2.1.en.html#OPTIONS) or run `man par2` in your terminal.

{{< accordion >}}
{{< accordionItem title="How did I get 65 data blocks and seven recovery blocks?" >}}

On one run, my encrypted archive was 4,197,492 bytes. Your file size may differ slightly.

| What I counted | Calculation |
|---|---|
| Bytes in 1 KiB | 1,024 |
| Bytes in one 64 KiB block | 64 × 1,024 = 65,536 |
| Bytes in 64 full blocks | 64 × 65,536 = 4,194,304 |
| Bytes left over | 4,197,492 − 4,194,304 = 3,188 |

Those last 3,188 bytes needed a block of their own. That gave me **64 + 1 = 65 data blocks**.

Ten percent of 65 is 6.5. PAR2 rounded that to **seven recovery blocks**. Each one holds 64 KiB, so I had **7 × 64 KiB = 448 KiB of recovery data**.

{{< /accordionItem >}}
{{< /accordion >}}

I used `-n1` to keep all seven recovery blocks in one file. If you open the demo folder, you will see two `.par2` files.

```text
copy.par2
copy.vol0+7.par2
```

Remember the index file from my larger backup? Here it's `copy.par2`. The `+7` in `copy.vol0+7.par2` tells you that this file holds all seven recovery blocks, or **448 KiB of recovery data**. The two files take a little more space because PAR2 also stores information it needs to check the archive.

{{< accordion >}}
{{< accordionItem title="What do the checksum and PAR2 commands do?" >}}

| Part | What it does |
|---|---|
| `sha256sum` | Calculates the checksum of the encrypted archive before the script damages a copy. |
| `>` | Saves the checksum and the archive name in a text file called `SHA256SUMS`. |
| `par2 create` | Creates an index and recovery data for the archive. |
| `-q` | Prints fewer progress messages. |
| `-s65536` | Sets the block size to 65,536 bytes, or 64 KiB. |
| `-r10` | Asks PAR2 to calculate the recovery block count using a target of 10%. |
| `-n1` | Puts all seven recovery blocks in one file for this small test. |
| `copy.par2` | Names the index file that PAR2 uses to check the archive. |
| `copy.tar.zst.gpg` | Names the encrypted archive to protect. |

{{< /accordionItem >}}
{{< /accordion >}}

### How did the script damage the copy?

The script copies the encrypted archive, the checksum file and both PAR2 files into a folder called `trial`. Then it moves into that folder. That's why the original archive stays intact even though both copies have the same name.

**These lines are from the script. Don't run them on your own backup.** The `dd` command overwrites bytes in the file it opens.

```bash
cp copy.tar.zst.gpg SHA256SUMS ./*.par2 trial/
cd trial
printf 'BROKEN' | dd of=copy.tar.zst.gpg \
  bs=1 seek=4096 conv=notrunc status=none
```

Why skip 4,096 bytes? I wanted all six letters to fit inside the first 64 KiB block. I could have picked any spot in that block with room for six bytes.

I chose the word `BROKEN` to make it clear what I was doing. It has no special meaning to `dd`.

If we count the first byte as byte 1, skipping 4,096 bytes means the script starts writing at byte 4,097.

| Bytes in the copy | What happened |
|---|---|
| 1 to 4,096 | Left unchanged. |
| 4,097 to 4,102 | Overwritten with `BROKEN`. |
| 4,103 onwards | Left unchanged. |

The file stayed the same size because the six letters replaced six existing bytes.

Remember the Python example? I changed one byte in each of three blocks. PAR2 would need three recovery blocks to fix that. Here I overwrote six bytes in the same block, so PAR2 needed only one.

**Each damaged block needs one recovery block, whether one byte changed inside it or all of them did.**

{{< accordion >}}
{{< accordionItem title="What do the dd options mean?" >}}

| Part | What it does |
|---|---|
| `printf` | Sends the six letters of `BROKEN` through the pipe without a line break. |
| `dd` | Reads the bytes from the pipe and writes them to the output file. |
| `of=` | Names the output file. Here it is the copy in the `trial` folder. |
| `bs=1` | Tells `dd` to count in units of one byte. This is separate from the 64 KiB block size PAR2 uses. |
| `seek=4096` | Moves past 4,096 bytes in the output file before writing. |
| `conv=notrunc` | Keeps the rest of the file intact, including everything after the six letters. |
| `status=none` | Hides the usual transfer summary. Errors still appear. |

{{< /accordionItem >}}
{{< /accordion >}}

### How did the script check the repair?

The script checks the archive twice. It runs the same command before and after the repair.

```bash
sha256sum -c SHA256SUMS
par2 repair -q copy.par2
sha256sum -c SHA256SUMS
```

Remember `-c72` in `par2 create`? There, `-c` told PAR2 how many recovery blocks to make. In `sha256sum`, **`-c` means check**.

The script is still in the `trial` folder. `sha256sum` reads the filename and the saved checksum from `SHA256SUMS`. It calculates a new checksum for the copy and compares the two.

The first check prints `FAILED` and a warning. That's what I wanted to see. The checksum changed when I wrote `BROKEN` into the copy. After PAR2 repairs the damaged block, the checksums match again and the second check prints `OK`.

I still had the untouched archive, so I could compare the two files byte by byte.

```bash
cmp ../copy.tar.zst.gpg copy.tar.zst.gpg
```

Both files have the same name. The `../` in the first path points one folder up, where the original is. The second path points to the repaired copy in `trial`.

[`cmp`](https://manpages.debian.org/trixie/diffutils/cmp.1.en.html) prints nothing when the files match. On my run, the script went straight to the next command.

The repair worked. I had my encrypted archive back. But what I really wanted was the note inside it.

**Could I still decrypt the archive and read my note?**

GPG used the password in `demo.key` to decrypt the repaired archive. Zstandard decompressed it and tar extracted both files into the `restored` folder.

The script ran `cmp` twice more, once for `notes.txt` and once for `data.bin`. Both files matched their originals. Then `cat` printed the line I had put in `notes.txt`.

Here's what I saw when I ran `repair-demo.sh`, from the first failed check to the moment I got my note back.

<pre id="repair-demo-output" style="background:#142638;color:#f3f7fa;white-space:pre-wrap;overflow-wrap:anywhere;word-break:normal;font:0.9375rem/1.55 ui-monospace,monospace;padding:1em;border-radius:0.55em;max-width:100%;box-sizing:border-box"><samp style="font:inherit">copy.tar.zst.gpg: <b style="color:#ffed54">FAILED</b>
sha256sum: WARNING: 1 computed checksum did NOT match
Loading "copy.par2".
Loading "copy.vol0+7.par2".
Loading "copy.par2".
Target: "copy.tar.zst.gpg" - damaged. Found <b style="color:#ffed54">64 of 65</b> data blocks.
Repair is required.
Repair is possible.
Verifying repaired files:
Target: "copy.tar.zst.gpg" - found.
Repair complete.
copy.tar.zst.gpg: <b style="color:#ffed54">OK</b>
gpg: AES256.CFB encrypted data
gpg: encrypted with 1 passphrase
I want my notes back.
<b style="color:#ffed54">Both restored files match.</b></samp></pre>

{{< accordion >}}
{{< accordionItem title="View the original terminal screenshot" >}}

{{< figure src="media/repair-terminal.png" alt="A terminal running bash repair-demo.sh. The first check fails, PAR2 repairs the copy and both restored files match." caption="The first line shows the command I ran. The next two show the demo folder and the file GPG created inside it." >}}

{{< /accordionItem >}}
{{< /accordion >}}

{{< accordion >}}
{{< accordionItem title="Why did GPG create a keybox when I only used a password?" >}}

In the screenshot, GPG says it created `pubring.kbx`. **Was that where GPG found my password?**

No. The script gave GPG an empty folder called `gnupg` so it could work separately from my usual settings. When GPG first used that folder, it created a [keybox](https://www.gnupg.org/documentation/manuals/gnupg/GPG-Configuration.html), a database for public keys.

Think of a browser setting up a place to store bookmarks the first time you open it. It can do that before you've bookmarked a single page. GPG set up a place to store public keys even though I didn't use one for this backup.

**When would I use a public key?**

Imagine I want to send you a suitcase. I have two ways to lock it.

1. **A combination lock.** I choose a code and lock the suitcase. You need the same code to open it. That's how the password worked in this demo.
2. **Your padlock.** You send me an open padlock and keep the key. I snap the padlock shut and send you the suitcase. Anyone can close that padlock, but only the person with the key can open it. The open padlock is like your public key. The key you kept is your private key.

| How it works | Password | Public key |
|---|---|---|
| I encrypt with | A password | Your public key |
| You decrypt with | The same password | Your private key |
| Role of the keybox | None | GPG can look up your public key here. |
| Used in this demo? | Yes | No |

**Could I still open my backup without the original keybox?**

I copied only `copy.tar.zst.gpg` and `demo.key` into a new folder. I gave GPG another empty folder to work in. It created a new keybox and read the password from `demo.key`.

Both restored files matched the originals byte for byte. **I needed the archive and its password. I could leave the original keybox behind.**

The [GNU Privacy Handbook](https://gnupg.org/gph/en/manual.html) explains how to exchange public keys and use them to encrypt files.

{{< /accordionItem >}}
{{< /accordion >}}

### Want to repeat the restore yourself?

The script already restored both files. So why do it again? A year from now, I might have the archive and the password but no script. I wanted to know how to get my files back myself.

Let's use the copy PAR2 repaired, `trial/copy.tar.zst.gpg`. Its password is in `demo.key`. If you also made `my-backup.tar.zst.gpg` with your own password, leave that one aside for now.

This example uses the demo folder layout. To try it with just the archive and password file, start in a new private folder. Make two folders inside it called `trial` and `gnupg`. Put `copy.tar.zst.gpg` inside `trial` and `demo.key` beside the two folders.

Read the file extensions from right to left. GPG removes the encryption, Zstandard decompresses the archive and tar takes the two files out.

{{< mermaid >}}
%%{init: {"flowchart":{"nodeSpacing":22,"rankSpacing":30,"padding":10,"curve":"linear"}}}%%
flowchart TD
    accTitle: How the two files come back
    accDescr: GPG reads the password from demo.key and decrypts the repaired archive. Zstandard decompresses it. Tar extracts notes.txt and data.bin.
    A["Repaired archive<br/>copy.tar.zst.gpg"] --> C["GPG decrypts"]
    B["Password in<br/>demo.key"] --> C
    C --> D["Zstandard decompresses"]
    D --> E["tar extracts"]
    E --> F["notes.txt"]
    E --> G["data.bin"]
    classDef password fill:#def7ed,stroke:#168264,color:#103e34
    classDef files fill:#e4efff,stroke:#356bc0,color:#143968
    classDef encrypted fill:#183456,stroke:#517bab,color:#ffffff
    class A encrypted
    class B password
    class F,G files
{{< /mermaid >}}

Open a terminal in the folder containing `demo.key`. For the exercise, that's the path the script printed after `Demo directory:`. Paste this block into Bash.

```bash
(
  set -euo pipefail
  export GNUPGHOME="$PWD/gnupg"
  dest=$(mktemp -d ./restored-copy.XXXXXXXX)
  gpg --batch --pinentry-mode loopback \
    --no-symkey-cache --passphrase-file demo.key \
    --decrypt trial/copy.tar.zst.gpg |
    zstd -dq | tar -xf - -C "$dest"
  printf 'Restored files: %s\n' "$dest/original"
  if [[ -f original/notes.txt && -f original/data.bin ]]; then
    cmp original/notes.txt "$dest/original/notes.txt"
    cmp original/data.bin "$dest/original/data.bin"
    echo 'Both restored files match.'
  else
    echo 'Original files unavailable. Skipped comparison.'
  fi
  cat "$dest/original/notes.txt"
)
```

Here are the last three lines I saw.

```text
Restored files: ./restored-copy.li7OggnS/original
Both restored files match.
I want my notes back.
```

The first line tells you where to find `notes.txt` and `data.bin`. The `./` means the path starts in the current folder. Each run creates a new folder, so the characters after `restored-copy.` will change.

I tried again with only the archive and password file. I got the note back. This time the middle line said `Original files unavailable. Skipped comparison.` **You can restore the files without the originals.** You need the originals to check whether every byte matches.

{{< accordion >}}
{{< accordionItem title="What does each part of the restore command do?" >}}

| Part | What it does |
|---|---|
| `( ... )` | Runs the commands in a separate shell. When it finishes, your usual GPG settings still apply. |
| `set -euo pipefail` | Stops this block if a command fails, even in a pipeline, or if it tries to use a variable that hasn't been set. |
| `export GNUPGHOME` | Tells GPG to use the demo's `gnupg` folder. `$PWD` is the folder you're in. |
| `dest=$(mktemp -d ...)` | Creates a new folder and saves its path in `dest`. Each `X` stands for a random character. |
| `--batch` | Runs GPG without asking you questions. |
| `--pinentry-mode loopback` | Lets GPG read the password from the file you specify. |
| `--no-symkey-cache` | Tells GPG to skip its saved password for this operation. |
| `--passphrase-file demo.key` | Reads the password from the first line of `demo.key`. |
| `--decrypt` | Decrypts the repaired archive and sends the compressed data to Zstandard. |
| `zstd -dq` | The `-d` decompresses the data. The `-q` keeps progress messages quiet. |
| `tar -xf -` | The `-x` extracts the files. The `-f -` tells tar to read the archive from the pipe. |
| `-C "$dest"` | Tells tar to extract the files into the new folder. |
| `if [[ -f ... && -f ... ]]` | Runs the comparisons only if both original files exist. |
| `cmp` | Compares a restored file with its original, byte for byte. |
| `cat` | Prints the contents of the restored note. |
| `printf` | Prints the folder path in place of `%s`. The `\n` starts a new line. |

{{< /accordionItem >}}
{{< /accordion >}}

### Does the password file have to end in `.key`?

No. I could have called it `password.txt` from the beginning.

To check, I went back to the demo folder that still had the originals and copied `demo.key`.

```bash
cp demo.key password.txt
```

After `--passphrase-file`, I changed `demo.key` to `password.txt`. Then I ran the restore block again.

Both restored files matched the originals. **GPG reads the password from the first line of the file.** I had changed the filename, but the password was still the same.

### Cleaning up after the experiment

The script leaves the demo folder in place so you can look around. It contains the sample files, the encrypted backup, the PAR2 recovery files, the test passwords and the restored copies.

When you're finished, check the path your terminal printed after `Demo directory:`. If there's nothing in that folder you want to keep, you can delete it.

## What would I keep a year from now?

When I first saw `.tar.zst.gpg`, my question was how to open it. Now I have a better test. Can I open a copy on another machine and find the file I care about?

For these two sample files, I knew exactly what I wanted to see. I wanted to read `I want my notes back.`

For my real backup, I wanted to [find the reply that explained a Kubernetes error](/blog/ai-chat-backups-linux/#how-would-i-find-a-chat-a-year-later).

I would keep the encrypted archive on two different drives, the password somewhere safe and separate, and a short restore guide alongside the archive. If I had room left, I would add the PAR2 files.

The part I wouldn't skip is opening the backup while I still have the originals.
