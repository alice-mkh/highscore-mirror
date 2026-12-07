# Highscore

![Highscore game library](data/screenshots/library.png)

Highscore is a retro game emulation frontend focused on ease of use. It's a
successor to [GNOME Games](https://wiki.gnome.org/Apps(2f)Games.html).

It started out as a port of Games to GTK4 before being completely rewritten.
(See the `pre-rewrite` branch for the old codebase)

## Installing

Highscore is still in development and doesn't have a release on Flathub. It's
also not in the GNOME Nightly remote, because only core and Circle apps are
allowed to be there.

Instead, it can be installed from CI Flatpak builds, using the following scripts
in the `tools` directory:

- [`install-nightly.sh`](tools/install-nightly.sh) - download CI artifacts,
  create a `highscore-nightly` remote and install from it.
- [`update-nightly.sh`](tools/update-nightly.sh) - download updated CI
  artifacts and run `flatpak update`
- [`remove-nightly.sh`](tools/remove-nightly.sh) - delete the app and the
  remote

CI builds requires GNOME 51 platform. As such, the Flathub remote must be
present. If it's not, follow instructions at https://flathub.org/setup

All of the scripts can take `--user` or `--system` (or `-u` or `-s`)
parameters and pass them to `flatpak`.

For example, to install the app as system, run:

```bash
git clone https://codeberg.org/alice-m/highscore.git
cd highscore/tools
./install-nightly.sh --system
```

To update it, run:

```bash
cd highscore/tools
./update-nightly.sh --system
```

Note: the scripts only work on x86_64 and aarch64 machines, and require `curl`
to be installed.

## Cores

Highscore is using a custom API ([libhighscore](https://codeberg.org/alice-m/libhighscore))
and includes ports ("cores") of the following emulators:

- [bsnes](https://github.com/highscore-emu/bsnes)
- [Mednafen](https://github.com/highscore-emu/mednafen-highscore)
- [melonDS](https://github.com/highscore-emu/melonDS)
- [mGBA](https://github.com/highscore-emu/mgba)
- [Mupen64Plus](https://github.com/highscore-emu/mupen64plus-highscore)
- [Nestopia JG](https://gitlab.com/highscore-emu/nestopia)
- [ProSystem JG](https://gitlab.com/highscore-emu/prosystem)
- [SameBoy](https://github.com/highscore-emu/SameBoy)
- [Stella (7.0 and not latest due to upstream's extensive LLM use)](https://github.com/highscore-emu/stella/tree/highscore-stable)

The following cores are shipped separately as Flatpak extensions due to their
license:

- [Genesis Plus GX](https://github.com/highscore-emu/Genesis-Plus-GX)
- [PicoDrive](https://github.com/highscore-emu/picodrive)

**None of the cores are affiliated with the original emulator projects. If you
find an issue, please open it here or in the core repositories, not in the
upstream repositories**

## Credits

Highscore includes code from a variety of different sources:

### Video filters

The following shaders have been adapted for use as video filters in Highscore:

- Anti-Aliased: [AANN](https://github.com/hizzlekizzle/quark-shaders/tree/master/AANN.shader)
  by nyanpasu64 and wareya
- Blurry: [Bicubic](https://github.com/libretro/glsl-shaders/blob/master/cubic/shaders/bicubic.glsl)
  by Team XBMC and Stefanos A.
- Smooth: [xBRZ-freescale-multipass](https://github.com/libretro/slang-shaders/tree/master/edge-smoothing/xbrz/shaders/xbrz-freescale-multipass)
  by Hyllian
- TV: originally based on [Themaister's NTSC shader](https://github.com/libretro/slang-shaders/tree/master/ntsc/shaders/maister),
  completely rewritten over time
  - [Mega Drive/Genesis palette](https://github.com/ekeeke/Genesis-Plus-GX/issues/345#issuecomment-731610968)
    from BlastEm
  - [Sega Master System palette](https://docs.google.com/document/d/1MrPrSDpp6PmHPx45LzxTVJt2uCfl0MajA8GVtpWcois)
    by bfbiii
  - [PC Engine/TurboGrafx-16 palette](https://www.retrorgb.com/pc-engine-palette-improvements-the-amazing-people-behind-the-technology.html)
    (generated using [Kitrinx's tool](https://github.com/Kitrinx/TG16_Palette),
    [modified](https://github.com/highscore-emu/TG16_Palette) to output a 64×8 image)
- CRT: [crt-Cyclon](https://github.com/libretro/slang-shaders/blob/master/crt/shaders/crt-Cyclon.slang)
  by DariusG (modified to trim unused features, add support for interlacing, cropping
  overscan and better scaling)
  - The color matrix was taken from [zfast_crt_geo](https://github.com/Dogway/emulation-random/blob/master/RetroArch/Shaders/crt/zfast_crt_geo.glsl)
    by SoltanGris42 and Dogway
- Color LCD: [LCD Grid v2](https://github.com/libretro/slang-shaders/blob/master/handheld/shaders/lcd-cgwg/lcd-grid-v2.slang)
  by cgwg and hunterk (modified to optimize performance and support [vertical blurring for Game Gear](https://www.smspower.org/forums/18660-GameGearLCDBlurAndPossibleVariations))

The following shaders are used as part of other filters:

- [Response time](https://github.com/libretro/slang-shaders/blob/master/motionblur/shaders/response-time.slang)
  by Harlequin (part of monochrome LCD and color LCD filters)
- [Gaussian blur](https://github.com/libretro/slang-shaders/tree/master/blurs/shaders/gaussian_blur_filtering)
  by guest(r) (part of monochrome LCD filter)
- [LCD color correction shaders](https://pokefan531.tumblr.com/post/766008194709454848/handheld-lcd-shader-projects)
  by Pokefan531

### Game databases

- Atari 7800: [ProSystem JG](https://gitlab.com/jgemu/prosystem/)
- Nintendo 64: [Mupen64Plus-Core](https://github.com/mupen64plus/mupen64plus-core/)
- NES: [Nestopia JG](https://gitlab.com/jgemu/nestopia/)
- PlayStation: [PSX Datacenter](https://psxdatacenter.com/)

## License

Highscore is licensed under the GNU General Public License, version 3 or later

All trademarks, service marks, trade names, trade dress, product names and logos
are property of their respective owners. All company, product and service names
used in this product are for identification purposes only. Use of these names,
logos, and brands does not imply endorsement.

## Getting in touch

Matrix room: [#highscore:gnome.org](https://matrix.to/#/#highscore:gnome.org)

## Code of Conduct

When interacting with the project, the
[GNOME Code of Conduct](https://conduct.gnome.org/) applies.
