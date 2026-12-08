# Branding

The app follows the current **refetch.io**. Every brand value below says where
it came from, so the next rebrand can start from the same sources.

Sources, read on 2026-11-08 (tokens added on 2026-12-07 from `src/styles/app.css`
and `src/components/ui/*` in the web repo):

| Source | What it gave |
| --- | --- |
| `https://refetch.io/assets/app-*.css` (live) | Colour tokens for `:root` (light) and `.dark` |
| [`DESIGN.md`](https://github.com/refetch-io/refetch/blob/main/DESIGN.md) in refetch-io/refetch | Principles, type scale, radii, logo rules, copy rules |
| The live page's header `<svg viewBox="0 0 913 203">` | Logo mark and wordmark paths |
| `https://refetch.io/manifest.webmanifest`, `/icons/*.png`, `/og.png` | Icon treatment, tagline |
| `src/lib/constants.ts` in the web repo | Privacy policy link |

## Logo

- **Mark:** the circle with two arrows, `#4E1CB3` with white arrows, the same
  in every theme. Paths copied verbatim from the site's header SVG into
  `assets/brand/logo-mark.svg` and `assets/brand/logo-wordmark.svg`.
- **Wordmark:** `--logo-wordmark` on the live site: `#1D1D1F` light, `#FFFFFF`
  dark. The wordmark SVG uses `currentColor`, which `RefetchLogo`
  (`lib/core/widgets/refetch_logo.dart`) sets from the theme.
- **Not on purple.** DESIGN.md: "don't place the logo on purple backgrounds".
  So the launcher icon is the purple mark on white, like the site's own
  `maskable-512.png` and `apple-touch-icon.png`, replacing the old white arrows
  on `#5A00FF`.

> Note: DESIGN.md says the light wordmark is `#4e1cb3`, but the live CSS sets
> `--logo-wordmark: #1d1d1f` for light mode. The app follows the live site.
> The site's `og.png` and `favicon.png` also still use the old style (logo on
> purple, and `#5A00FF` in the favicon); the app follows DESIGN.md and the new
> PWA icons instead.

## Colour

From the live CSS (`ThemeExtension` `RefetchColors` in `lib/core/theme/app_theme.dart`):

| Token | Light | Dark | Used for in the app |
| --- | --- | --- | --- |
| `brand` | `#4E1CB3` | `#4E1CB3` | Filled buttons, FAB, tab indicator, logo |
| `brand-text` | `#4E1CB3` | `#9B7CF6` | `ColorScheme.primary`: links, accents, top-3 ranks |
| `brand-tint` | `#F3EEFF` | `#4E1CB3` @ 32% | Empty-state badge, AI summary callout |
| `bg` | `#F5F5F7` | `#0E0D13` | Scaffold, app bar, splash |
| `surface` | `#FFFFFF` | `#17161E` | Cards and the grouped story list |
| `surface-secondary` | `#F5F5F7` | `#1F1E28` | Nested areas |
| `label` | `#1D1D1F` | `#F3F2F7` | Titles and body text |
| `label-secondary` | `#6E6E73` | `#A9A7B5` | Supporting text |
| `label-tertiary` | `#86868B` | `#7A788A` | Meta rows, inactive icons |
| `label-quaternary` | `#AEAEB2` | `#4F4D5E` | Low ranks |
| `separator` | black @ 8% | white @ 7% | Hairlines between rows |
| `fill` | `#767680` @ 12% | white @ 7% | Secondary buttons, segmented track |
| `fill-secondary` | `#767680` @ 8% | white @ 4.5% | Inputs at rest, pressed rows on iOS |
| `fill-strong` | `#767680` @ 20% | white @ 12% | Pressed secondary buttons |
| `separator-strong` | black @ 14% | white @ 11% | `ColorScheme.outline` |
| `surface-raised` | `#FFFFFF` | `#23222D` | Elevated elements |
| `brand-pressed` | `#43169C` | `#43169C` | Pressed primary buttons |
| `thumb` | `#FFFFFF` | white @ 16% | Segmented control thumb |
| `glass` | white @ 72% | `#17161E` @ 66% | iOS large-title bar over content |
| `shadow-card` | two soft shadows | 1px white @ 4.5% ring | Cards and grouped lists |
| `up` / `up-tint` | `#16A34A` / `#E9F8EF` | `#30D158` / tint | Upvotes, switches |
| `down` / `down-tint` | `#DC2626` / `#FDEDED` | `#FF453A` / tint | Downvotes, errors |

`AppConfig.brandColor` is `#4E1CB3` (it was `#7C3AED`, the site's `brand-2`
gradient partner, before).

## Type

DESIGN.md › Typography and the live CSS `--font-display` / `--font-sans`:

- **Titles: Poppins** 600/700, the wordmark's typeface (`assets/fonts/Poppins-*.ttf`,
  from google/fonts, OFL).
- **Body: Inter** 400/500/600/700 on Android, Windows and Linux
  (`assets/fonts/Inter-*.ttf`, Inter 4.1 from rsms/inter, OFL). On iOS and
  macOS the app uses the system font, as the site does through `-apple-system`.
- The scale (large-title 34 … footnote 13) maps onto Material's `TextTheme` in
  `AppTheme._textTheme`. Counters use tabular figures.
- Both licences are registered with `LicenseRegistry` (`lib/main.dart`).

## Shape and iconography

- Card radius 20 (`rounded-card`), control radius 12 (`rounded-control`),
  pill buttons (`rounded-full`).
- Stories sit in one rounded grouped list with inset hairlines (DESIGN.md:
  "Grouped, not boxed"); ranks on Top and Show, the first three in brand.
- Icons: each platform's own set, as in Beep: Cupertino (SF Symbols style) on iOS, Material elsewhere (`AppIcons`).
- Inputs follow the site's `Input`: `fill-secondary` at rest, the surface and a
  `brand` @ 40% border when focused; labels above them follow `Field`
  (footnote, semibold, `label-secondary`). Section captions follow
  `SectionLabel` (caption-1, semibold, uppercase, `label-tertiary`).

## Native patterns

The layout and controls follow the patterns of Appwrite's Beep app
(github.com/appwrite/beep), with Refetch's tokens above: 4–32 spacing steps
(`AppSpace`), 50pt pill buttons, inset grouped settings sections, large titles
and a segmented control for the feed tabs on iOS, Material 3 tabs, FAB and
predictive back on Android, the platform's own pull to refresh, switches,
dialogs and sheets, haptics on votes, tabs, switches and refresh, and a 680
reading column on tablets. No Beep or Appwrite colours, fonts or marks are used.

## Voice

DESIGN.md › Copy: short plain sentences, no em dashes in the interface. Empty
states follow the site's pattern: icon, one-line title, one sentence, at most
one action. AI summaries are labelled in words ("Summary, generated by AI").
Tagline: "The front page for builders" (manifest and page title).

## Regenerating the art

```bash
pip install resvg_py pillow
python tool/render_brand_assets.py      # icon, adaptive/monochrome, splash, Play icon + feature graphic
dart run flutter_launcher_icons         # platform launcher icons
dart run flutter_native_splash:create   # launch screens
```

`flutter_launcher_icons` 0.14.4 rewrites
`ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` in
`ios/Runner.xcodeproj/project.pbxproj` to `AppIcon`; revert that hunk.

Store screenshots in `android/fastlane/metadata/android/en-US/images/phoneScreenshots/`
are taken from the running app on a phone (1080x2340).
