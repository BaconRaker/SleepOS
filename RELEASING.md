# Releasing SleepOS

The same steps every time, so no version is a special case.

## 0 · Bump the version

- `profile/airootfs/etc/sleepos-release` → `VERSION=YYYY.MM.DD` (and `BUILD=`)
- `README.md` → the `version-…` badge
- `git add -A && git commit -m "vYYYY.MM.DD: …"`

## 1 · Push, then build

```bash
cd ~/sleepos && git push
sudo rm -rf ~/sleepos/work
cd ~/sleepos && sudo mkarchiso -v -w work -o out ./profile
```

→ `out/sleepos-YYYY.MM.DD-x86_64.iso` (about 2.1 GB).

## 2 · Checksum

```bash
sudo sh -c 'cd /home/bacon/sleepos/out && \
  sha256sum sleepos-YYYY.MM.DD-x86_64.iso > sleepos-YYYY.MM.DD-x86_64.iso.sha256 && \
  cat sleepos-YYYY.MM.DD-x86_64.iso.sha256'
```

## 3 · Upload the ISO to archive.org

- archive.org → Upload → drag `out/sleepos-YYYY.MM.DD-x86_64.iso`
- Title `SleepOS YYYY.MM.DD`, Creator `BaconRaker`, License as you like
- identifier: `sleepos-YYYY.MM.DD-x86_64`
- direct link: `https://archive.org/download/sleepos-YYYY.MM.DD-x86_64/sleepos-YYYY.MM.DD-x86_64.iso`

Verify before publishing:

```bash
curl -sIL "https://archive.org/download/sleepos-YYYY.MM.DD-x86_64/sleepos-YYYY.MM.DD-x86_64.iso" \
  | grep -iE '^(HTTP|content-length)'
```

`Content-Length` must match the ISO size (in bytes), and you want `200 OK`.

## 4 · GitHub release

- `https://github.com/BaconRaker/SleepOS/releases/new`
- Tag `vYYYY.MM.DD` → *Create new tag on publish*
- Title `SleepOS YYYY.MM.DD`
- Description: the *What's new* list, then:

```markdown
**Download**
- ISO: <archive.org direct link>
- SHA-256: <hash>

**Notes**
- Needs internet during installation
- Tested in QEMU; bare metal untested
- Full guide: README.txt
```

- Attach: `README.txt`, `LICENSE`, `out/sleepos-YYYY.MM.DD-x86_64.iso.sha256`
  (never the ISO — GitHub's limit is 2 GiB)
- Tick *Set as the latest release* → **Publish release**

## 5 · Verify

- open the release page, check the tag points at your commit, assets listed
- check the archive.org link again
- (optional) short note in the Arch forum thread

## 6 · Cleanup (optional)

```bash
sudo rm -rf ~/sleepos/work
```

Older ISOs in `out/` can be deleted once the release is live.
