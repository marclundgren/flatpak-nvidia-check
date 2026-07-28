# Flatpak NVIDIA Driver Check

A small GTK4 / libadwaita utility that checks whether your installed Flatpak
NVIDIA driver extension matches the NVIDIA driver running on the host — and
installs the matching one if it doesn't.

![The app showing host driver 595.84 with both Flatpak extensions installed](docs/screenshot.png)

## The problem it solves

Flatpak applications don't use the host's graphics driver directly. They need a
matching `org.freedesktop.Platform.GL.nvidia-*` extension, versioned to the
exact host driver.

When you update your NVIDIA driver, that extension does not always follow. The
version then no longer matches, and Flatpak apps silently fall back to
**llvmpipe software rendering** instead of the GPU. There's no error message.
The usual symptom is a game launching and immediately quitting, or running at a
few frames per second.

Diagnosing this by hand means running `nvidia-smi`, translating the version into
a ref name, and grepping `flatpak list` for two separate extensions. This app
does that and shows the answer.

## What it does

- Reads the host driver version from `nvidia-smi`.
- Derives the two refs it needs — for driver `595.84` those are
  `org.freedesktop.Platform.GL.nvidia-595-84` (64-bit) and
  `org.freedesktop.Platform.GL32.nvidia-595-84` (32-bit, needed by Steam,
  Proton and most Windows games).
- Checks both against the installed system Flatpaks.
- If either is missing, offers a **Sync Now** button that runs
  `flatpak install --system flathub <refs>` and streams the output into the
  window. Flatpak raises its own polkit prompt for authorization; this app
  never asks for your password and never runs as root.

## Requirements

- An NVIDIA GPU with the proprietary driver (`nvidia-smi` on `PATH`)
- `flatpak`
- Python 3 with PyGObject, GTK 4 and libadwaita 1

On Ubuntu / Debian:

```sh
sudo apt install python3-gi gir1.2-gtk-4.0 gir1.2-adw-1 flatpak
```

On Fedora:

```sh
sudo dnf install python3-gobject gtk4 libadwaita flatpak
```

## Install

```sh
git clone https://github.com/marclundgren/flatpak-nvidia-check.git
cd flatpak-nvidia-check
./install.sh
```

This installs into your home directory only — no root required. It places the
executable in `~/.local/bin`, a `.desktop` entry in
`~/.local/share/applications`, and the icon in `~/.local/share/icons`. Override
any of those with the `BINDIR`, `APPDIR` and `ICONDIR` environment variables.

To remove it again:

```sh
./uninstall.sh
```

### Pinning it to a GNOME dock

The `.desktop` file installed above is what makes this possible — GNOME can only
pin registered applications. Launch the app, then right-click its icon in the
dock and choose **Pin to Dash**.

It can also be done without the mouse:

```sh
gsettings set org.gnome.shell favorite-apps \
  "$(gsettings get org.gnome.shell favorite-apps \
     | sed "s/]$/, 'dev.marc.NvCheck.desktop']/")"
```

## Running it without installing

The script is self-contained and can be run straight from the checkout:

```sh
./nvcheck-gui
```

## Development

`install.sh` copies the script, which is what you want for an ordinary install
but means the installed copy and the checkout drift apart as soon as you edit
either one. To work on the app while still launching it from your dock, symlink
the installed path at the checkout instead:

```sh
ln -sfn "$PWD/nvcheck-gui" ~/.local/bin/nvcheck-gui
ln -sfn "$PWD/dev.marc.NvCheck.svg" \
        ~/.local/share/icons/hicolor/scalable/apps/dev.marc.NvCheck.svg
```

Edits then take effect the next time the app starts, with no reinstall step.
The `.desktop` file still has to be a generated copy, since its `Exec=` line
needs an absolute path substituted in — re-run `install.sh` if you change the
template.

## Notes

- Only **system** Flatpak installations are checked (`flatpak list --system`).
  Extensions installed per-user are not considered.
- The extension for a brand new driver release is sometimes not on Flathub yet.
  If **Sync Now** fails, that's usually why — the log pane will show Flatpak's
  own error.
- `StartupWMClass` in the `.desktop` file matches the GTK application ID
  (`dev.marc.NvCheck`). Without it, Wayland shows a second, generic icon while
  the app is running instead of highlighting the pinned one.

## License

MIT — see [LICENSE](LICENSE).
