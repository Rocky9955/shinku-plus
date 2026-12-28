<div align="center">

<img src="assets/shinku.png" width="96" alt="">

# Shinku Plus

**See what fills your disk, and clean up what can go.**

A small, native disk map and cleaner for Linux, written in [Blood](https://github.com/anomalyco/blood).<br>
It is [Shinku](https://github.com/handcut-sh/shinku) by Handcut, with three more pages: System, Duplicates and Leftovers.

![Shinku Plus on a made-up home folder, with the Duplicates page open](docs/plus-duplicates.png)

</div>

> This is an unofficial version, not made or supported by Handcut. It installs beside the original Shinku and does not replace it.

## What it does

| Page | What it finds |
|---|---|
| **Cleanup** | The original Shinku: caches, builds and downloads that your apps can make again. Apps that are open are skipped |
| **System** | Old kernels (keeps the one in use and one spare), unused packages, package downloads, old Flatpak versions and system logs older than a week. Uses `apt` or `pacman` |
| **Duplicates** | Identical files over 1 MB in your visible folders. The oldest copy always stays |
| **Leftovers** | Folders of apps that seem to be gone, and settings of removed packages. Only a guess, so look inside first |

**Show** opens the place of a file in your file manager, **Copy** copies its path and **Open folder** opens the folder on the map. Ctrl+1 to Ctrl+4 change the page.

![The System page](docs/plus-system.png)

## Install

You need an x86-64 processor with AVX2 (Intel Haswell, AMD Zen or newer, and some older AMD chips), Wayland or X11, and a Vulkan driver.

**Linux Mint 22, Ubuntu 24.04, Debian 13 or newer:** download the [.deb](downloads/shinku-plus_0.3.3+plus1_amd64.deb), then

```sh
sudo apt install ./shinku-plus_0.3.3+plus1_amd64.deb
```

**Arch and systems based on it:** download the [package](downloads/shinku-plus-0.3.3.plus1-1-x86_64.pkg.tar.zst), then

```sh
sudo pacman -U ./shinku-plus-0.3.3.plus1-1-x86_64.pkg.tar.zst
```

[`SHA256SUMS`](downloads/SHA256SUMS) has the hashes. There are no automatic updates.

The System page needs `pkexec` and a running polkit agent to ask for your password. Most desktops have one; on a plain window manager such as Hyprland you may have to start one.

## Is it safe?

- It only looks, until you turn on **Delete mode**. That is off each time it starts, and nothing on the new pages is ticked for you.
- Duplicates and leftover folders go to the Trash. Each duplicate is compared with the copy that stays once more, right before it goes.
- **System cleaning and removing old package settings cannot be undone.** A review lists what goes first. With `apt`, it stops if that would change any other package.
- Check what you remove, and keep backups. There is no warranty.

**How far it is tested:** the pages were clicked through on a made-up home folder, with a stand-in for `apt` and with the real `pacman` in a separate copy of Arch. Clearing logs and old Flatpak versions has not been tried on a real system yet. One of the 191 tests, about Git worktrees, fails on the PC it was built on, and does so in the original as well.

## Command line

```sh
shinku-plus                          # your whole disk
shinku-plus ~                        # one folder
shinku-plus ~ --find duplicates      # print what a page finds: system, duplicates or leftovers
```

`--find` only prints and removes nothing.

## Build

See [CONTRIBUTING.md](CONTRIBUTING.md) for what you need. Then:

```sh
BLOOD_CC=$(tools/build/headless-cc.sh desktop) blood build shinku.main --release -o shinku-plus
packaging/plus.sh shinku-plus LICENSES    # a folder with the licenses of what is linked in
```

The new pages are in `src/extras`, `src/app/extras.blood` and `src/view/extras.blood`, with tests in `tests/extras_tests.blood`.

## Credits and license

The map, the look and the cleanup rules are the work of [Handcut](https://github.com/handcut-sh/shinku). The new pages were written with Claude Code. [MIT](LICENSE), like the original.
