# Highscore TV filter

This filter provides TV signal emulation, aiming for a compromise between
accurate visuals and good performance on low-end GPUs.

Features:

- Supports RF, composite, S-Video and RGB signal
- Somewhat accurate looking composite artifacts for every supported platform
  - Supports artifact colors on Atari 7800 and PC Engine
- Supports both NTSC and PAL
- Handles color bleeding on the edges even with cropped overscan
- RF noise reacts to the game's audio
- Configurable brightness, contrast, saturation and tint
- Configurable sharpness (edge enhancement)
- Still runs on low-end hardware such as my laptop with a 2020 iGPU

Caveats:

- Y/C separation is done using notch/bandpass filters and not a comb filter.
  There's a simple comb filter for removing Hanover bars for PAL, but that's it
- I'm not confident about the colorburst on PSX
- RF is simply composite with added noise and color bleeding
- Component signal is not available since it looks basically identical to RGB

## Credits

Originally based on [Themaister's NTSC shader](https://github.com/libretro/slang-shaders/tree/master/ntsc/shaders/maister),
and completely rewritten over time.

Color correction:
- [Mega Drive/Genesis](https://github.com/ekeeke/Genesis-Plus-GX/issues/345#issuecomment-731610968)
  from BlastEm
- [Sega Master System](https://docs.google.com/document/d/1MrPrSDpp6PmHPx45LzxTVJt2uCfl0MajA8GVtpWcois)
  by bfbiii
- [PC Engine/TurboGrafx-16](https://www.retrorgb.com/pc-engine-palette-improvements-the-amazing-people-behind-the-technology.html)
  (generated using [Kitrinx's tool](https://github.com/Kitrinx/TG16_Palette),
[modified](https://github.com/highscore-emu/TG16_Palette) to output a 64×8 image)

## Porting

If you're porting this filter to RetroArch or other shader APIs, there are a few
caveats.

### Platform and region

This filter relies on the frontend reporting the current platform (e.g. NES,
Mega Drive etc) and region (NTSC/PAL). These will need to be converted into
settings. This is used to apply platform-specific color correction (Mega Drive,
SMS, PC Engine) and luma/chroma preprocessing (determines the amount of
artifacting).

### Colorburst

In Highscore the cores provide the colorburst information for every field:
chroma cycle length in pixels, per-line and per-frame offsets, as well as whether
the V phase changes from field to field in PAL (encoded as the integer part of
the field offset). I suggest to handle this together with platform/region
settings.

Here are typical colorburst sequences for currently supported platforms:

<table>
  <tr>
    <th>Platform</th>
    <th>Region, mode</th>
    <th>Values</th>
    <th>Comments</th>
  </tr>
  <tr>
    <td rowspan="1">Atari 2600</td>
    <td>NTSC, PAL</td>
    <td>(1, 0, 0)</td>
    <td>Field offset may be 0, 1 or alternate between them depending on how many lines the game outputs.</td>
  </tr>
  <tr>
    <td rowspan="2">Atari 7800</td>
    <td>NTSC</td>
    <td>(2, 0, 0)</td>
    <td>Assumes 320px mode, since most emulators will always output 320 and just double pixels for the 160 mode. <a href="https://www.youtube.com/watch?v=qHfC0gwkW4k">Supports stable artifact colors in 320 mode</a>. Can also disable color entirely.</td>
  </tr>
  <tr>
    <td>PAL</td>
    <td>(2, 0, 0)<br/>(2, 0, 1)</td>
    <td>V phase alternates between fields <a href="https://7800.8bitdev.org/index.php/7800_Software_Guide#Display">since it outputs 313 number of lines</a>.</td>
  </tr>
  <tr>
    <td rowspan="4">Mega Drive, 32X</td>
    <td>NTSC, 320px</td>
    <td>(15/8, 0, 1/2)</td>
    <td rowspan="2">Offset can be 1/2 or 0 depending on the model.</td>
  </tr>
  <tr>
    <td>NTSC, 256px</td>
    <td>(3/2, 0, 1/2)</td>
  </tr>
  <tr>
    <td>PAL, 320px</td>
    <td>(3/2, 0, 0)<br>(3/2, 0, 1)</td>
    <td rowspan="2">V phase changes only after even fields whn interlaced.</td>
  </tr>
  <tr>
    <td>PAL, 256px</td>
    <td>(6/5, 0, 0)<br>(6/5, 0, 1)</td>
  </tr>
  <tr>
    <td rowspan="2">NES</td>
    <td>NTSC</td>
    <td>(3/2, -1/3, 0/3)<br/>(3/2, -1/3, 1/3)</td>
    <td>Sometimes alternates between 0/3 and 2/3 instead, or in games like Battletoads and Battletoads & DD between 0/1, 1/3, 2/3. In general it can unpredictably change mid-game, like FDS BIOS intro causes it to loop like in Battletoads a few times.</td>
  </tr>
  <tr>
    <td>PAL</td>
    <td>(6/5, -1/6, 0)</td>
    <td>Phase doesn't alternate.</td>
  </tr>
  <tr>
    <td rowspan="4">Super NES</td>
    <td>NTSC, 256px</td>
    <td>(3/2, -1/3, 0/3)<br/>(3/2, -1/3, 1/3)</td>
    <td rowspan="4">When interlaced, phase only rotates after even fields.</td>
  </tr>
  <tr>
    <td>NTSC, 512px</td>
    <td>(3, -1/3, 0/3)<br/>(3, -1/3, 1/3)</td>
  </tr>
  <tr>
    <td>PAL, 256px</td>
    <td>(6/5, -1/6, 0)</td>
  </tr>
  <tr>
    <td>PAL, 512px</td>
    <td>(12/5, -1/6, 0)</td>
  </tr>
  <tr>
    <td rowspan="3">Nintendo 64</td>
    <td>NTSC</td>
    <td>(17/5, 1/2, 0/2)<br/>(17/5, 1/2, 1/2)</td>
    <td rowspan="2">Assumes 640px width output.</td>
  </tr>
  <tr>
    <td>NTSC (interlaced)</td>
    <td>(17/5, 1/2, 0/4)<br/>(17/5, 1/2, 3/4)<br/>(17/5, 1/2, 2/4)<br/>(17/5, 1/2, 1/4)</td>
  </tr>
  <tr>
    <td>PAL</td>
    <td>(14/5, 3/4, 1)<br/>
        (14/5, 3/4, 0.285714)<br/>
        (14/5, 3/4, 1.482143)<br/>
        (14/5, 3/4, 0.767857)<br/>
        (14/5, 3/4, 1.964286)<br/>
        (14/5, 3/4, 0.25)<br/>
        (14/5, 3/4, 1.535714)<br/>
        (14/5, 3/4, 0.732143)<br/>
        (14/5, 3/4, 1.017857)<br/>
        (14/5, 3/4, 0.214286)<br/>
        (14/5, 3/4, 1.5)<br/>
        (14/5, 3/4, 0.785715)<br/>
        (14/5, 3/4, 1.982143)<br/>
        (14/5, 3/4, 0.267857)<br/>
        (14/5, 3/4, 1.464286)<br/>
        (14/5, 3/4, 0.75)<br/>
        (14/5, 3/4, 1.035715)<br/>
        (14/5, 3/4, 0.232143)<br/>
        (14/5, 3/4, 1.517858)<br/>
        (14/5, 3/4, 0.714286)
    </td>
    <td>Heavily varies per game, see <a href="https://n64brew.dev/wiki/Video_Interface">VI documentation</a> for how exactly it's calculated. The sequence here is an example with default leap values listed there.</td>
  </tr>
  <tr>
    <td rowspan="3">PC Engine</td>
    <td>256px</td>
    <td>(3/2, 1/2, 1/4)<br/>(3/2, 1/2, 3/4)</td>
    <td rowspan="3">Games can toggle whether phase alternates between fields or disable color entirely, <a href="https://datacrystal.tcrf.net/wiki/VDC_Programmers_Reference_(Turbo-Grafx_16)#$0400_-_CR_-_Control_Register">see VDC CR register docs</a>. 341px mode has stable artifact colors.</td>
  </tr>
  <tr>
    <td>341px (really 341⅓)</td>
    <td>(2, 1/2, 1/4)<br/>(2, 1/2, 3/4)</td>
  </tr>
  <tr>
    <td>512px</td>
    <td>(3, 1/2, 1/4)<br/>(3, 1/2, 3/4)</td>
  </tr>
  <tr>
    <td rowspan="4">PlayStation</td>
    <td>NTSC</td>
    <td>(w*3/512, 1/2, 0/2)<br/>(w*3/512, 1/2, 1/2)</td>
    <td rowspan="4">Cycle length is calculated from the current width (w). Possible values: 256px, 320px, 384px, 512px, 640px. Unverified.</td>
  </tr>
  <tr>
    <td>NTSC (interlaced)</td>
    <td>(w*3/512, 1/2, 0/4)<br/>(w*3/512, 1/2, 1/4)<br/>(w*3/512, 1/2, 2/4)<br/>(w*3/512, 1/2, 3/4)</td>
  </tr>
  <tr>
    <td>PAL</td>
    <td>(w*3/640, 1/4, 0/4)<br/>(w*3/640, 1/4, 1/4)<br/>(w*3/640, 1/4, 2/4)<br/>(w*3/640, 1/4, 3/4)</td>
  </tr>
  <tr>
    <td>PAL (interlaced)</td>
    <td>(w*3/640, 1/4, 0/8)<br/>(w*3/640, 1/4, 1/8)<br/>(w*3/640, 1/4, 2/8)<br/>(w*3/640, 1/4, 3/8)<br/>(w*3/640, 1/4, 4/8)<br/>(w*3/640, 1/4, 5/8)<br/>(w*3/640, 1/4, 6/8)<br/>(w*3/640, 1/4, 7/8)</td>
  </tr>
  <tr>
    <td rowspan="2">Sega Master System</td>
    <td>NTSC</td>
    <td>(3/2, 0, -1/6)</td>
    <td>Non-0 offset so that <a href="https://www.youtube.com/watch?v=qLWZoEgjNnU">the Shinobi warehouse effect</a> looks right.</td>
  </tr>
  <tr>
    <td>PAL</td>
    <td>(6/5, 0, 0)<br/>(6/5, 0, 1)</td>
    <td>Outputs <a href="https://segaretro.org/Sega_Master_System/Technical_specifications">313 lines</a> so alternates V phase between fields.</td>
  </tr>
  <tr>
    <td rowspan="2">SG-1000</td>
    <td>NTSC</td>
    <td>(3/2, 0, 0)</td>
    <td>Same as SMS, but without the offset.</td>
  </tr>
  <tr>
    <td>PAL</td>
    <td>(6/5, 0, 0)<br/>(6/5, 0, 1)</td>
    <td>I don't know how its PAL output looks like, but <a href="https://segaretro.org/SG-1000#Technical_specifications">the specs</a> look identical to SMS.</td>
  </tr>
  <tr>
    <td rowspan="4">Sega Saturn</td>
    <td>NTSC</td>
    <td>(w*3/512, 1/2, 0/2)<br/>(w*3/512, 1/2, 1/2)</td>
    <td rowspan="4">Cycle length is calculated from the current width (w). Possible values: 320px, 341px, 640px, 704px. Unverified.</td>
  </tr>
  <tr>
    <td>NTSC (interlaced)</td>
    <td>(w*3/512, 1/2, 0/4)<br/>(w*3/512, 1/2, 1/4)<br/>(w*3/512, 1/2, 2/4)<br/>(w*3/512, 1/2, 3/4)</td>
  </tr>
  <tr>
    <td>PAL</td>
    <td>(w*3/640, 1/4, 0/4)<br/>(w*3/640, 1/4, 1/4)<br/>(w*3/640, 1/4, 2/4)<br/>(w*3/640, 1/4, 3/4)</td>
  </tr>
  <tr>
    <td>PAL (interlaced)</td>
    <td>(w*3/640, 1/4, 0/8)<br/>(w*3/640, 1/4, 1/8)<br/>(w*3/640, 1/4, 2/8)<br/>(w*3/640, 1/4, 3/8)<br/>(w*3/640, 1/4, 4/8)<br/>(w*3/640, 1/4, 5/8)<br/>(w*3/640, 1/4, 6/8)<br/>(w*3/640, 1/4, 7/8)</td>
  </tr>
</table>

### Overscan

Highscore always draws the overscan area and then crops it at the end. This
filter relies on that behavior to have background-colored edges on platforms
like Mega Drive.

### Deinterlacing

Highscore always knows whether the current field is even, odd, or the output is
progressive, and the filter assumes that fields are presented one at a time (bob
deinterlacing). To apply any other deinterlacing method, it needs to be done
after the finalize pass.

### RF noise

Highscore allows filters to read the current audio levels, and RF noise
alternates between random noise and rolling diagonal bars depending on it. This
feature will likely have to be removed entirely.

### Nintendo 64

The filter expects the native 640x240 resolution for N64 (640x288 for PAL),
which is rarely available for some reason. ParaLLEl-RDP outputs a 640x480 image,
stretching it vertically, and GLideN64 upscales the game to 640x480 by default;
neither of these options will look right.

GLideN64 in 320x240 will look passable (provided the chroma cycle length is
divided by 2), but it will break whenever the game switches to interlaced
output, such as in Bombers' Notebook in Majora's Mask.

## Reference footage

### Atari 2600

- https://www.youtube.com/watch?v=TRU33ZpY_z8

### Atari 7800

- https://www.youtube.com/watch?v=qHfC0gwkW4k
- https://www.youtube.com/watch?v=VhROjEIFWd0
- https://www.atari7800.org/screenshots/Tower_Topplerscreen.htm

### Mega Drive

- https://www.youtube.com/watch?v=j-G02cjXpZ0
- https://www.youtube.com/watch?v=RaE9Lc5x7-4
- https://nerdlypleasures.blogspot.com/2015/03/the-case-for-composite.html
- https://www.chrismcovell.com/gotRGB/rgb_compare2.html
- https://www.youtube.com/watch?v=creDKP43oCI (Shinobi SMS on MD)
- https://www.youtube.com/watch?v=NS6JCeNcwic&t=241s

### Mega Drive 32X

- https://www.youtube.com/watch?v=akqTMnm1v54
- https://www.youtube.com/watch?v=RH_TcjpKdqo
- https://www.youtube.com/watch?v=XzFN9t4Z9X4&t=18s

### NES

- https://www.chrismcovell.com/gotRGB/rgb_compare.html
- https://www.youtube.com/watch?v=Fn3lDbNAGak
- https://www.youtube.com/watch?v=U--Wl_iuS5A
- https://www.youtube.com/watch?v=WtZ0VYZ-YXA
- https://www.youtube.com/watch?v=Sk8_Eu4bhgg (has a comb filter)

### Super NES

- https://www.chrismcovell.com/gotRGB/rgb_compare.html
- https://nerdlypleasures.blogspot.com/2015/03/the-case-for-composite.html
- https://www.youtube.com/watch?v=qBD4fXfMtyw

### Nintendo 64

- https://www.youtube.com/watch?v=xD4cHynWxaM

### PC Engine

- https://www.chrismcovell.com/gotRGB/rgb_compare.html
- https://www.youtube.com/watch?v=g51QqurGqg0

### PlayStation

- https://www.youtube.com/watch?v=-4CnjzQ3GiQ

### Sega Master System

- https://www.chrismcovell.com/gotRGB/rgb_compare.html
- https://www.youtube.com/watch?v=qLWZoEgjNnU
- https://www.youtube.com/watch?v=59h9Io5y7ro
- https://www.youtube.com/watch?v=ZKxLR3Wu1XI

### SG-1000

- https://www.youtube.com/watch?v=qwDCS0nfsuI
- https://www.youtube.com/watch?v=jyiZQh-tyso

### Sega Saturn

- https://www.youtube.com/watch?v=f_OchOV_WDg&t=1150
- https://www.youtube.com/watch?v=5SqoPKwTdXI
