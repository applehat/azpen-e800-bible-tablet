# Azpen E800 Bible tablet

The Azpen E800 is an inexpensive 8-inch Android tablet sold as a "Bible tablet". This repository turns one into a good Bible: it opens straight to [Lectern](https://github.com/solafide-dev/lectern), a free Bible reader made to be smooth on older hardware, and everything that has no use on it is out of the way.

There is no root and no change to the firmware. One script does it, and the same script puts everything back.

## Why

The hardware is fine for reading, but the software gets in the way. The Bible app it comes with is the Home screen, and beside it are updaters that have no network to use, the factory's test apps, a QR scanner with no camera, and buttons for Wi-Fi and Bluetooth that do nothing. Larger Bible apps run, but not well: one took 8 to 9 seconds to open here and was late with most of its frames while scrolling.

## What changes

| Before | After |
| --- | --- |
| Opens to the maker's Bible app | Opens to Lectern, at start-up and with the Home button |
| Maker's Bible app, three updaters, five test apps and a QR scanner | Turned off, not deleted |
| Buttons under the brightness slider: Internet, Bluetooth, Auto-rotate, Screen record, QR code, Data Saver | Sound, Night Light, Extra dim |
| Lock screen to swipe away | None |
| Android's animations at full length | Half length |
| Clock wrong, with no network to set it | Set from your computer |

![The pull-down: a brightness slider, with Sound, Night Light and Extra dim under it](docs/pull-down.png)

Android has no Sound button of its own, so a very small helper app (`src/`) adds one that shows the volume slider.

The other apps and Android's settings are still there, in Lectern under **Settings**, **Apps and Android settings**.

## Use

You need:

- the tablet, connected by USB with USB debugging turned on and your computer allowed;
- the Android SDK (platform-tools, build-tools and one platform) and a JDK;
- `bash`. On Windows, Git Bash works.

```sh
./setup.sh                  # set the tablet up; downloads Lectern if it is not there
./setup.sh lectern.apk      # the same, with a Lectern you have
./setup.sh --undo           # put the original setup back
```

`--undo` leaves Lectern installed, so that any Bibles you added to it are kept. Setup can be run again at any time, for example to set the clock.

## The tablet

Android 13, Allwinner `ceres` (4 cores, 1.46 GHz), PowerVR GE8300, 2 GB of memory, 800×1280.

- **Wi-Fi and Bluetooth:** the software is there, but both fail when turned on. The chip is probably not fitted.
- **Camera:** none found.
- **Boot logo:** it can't be changed this way. It is in a read-only part of the system that is checked at every start, and the bootloader is locked.

Measured on it:

| | Lectern | Literal Word 4.4.9 |
| --- | --- | --- |
| Opens in | 0.8 to 1 s | 8 to 9 s |
| Late frames while scrolling | 0 to 1 of about 300 | 67 to 91% |

This has been run on one E800. On another tablet, `FORCE=1 ./setup.sh` skips the model check, but read the list of apps in the script first. To make a Bible tablet from something else, [Lectern's own README](https://github.com/solafide-dev/lectern#make-a-bible-tablet) is the better start.

## License

MIT; see [LICENSE](LICENSE). Not connected with Azpen.
