#!/usr/bin/env bash
# Disposable recovery exercise. Run with Bash on Linux.
set -euo pipefail
umask 077
for tool in openssl gpg tar zstd sha256sum par2 cmp dd mktemp mkdir cp cat; do
  command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }
done

lab=$(mktemp -d --tmpdir backup-repair-demo.XXXXXXXXXX)
cd "$lab"
printf 'Demo directory: %s\n' "$lab"
export GNUPGHOME="$lab/gnupg"
mkdir "$GNUPGHOME" original trial restored
printf 'I want my notes back.\n' > original/notes.txt
openssl rand -out original/data.bin 4194304
openssl rand -hex 32 > demo.key

tar -cf - original | zstd -q -3 |
  gpg --batch --pinentry-mode loopback \
    --no-symkey-cache --passphrase-file demo.key \
    --symmetric --cipher-algo AES256 \
    --compress-algo none -o copy.tar.zst.gpg

sha256sum copy.tar.zst.gpg > SHA256SUMS
par2 create -q -s65536 -r10 -n1 copy.par2 copy.tar.zst.gpg

cp copy.tar.zst.gpg SHA256SUMS ./*.par2 trial/
cd trial
printf 'BROKEN' | dd of=copy.tar.zst.gpg \
  bs=1 seek=4096 conv=notrunc status=none

if sha256sum -c SHA256SUMS; then
  echo "Expected a checksum mismatch" >&2
  exit 1
fi

par2 repair -q copy.par2
sha256sum -c SHA256SUMS
cmp ../copy.tar.zst.gpg copy.tar.zst.gpg

gpg --batch --pinentry-mode loopback \
  --no-symkey-cache --passphrase-file ../demo.key \
  --decrypt copy.tar.zst.gpg |
  zstd -dq | tar -xf - -C ../restored

cd "$lab"
cmp original/notes.txt restored/original/notes.txt
cmp original/data.bin restored/original/data.bin
cat restored/original/notes.txt
echo 'Both restored files match.'
