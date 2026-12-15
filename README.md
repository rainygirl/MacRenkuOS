# MacRenkuOS

[한국어](README.ko.md)

Run [RenkuOS](https://github.com/rainygirl/renkuos-arm64) on Apple
Silicon, from the Terminal, with one command.

![RenkuOS arm64 running under QEMU](docs/screenshot.png)

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/rainygirl/MacRenkuOS/main/macrenkuos.sh | bash
```

It installs Homebrew and QEMU if either is missing (asking first),
downloads the live ISO on first run, and boots straight to a full-screen
RenkuOS desktop under QEMU. No `.app`, no `.dmg`, no Gatekeeper/
notarization step. It also installs itself as a `renkuos` command, so
next time you can just run:

```sh
renkuos
```

## Requirements

- Apple Silicon Mac, macOS 13+.
- Internet access on first run (to install Homebrew/QEMU if missing, to
  fetch the launcher files, and to download the live ISO, ~310MB).

## Using it

Every launch boots the same live medium; there is nothing to install and
nothing to click through. The system's writes persist in a qcow2 overlay,
the home folder on a disk of its own, both in
`~/Library/Application Support/Renku`.

- **Quitting saves the session.** Closing the window or Cmd-Q saves
  RenkuOS as it is, and the next `renkuos` picks up where it was in a few
  seconds. Deskbar > Shut Down shuts it down instead.
- **Updates.** A new release is downloaded while RenkuOS runs, and put in
  place the next time you shut RenkuOS down from inside; your home folder
  and the apps you installed stay.
- `renkuos --status` shows the release, the disks and a saved session;
  `renkuos --restore` boots the copies kept after the last clean shutdown.

## Shared folders

- While RenkuOS runs, its home folder appears in Finder as **RenkuOS**
  (Locations). `RENKU_SHARE=0 renkuos` turns it off.
- The other way round, `~/RenkuOS` on the Mac is the volume **Mac** in
  RenkuOS (`/Mac`). `RENKU_MAC_FOLDER=0 renkuos` turns it off.
- Files dragged from the Finder onto the window land in the RenkuOS folder
  window under them.
