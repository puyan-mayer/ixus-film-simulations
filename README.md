# IXUS Film Simulations

Free film simulations for the **Canon IXUS 85 IS / PowerShot SD770 IS**: eleven film looks, grain and bloom inside the camera's own menu. The photos are finished straight out of camera (SOOC), with no editing.
Every photo is saved twice: as a developed JPG and as an untouched RAW file (DNG).

The software runs from the memory card. It writes nothing into the camera's own memory. Put in another card and you have the original camera again.

[Deutsche Anleitung](README.de.md) · [Animated guide](https://puyan.de/ixus-film-simulations/)

> Sample images coming soon.

## What it does to a photo

- **Soft highlights.** With a film selected, the camera exposes up to one stop less and brightens the picture again while developing. Bright areas roll off gently, like on film, instead of turning into hard white. The RAW file is that much darker, so raise the exposure by about one stop if you edit it.
- **Red eyes.** After a flash the camera looks for red pupils and darkens them in the JPG. This adds one to three seconds.
- **Settings in the file.** Film, grain and bloom are written into the JPG, in the metadata field "User Comment".

With My Colors off, nothing of this happens.

## Set it up

You need the camera, an SD or SDHC card with 4 to 32 GB, and a computer with a card reader.

1. **Check the camera.** The front must say IXUS 85 IS or PowerShot SD770 IS. Other models do not work.
2. **Copy everything off the card.** The next steps erase it completely.
3. **Download the card file** from the [latest release](https://github.com/puyan-mayer/ixus-film-simulations/releases/latest). Do not unpack it.
   - 4 or 8 GB card: `ixus85-film-simulations-4gb.img.xz`
   - 16 or 32 GB card: `ixus85-film-simulations-16gb.img.xz`
4. **Write it to the card** with the free [balenaEtcher](https://etcher.balena.io/): **Flash from file** (the download), **Select target** (the SD card), **Flash!** Make sure the drive you pick is really the SD card. If Windows offers to format the card afterwards, click Cancel.
5. **Slide the lock on the card down to Lock.** The camera only starts the film simulations from a locked card. It can still save photos.
6. **Insert the card and switch the camera on.** Set the mode switch to taking photos, press FUNC./SET and choose **Manual** instead of Auto, because Auto hides the colour settings. The name of the film then appears at the top of the screen.
7. **Press FUNC./SET** and go once through the three entries:
   - Film, where My Colors used to be
   - Bloom (off, normal, strong), where light metering used to be
   - Grain (off, normal, strong), where compression used to be
8. **Take a photo.** Developing takes about eight seconds, with flash up to twelve. Wait until the film strip on the screen is gone before you switch off or take out the card.

Your photos are on the drive called `FOTOS`. Leave the small drive `START` alone, it holds the program.

## Films

| | Name in the menu | Replaces |
|---|---|---|
| <img src="docs/icons/ekt.png" width="34" alt=""> | Kodak Ektar 100 | Vivid |
| <img src="docs/icons/160.png" width="34" alt=""> | Kodak Portra 160 | Neutral |
| <img src="docs/icons/k64.png" width="34" alt=""> | Kodachrome 64 | Sepia |
| <img src="docs/icons/bw.png" width="34" alt=""> | B&W Film 400 | B/W |
| <img src="docs/icons/vel.png" width="34" alt=""> | Fuji Velvia 100 | Positive Film |
| <img src="docs/icons/400.png" width="34" alt=""> | Kodak Portra 400 | Lighter Skin Tone |
| <img src="docs/icons/gld.png" width="34" alt=""> | Kodak Gold 200 | Darker Skin Tone |
| <img src="docs/icons/pro.png" width="34" alt=""> | Fuji Pro 400H | Vivid Blue |
| <img src="docs/icons/sup.png" width="34" alt=""> | Fuji Superia 400 | Vivid Green |
| <img src="docs/icons/max.png" width="34" alt=""> | Kodak UltraMax 400 | Vivid Red |
| <img src="docs/icons/250.png" width="34" alt=""> | Kodak Vision3 250D | Custom Color |

With My Colors off you get Canon's normal picture. The icons are drawn for this project.

## If something goes wrong

- **The camera says the card is locked:** the start file is missing or damaged. Repeat steps 3 to 5.
- **The camera switches off or blinks at start:** it probably has another firmware. The software is made for 1.00A and also accepts 1.00B. To check: slide the lock up, switch to playback, hold FUNC./SET and press DISP.
- **No film names in the menu:** the camera is in Auto mode. Films are also not available for video.
- **Do not format the card in the camera.** That removes the film simulations. Use the camera's erase function to delete photos.
- **Coloured dots that are always in the same place:** single pixels of the sensor are worn out, which is common at this age. Write their positions in the RAW file into a text file `PIXEL.TXT` in the folder `CHDK` on `FOTOS`, one `x y` per line, up to 64. The camera then fills them from their neighbours when it develops a film.
- **Using the camera without the film simulations:** use another card. With the lock slid up, this card also starts the normal camera, but only the 64 MB of `START` are available for photos.

Tested on one camera, with firmware 1.00A. You use it at your own risk, without warranty.

## Build it yourself

This is a patch for [CHDK](https://github.com/strobecat/chdk). The exact version is in `firmware/CHDK-COMMIT`. Inside the source the project still has its working title, FilmCam.

```bash
firmware/build.sh
```

builds the program with Docker and copies it to `card/`.

```bash
films/make-profiles.sh
```

calculates the film profiles again (only needed to change a film).

```bash
tools/make-card-image.sh 3800000000 ixus85-film-simulations-4gb.img.xz
```

makes the card image (macOS), and `tools/check-card-image.sh` checks it.

| Folder | Content |
|---|---|
| `card/` | the finished files, exactly as on the card |
| `firmware/` | patch and build script |
| `films/` | data and script for the four films made for this project |
| `tools/` | card image |

## Credits and licences

You may use, change and share this project, also commercially. If you share it, keep the credits, use the same licences and offer the source code. Your photos belong to you, the licences do not apply to them.

- [CHDK](https://chdk.fandom.com/wiki/CHDK) by its many authors, GPL 2
- [CHDK film simulation](https://github.com/younes-mahfoudi/chdk-film-simulation) by Younes Mahfoudi: camera module GPL 2, PC tools GPL 3
- Film data from [spektrafilm](https://github.com/andreavolpato/spektrafilm) by Andrea Volpato, CC BY-SA 4.0

Accordingly: camera program (`firmware/`, `tools/`, the binaries in `card/`) GPL 2, `films/*.sh` and `films/*.py` GPL 3, film profiles (`*.FLM`, `films/*.json`) CC BY-SA 4.0. Full texts are in `licenses/`, and on every card in `FOTOS/CHDK/LICENSES/`. The black-and-white film uses a generic curve, not data from one product.

What was changed in the profiles (by Puyan Mayer, 2026): the published film data was converted into tables for this camera's sensor. For Kodachrome 64 and Vision3 250D, the grey balance was also moved closer to neutral.

This is an independent hobby project, not connected with Canon, Kodak or Fujifilm. The names only describe which film a look is based on.
