# Brand

SimpleDock looks back to the first desktop computers: a lavender tabbed folder with a face in square pixels. It's drawn with today's glass, in bold colour.

![The icon in Default, Dark, Clear and Tinted, then at 64, 32 and 16 px](media/brand-icon.png)

## Name

**SimpleDock**: one word, capital S and D. Never "Simple Dock", "Simpledock" or "SD". Before 1.5 the app was called Dock Buddy (Documentation/DECISIONS.md, 2026-12-16).

The face is still called **Buddy**, but only in code and in these docs. People see the face, not the name.

## Icon

`Resources/AppIcon.icon` is an Icon Composer document with three layers on a violet fill:

| Layer | What | Glass |
|---|---|---|
| face | Two eyes and a smile in 34 pt square pixels, ink `#111111` | No: it stays flat and sharp |
| front | The folder's front, 720 × 452, radius 64, `#F2F0FF` to `#D8D5FF` | Yes, with a soft shadow |
| back | The folder's back and its tab on the left, `#D9D6FF` to `#BDB8FF` | Yes |
| fill | Violet, `#7366FA` at the top to `#4533CC` at the bottom | |

- `Tools/icon/make_icon.py` holds the geometry and colours: change them there and run it. It writes `Resources/AppIcon.icon` and renders these PNGs: `Documentation/media/icon.png`, `brand-icon.png`, `website/public/assets/icon*.png`, `website/public/apple-touch-icon.png` and `Tools/video/assets/icon.png`.
- The link preview, `website/public/assets/og.png`, comes from `swift website/tools/og.swift`: run it after the icon or the light screenshot changes.
- macOS draws the Dark, Clear and Tinted versions from these layers. Check all six with `ictool` (the command is in `apple-ios-design:app-icon-craft`) before you change a layer.
- Leave it plain. No text, no drawn shine, and no second colour on the face.

## The face

The welcome and the "Your Dock is updated" pill show the same face as the icon (`Sources/SimpleDock/Buddy.swift`), drawn on the icon's 1024 pt grid.

- It's built from square pixels only. The eyes are 2 × 3 pixels and the smile is one row with its corners raised one pixel.
- Its eyes follow the pointer half a pixel at a time, so they always stay on the grid. It blinks every few seconds, and when the Dock updates it closes its eyes into one-pixel lines and hops.
- Under Reduce Motion it doesn't move.
- It always sits on the tabbed folder, never inside a drawing of a computer.
- In the app the folder's lavenders are a step deeper than the icon's (`#A9A3FF` back, `#E4E1FF` to `#C3BEFF` front), because it sits on a white window there instead of the violet tile.

## Colour

| Role | Value | Use |
|---|---|---|
| Violet | `#7366FA` → `#4533CC` | The icon's tile and brand art |
| Lavender | `#F2F0FF`, `#D8D5FF`, `#BDB8FF` | The folder, and only the folder |
| Ink | `#111111` (`#141414` on the website) | The face and all text |
| Accent | Violet `#5B4FE6`, white text on it (5.7:1) | Actions only: Download, the main button, the CTA band. Text in violet is `#4F43D9` in light mode (6.7:1) and `#A59DFF` in dark mode (8.3:1) |
| DMG window | `#8174F6` → `#6E62EE` → `#5B4FE6` | The download window. The band under the icons, `#6E62EE`, holds black and white names at 4.5:1 or more |

In the app the accent is the system's own, which people choose themselves.

Folder looks (Glass, Paper, Graphite and the colours) belong to the people who use the app. They aren't brand colours.

## Type

- In the app: the system font only, at the system's text styles.
- On the website: headings in Archivo, which the site hosts itself, and body text in the system font.
- Don't use an old bitmap system font, or a copy of one. The pixel look stays in the face.

## Glass

All glass goes through the small kit in `Sources/SimpleDock/Compat.swift`. On macOS 26 it gives Liquid Glass, and before 26 a frosted stand-in. Don't call `glassEffect` or a material anywhere else.

| Use | Call |
|---|---|
| Something floating over content: a pill or a name tag | `.glassSurface(in:)`, plus `interactive: true` when it reacts to the pointer |
| The Dock preview and what stands in for it | `.dockSurface(in:)` |
| The one main action of a place | `.prominentButton()` |
| Other buttons | `.glassButton()`, or `.roundGlassButton()` for one icon |
| Glass shapes that sit close together | Wrap them in `GlassGroup` so they blend |

Glass goes only on controls and things that float. Content (folders, apps, lists) sits on plain surfaces.

## Words

`Documentation/WORDS.md` holds the word list, and `.copy-lint.json` enforces it. Use short titles and three-word labels, with no hype. Don't name other companies' products in text people see.

## Leave out

- Any maker's logo, its striped colours or its fonts.
- The face on a computer shape, a startup screen or a floppy disk.
- Pixel art anywhere other than the face.
