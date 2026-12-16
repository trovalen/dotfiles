# Valentin's dotfiles

My minimal Void Linux setup: the configs, plus everything needed to rebuild it from a fresh install (packages, services, system files and a bootstrap script for convenience).

Mainly made for my own use to carry my workflow across installs, but feel free to give it a go.

## What's inside

Every top-level folder is a [GNU Stow](https://www.gnu.org/software/stow/)
package that mirrors its path from `~` (`river/.config/river/init` ->
`~/.config/river/init`). The exception is `setup/`, which holds what turns
this from "just dotfiles" into a full machine setup:

- `packages.txt`, `flatpaks.txt`: everything I installed myself
- `services.txt`, `groups.txt`: enabled runit services and my user's groups
- `etc/`: system files that are safe to copy anywhere (btrbk, earlyoom, greetd, sysctl)
- `reference/etc/`: system files tied to *this* laptop's disks (fstab, dracut, Limine hooks), kept to read, never copied blindly

## Installation

**Warning:** this is tailored to my laptop and the programs that I use daily. Use at your own risk!

### Before

Install a base Void system with:

- an EFI partition, an ext4 `/boot` and a LUKS partition
- Btrfs inside LUKS, with the subvolumes `@` (/), `@home`, `@log` and `@snapshots`
- Limine as bootloader
- a user named `trovalen` (some paths in the configs expect it)

Only the files in `setup/reference/` care about using LUKS or dual booting.

### Bootstrap

```sh
sudo xbps-install -S git
git clone https://github.com/trovalen/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./install.sh
```

`install.sh` installs the packages and Flatpaks, copies `setup/etc/` to
`/etc`, enables the services, adds the groups and stows every package.
Default files that would block a link (like Void's own `.bashrc`) are moved
to `~/.dotfiles-backup/` instead of being overwritten.

/!\ NOT TESTED YET!! Will test once I get a new machine. TODO update with result.

### After

A few things depend on the disk and stay manual:

- **fstab**: add the `@log` and `/mnt/btrfs-root` lines from
  `setup/reference/etc/fstab` with the new UUIDs (`lsblk -f`), then
  `sudo mkdir -p /mnt/btrfs-root && sudo mount -a`. Hourly snapshots start working after that.
- **Boot**: adapt `setup/reference/etc/dracut.conf.d/void.conf` and the two
  `99-limine-efi` hooks (LUKS UUID, `/dev/nvme0n1p6`), copy them to `/etc`,
  then `sudo xbps-reconfigure -f linuxX.Y`.
- **Steam**: make its folder a subvolume *before* the first launch, so games
  stay out of snapshots:
  ```sh
  btrfs subvolume create ~/.local/share/Steam
  ```
- **waywallen-layer-shell** isn't in Void's repos. A copy lives in `bin/`; newer
  versions are on the [waywallen-display releases](https://github.com/waywallen/waywallen-display/releases) (take the `x86_64` one).
- **Windows** keeps its clock in UTC (`RealTimeIsUniversal` in the registry).

## Modifications

Add a new program's config to the repo:

```sh
cd ~/dotfiles
mkdir -p kitty/.config && mv ~/.config/kitty kitty/.config/ && stow kitty
```

Refresh the lists after installing or removing things:

```sh
cd ~/dotfiles
xbps-query -m | xargs -n1 xbps-uhelper getpkgname > setup/packages.txt
flatpak list --app --columns=application > setup/flatpaks.txt
ls /var/service > setup/services.txt
id -nG > setup/groups.txt
```

## Thanks to…

- [jtekk1](https://www.youtube.com/@jtekk1) for the [YouTube tutorial](https://youtu.be/bMtUOEBaSc4) that I followed for my first Void install
