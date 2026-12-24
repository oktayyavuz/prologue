# Prologue

[Türkçe](README.tr.md)

One scene from power-on to the login screen. While the computer boots, the video or picture you chose slides into place as diagonal black-and-white pieces, and the pieces take on colour as the system loads. On the login screen the same scene comes alive. On shutdown the colour drains and the pieces drift apart.

![From boot to the login screen](ekran/acilis.webp)

![Login screen](ekran/giris.jpg)

Recorded in a virtual machine with the bundled "Ember" scene; the animation is slightly sped up. Prologue has two parts: a [Plymouth](https://www.freedesktop.org/wiki/Software/Plymouth/) boot theme and an SDDM login theme.

## Installation

Requirements (Arch, CachyOS): `sudo pacman -S --needed sddm plymouth ffmpeg qt6-multimedia qt6-multimedia-ffmpeg`

```sh
curl -L https://github.com/oktayyavuz/prologue/releases/latest/download/prologue.tar.gz | tar xz
./prologue/kur.sh                      # with the bundled scene
./prologue/kur.sh night.mp4 city.jpg   # with your own scenes
```

It asks for the administrator password, because the theme files go into system folders and the boot image is rebuilt. If [Vantage](https://github.com/oktayyavuz/vantage) is installed, a window opens where you can pick wallpapers from its library.

Before you install:

- The boot animation needs `splash` on the kernel command line and `plymouth` in the `HOOKS` line of `mkinitcpio.conf`. CachyOS ships with both. If one is missing, the installer tells you but does not add it.
- If the boot image cannot be rebuilt, your previous boot theme is restored automatically.

## Usage

```sh
prologue                    # scene picker (also in the application menu)
prologue sahne a.mp4 b.jpg  # use these scenes; the first one is shown at boot
prologue dene               # try the login screen in a window
prologue kaldir             # uninstall and go back to the previous themes
```

The commands and the installer's messages are in Turkish. The login screen and the scene picker follow the system language: Turkish or English.

On the login screen:

- Any key opens the password field, and the first letter you type is not lost.
- `←` `→` switch scenes on the idle screen, `Esc` goes back to the clock.
- Text sits on the calmer side of the scene and uses the scene's own colour. On a bright scene the text turns dark.
- If there is more than one user, session or keyboard layout, you pick from a list. Shutdown and restart ask for confirmation.

## Settings

Written to `/usr/share/sddm/themes/prologue/theme.conf.user`, which is kept across updates:

```ini
[General]
sahneSuresi=60
beklemeSuresi=40
saat=24
dil=tr
taraf=
vurgu=
hareketAzalt=false
```

| | |
|---|---|
| `sahneSuresi` | seconds between scenes, 0 to never change |
| `beklemeSuresi` | idle seconds before returning to the clock, 0 to stay |
| `saat` | clock format, 24 or 12 |
| `dil` | language, `tr` or `en` |
| `taraf` | text side, `sol` (left) or `sag` (right); empty follows the scene |
| `vurgu` | accent colour, `#rrggbb`; empty uses the scene's colour |
| `hareketAzalt` | true: no transitions, and the first frame instead of the video |

## Known limits

- The screen is black for a second or two between the boot screen and the login screen, while the display server starts.
- With an encrypted disk, the password prompt appears on top of the scene. Plymouth cannot draw Turkish letters that early; the system asks in English there anyway.
- There are no automated tests. Tried in a virtual machine: boot, wrong and correct password, shutdown, install, rollback, uninstall. The dracut and Debian `update-initramfs` paths are written but untested.
- The videos and pictures you use belong to their owners.

## Files

`giris/` SDDM theme (QML), `acilis/` Plymouth script, `araclar/` scripts that prepare the scenes and install them, `varsayilan/` bundled scene.

License: GPL-3.0-or-later. The Onest and Anton fonts come under the SIL Open Font License (`giris/yazi/`).
