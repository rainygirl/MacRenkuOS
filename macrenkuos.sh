#!/bin/bash
# Run RenkuOS arm64 under QEMU on Apple Silicon, from the Terminal:
#
#   curl -fsSL https://raw.githubusercontent.com/rainygirl/MacRenkuOS/main/macrenkuos.sh | bash
#
# or download it and run `bash macrenkuos.sh` / `./macrenkuos.sh` directly.
# No install step, no separate disk: every run boots the same live medium
# (R Chromium included) off a qcow2 overlay, with the home folder on a disk
# of its own, in ~/Library/Application Support/Renku. What runs it is
# renkuos-arm64's qemu-renkuos.sh, fetched fresh every time: quitting saves
# the session and the next run picks it up, a new release is downloaded
# while RenkuOS runs and put in place at the next shutdown from inside, and
# the Mac folder ~/RenkuOS is /Mac in RenkuOS. Arguments pass through to it
# (e.g. --status, --restore, --report).
#
# The first run installs itself as a `renkuos` command on PATH, so later
# runs are just `renkuos`.
set -euo pipefail

DATA="$HOME/Library/Application Support/Renku"
mkdir -p "$DATA"
cd "$DATA"

REPO_RAW="https://raw.githubusercontent.com/rainygirl/renkuos-arm64/main"

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
	C_INFO=$'\033[1;36m'
	C_ERR=$'\033[1;31m'
	C_RESET=$'\033[0m'
else
	C_INFO=""
	C_ERR=""
	C_RESET=""
fi
info() { printf '%s%s%s\n' "$C_INFO" "$1" "$C_RESET"; }
err() { printf '%s%s%s\n' "$C_ERR" "$1" "$C_RESET" >&2; }

confirm() {
	# Real stdin, since this can run from `curl | bash` (stdin is the pipe,
	# not the terminal) as well as a local checkout.
	read -r -p "$1 [y/N] " reply </dev/tty
	[[ "$reply" =~ ^[Yy]$ ]]
}

SELF_URL="https://raw.githubusercontent.com/rainygirl/MacRenkuOS/main/macrenkuos.sh"

install_self() {
	# Drops a copy of this script as the `renkuos` command on a directory
	# already on PATH, so later runs are just `renkuos` instead of the full
	# curl | bash line. Best-effort and silent on failure -- this is a
	# convenience, not something the rest of the script depends on.
	local dir=""
	for d in /opt/homebrew/bin "$HOME/.local/bin"; do
		if [ -d "$d" ] && [ -w "$d" ]; then
			dir="$d"
			break
		fi
	done
	[ -n "$dir" ] || { mkdir -p "$HOME/.local/bin" 2>/dev/null && dir="$HOME/.local/bin"; }
	[ -n "$dir" ] || return 0

	local target="$dir/renkuos"
	local first_install=1
	[ -x "$target" ] && first_install=0

	if curl -fsSL --max-time 5 -o "$target.part" "$SELF_URL"; then
		mv "$target.part" "$target"
		chmod +x "$target"
	else
		rm -f "$target.part"
		return 0
	fi

	if [ "$first_install" = 1 ]; then
		info "Installed the 'renkuos' command -- next time, just run: renkuos"
		case ":$PATH:" in
			*":$dir:"*) ;;
			*) info "Add $dir to your PATH to use it." ;;
		esac
	fi
}
install_self

info "Checking for QEMU"
if ! command -v qemu-system-aarch64 >/dev/null 2>&1; then
	if ! command -v brew >/dev/null 2>&1 && [ ! -x /opt/homebrew/bin/brew ]; then
		confirm "RenkuOS needs Homebrew to install QEMU. Install it now?" \
			|| { err "Can't continue without Homebrew."; exit 1; }
		NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	fi
	eval "$(/opt/homebrew/bin/brew shellenv)"
	confirm "RenkuOS needs QEMU (brew install qemu). Install it now?" \
		|| { err "Can't continue without QEMU."; exit 1; }
	brew install qemu
fi

# Everything else -- the launcher, the notch dylib, the live image and its
# updates -- is renkuos-arm64's qemu-renkuos.sh, fetched fresh each run: it
# keeps a session saved when RenkuOS was last quit (a new release waits for
# a shutdown from inside, as the launcher downloads it meanwhile), checks
# the image against the release's SHA-256, and keeps the home folder's disk
# across releases. Both use the same folder, so nothing moves.
info "Fetching the RenkuOS launcher"
curl -fsSL --max-time 30 -o qemu-renkuos.sh.part "$REPO_RAW/qemu-renkuos.sh" \
	&& mv qemu-renkuos.sh.part qemu-renkuos.sh \
	|| { rm -f qemu-renkuos.sh.part; [ -s qemu-renkuos.sh ] || { err "Could not download the launcher."; exit 1; }; }
chmod +x qemu-renkuos.sh

export LIVE_DISK_GB="${LIVE_DISK_GB:-16}"
FOREGROUND=1 exec ./qemu-renkuos.sh "$@"
