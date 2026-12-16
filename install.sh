#!/bin/sh

# Rebuild my Void Linux + River setup on a fresh install

# Run as your normal user, not root, from inside the cloned repo with ./install.sh
# Before running, see README.md at "Installation"

set -e
cd "$(dirname "$0")"
DOTFILES="$(pwd)"

line() { printf '\n==== %s ====\n' "$1"; }

if [ "$(id -u)" -eq 0 ]; then
	echo "Run this as your normal user, not root (it uses sudo when needed)"
	exit 1
fi
command -v xbps-install >/dev/null || { echo "This script is for Void Linux only"; exit 1; }

sudo -v

line "1/7  Packages"
sudo xbps-install -Syu xbps
sudo xbps-install -Syu
# Extra repos first (Steam, Discord, 32-bit libs...)
sudo xbps-install -y void-repo-nonfree void-repo-multilib
sudo xbps-install -S
xargs -a setup/packages.txt sudo xbps-install -y

line "2/7  Flatpaks"
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
xargs -r -a setup/flatpaks.txt sudo flatpak install -y flathub
# Pulls in the extensions apps need (video codecs, GL drivers...)
sudo flatpak update -y

line "3/7  System files (setup/etc -> /etc)"
sudo cp -rv setup/etc/. /etc/
sudo sysctl -p >/dev/null 2>&1 || true

line "4/7  Services"
while read -r sv; do
	[ -n "$sv" ] || continue
	if [ ! -d "/etc/sv/$sv" ]; then
		echo "skip  $sv (not installed)"
	elif [ -e "/var/service/$sv" ]; then
		echo "ok    $sv (already enabled)"
	else
		sudo ln -s "/etc/sv/$sv" /var/service/
		echo "on    $sv"
	fi
done < setup/services.txt

line "5/7  Groups"
for g in $(cat setup/groups.txt); do
	[ "$g" = "$USER" ] && continue
	if getent group "$g" >/dev/null; then
		sudo usermod -aG "$g" "$USER" && echo "added $g"
	else
		echo "skip  $g (group doesn't exist)"
	fi
done

line "6/7  Config files (stow)"
# Every folder except setup/ is a stow package
# Existing real files that would block a link are moved to ~/.dotfiles-backup/<date>/ instead of being overwritten
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
for dir in */; do
	pkg="${dir%/}"
	[ "$pkg" = "setup" ] && continue
	(cd "$pkg" && find . -mindepth 1 \( -type f -o -type l \)) | while read -r f; do
		rel="${f#./}"
		target="$HOME/$rel"
		if [ -e "$target" ] && [ ! -L "$target" ]; then
        		mkdir -p "$BACKUP/$(dirname "$rel")"
        		mv "$target" "$BACKUP/$rel"
        		echo "backup ~/$rel -> $BACKUP/$rel"
		fi
	done
	stow -d "$DOTFILES" -t "$HOME" "$pkg" && echo "stowed $pkg"
done

line "7/7  Finishing"
xdg-user-dirs-update
mkdir -p "$HOME/Pictures/Screenshots"

cat << 'EOF'

Done. Still manual (see README.md, "After"):
- fstab lines for @log and /mnt/btrfs-root	(setup/reference/etc/fstab)
- dracut config + Limine hooks			(setup/reference/etc/...)
- create the Steam subvolume BEFORE first launching Steam
- reboot, then log in through greetd
EOF
