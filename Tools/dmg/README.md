# The DMG window

What people see when they open `SimpleDock.dmg` or `SimpleDock-Intel.dmg`: one violet window with "Drag SimpleDock to Applications" at the top, and one frosted card under it holding SimpleDock on the left, Applications on the right and a dotted arrow between them. No glow and no second line of words (2026-12-20, from the owner's App Design Lingo: glassy, never glossy).

![The install window](../../Documentation/media/install.png) `./build.sh --dmg` makes it; to pack any build by hand:

```sh
Tools/dmg/make-dmg.sh "build/SimpleDock.app" build/SimpleDock-test.dmg
```

- `background.swift` draws the art at 1x and 2x (660 x 400 pt). `make-dmg.sh` renders it on every build and joins both sizes into one TIFF (`tiffutil -cathidpicheck`), so no picture is checked in.
- The DMG is LZMA (`ULMO`): 11% smaller than LZFSE, and it opens on macOS 10.15 or later.
- `settings.py` is the window for [dmgbuild](https://github.com/dmgbuild/dmgbuild): size, 128 pt icons, 13 pt names, where each icon sits, no toolbar or sidebar, the app's icon on the disk. `make-dmg.sh` installs dmgbuild (pinned) into `build/dmgtools` the first time.
- `make-dmg.sh` checks that the app inside the DMG still passes `codesign --verify --deep --strict`.

## Changing the art

- Icon positions live in both `settings.py` (`icon_locations`) and `background.swift` (`app`, `applications`): change them together.
- Finder writes the icons' names itself and a DMG can't choose their color. On this Mac (macOS 27, dark mode, 2026-12-07) they came out black; other versions may use white in dark mode. The card's fill from the band under the icons (y 262) down is one violet, #6E62EE, at 4.6:1 against black and 4.5:1 against white. Keep it flat there.
- The window is 432 pt tall for 400 pt of art: Finder's title bar takes 32. Someone with the path bar on for every window gets it here too (Finder ignores the DMG's setting), covering the bottom 28 pt, so nothing goes there.
- The white title needs 3:1 on what's behind it (4.4:1 now); the arrow 3:1 (4.2:1 or more).
- Look at it in a real Finder window, in light and dark mode, before releasing: `open build/SimpleDock-test.dmg`.
