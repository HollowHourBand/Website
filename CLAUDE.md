# Hollow Hour website

Official website for **Hollow Hour**, a progressive metal band from the outskirts of
Copenhagen, Denmark. Static HTML/CSS/JS site, hosted from the GitHub repo
`HollowHourBand/Website` (branch `main`).

## How the site works

- **No build step, no Node/Python.** The machine has neither installed. Everything is
  plain files; `index.html` can even be opened directly from disk.
- `index.html` lists `<div data-section="...">` placeholders in page order.
  `js/main.js` replaces each with the matching section from `sections/<name>/<name>.js`
  (each registers `{ render(content), init(el, content) }` via `Sections.register`).
  Each section has its own `.css` next to it. Shared tokens/buttons/rules: `css/base.css`.
- **All text and data live in `content/content.js`** (`window.SITE_CONTENT`). The band
  edits this file by hand, so keep it simple and well commented. New content should
  go there, not hard-coded into section files.
- Scripts are classic `<script>` tags (not ES modules) so the site works from `file://`.
  Escape all content with `esc()` from `js/core.js`.
- **Design preview:** `js/designs.js` (loaded at the end of `<head>`) adds a bar
  for comparing alternative looks. It is shown only when the address has `?designs`
  or `?design=<id>` (remembered per device in localStorage until the bar's × is
  clicked); normal visitors always get the original design. Each alternative is
  one CSS file in `css/designs/<id>.css` that overrides the base tokens and section
  styles, and is listed in `DESIGNS` at the top of `js/designs.js` (with `logo3d`,
  the 3D logo colour that matches it). The bar's **Logo** menu (`LOGOS`, `?logo=`)
  swaps the hero logo for a 3D/stone version; `css/design-switcher.css` then
  switches off the designs' own logo recolouring (masks/filters). The **Glow**
  menu (`GLOWS`, `?glow=`) sets a `filter: drop-shadow` glow on `.hero-logo` (the
  `<h1>`, not the `<img>`), optionally pulsing. Designs must put their own logo
  glow on `.hero-logo` too (as nocturne/terminal/occult/astral do), so it survives
  logo swaps and the "No glow" option can remove it. Designs must
  work with the existing markup (CSS only), on desktop and phone. Current ones:
  nocturne, zine, swiss, greyskies, monolith, vinyl, blueprint, terminal, occult
  ("Sigil"), broadsheet, riso, astral, carrion ("Carrion Dawn", named after the
  2027 album; based only on the words' meaning, first light over the fallen, not
  on any album artwork, which must stay unshown until the band releases it),
  dirtysecret ("Dirty Secret", a joke design with one member's face everywhere;
  see the photo exception under Privacy). To recolour the logo in a design, use it as
  a CSS mask on the `<img>` (`object-position: -99999px` hides the original pixels,
  `background` sets the colour; see terminal.css). When the band picks one, fold it
  into `css/base.css` + the section CSS rather than keeping it as an override.
- Empty lists hide their UI: no releases → no grid, no shows → "no shows" text,
  no members → member list hidden, empty `hero.eyebrow` → hidden.

## Publishing

- The repo is **public** (free GitHub plan) and the site is hosted on **GitHub Pages**
  at **https://hollowhour.band/** (domain at Porkbun; DNS: GitHub A/AAAA records on the
  root, `www` CNAME to `hollowhourband.github.io`, plus the `_github-pages-challenge-HollowHourBand`
  TXT record that verifies the domain. Keep that TXT record).
- `.github/workflows/pages.yml` publishes on every push to `main`. It copies **only the
  website files** (`index.html`, `assets/`, `css/`, `js/`, `sections/`, `content/`, and
  `Images/` except `LOGO.png` and previews) to the site.
  Repo-only files (this file, README, tools, hooks) are still readable on github.com.
- **New top-level folders or files the site needs must be added to that workflow's copy
  step**, or they'll be missing online. New images in `Images/` are picked up automatically.
- Everything pushed is public immediately (even if not linked from the site), so don't
  push unannounced plans or private notes.

## Preview

`.claude/launch.json` defines a `site` preview that runs `tools/serve.ps1` (a tiny
PowerShell HttpListener server) on http://localhost:8080/. Check desktop and phone
width (no horizontal scroll) after visual changes.

## Visual style

Designed around the black split-H monogram logo: warm ivory "paper" background
(`--paper`), ink-black type (`--ink`), sparing oxblood accent (`--accent`), Playfair
Display (headings, letter-spaced caps) + EB Garamond (body, italics). Recurring motif:
thick+thin double rules echoing the logo's bars, and a diamond ornament under section
headings. Footer is a black band with the cream logo.

## Logo

- `Images/LOGO.png` is the band's original artwork (split H, empty middle). Don't edit it.
- `tools/build-logo.ps1` generates `Images/logo-full-dark.png` (used on the site),
  `logo-full-light.png` (footer) and `logo-full-white-bg.png`. Since Dec 2026 it
  cleans the embroidered artwork into a solid black shape (at 4x: fills light
  stitch gaps, removes specks, smooths edges), mirrors each half of the H (top and
  bottom have their own centre line in the artwork) so left and right are exactly
  symmetric, gives both halves the same width, centres them, and writes
  "HOLLOW HOUR" (Times New Roman Bold, solid) into the gap, centred and not
  mirrored. The bottom H's outer hanging leaves come from the artwork's RIGHT side
  (only there are they attached to the bar), everything else from the left
  (`-BottomSides`, `-SideZone`). `-Erase` lists small touch-up areas made
  paper-coloured (left side, mirrored automatically, edges re-rounded); by default
  it removes a thin "string" between two of those leaves. Options: `-Mirror left|right|none`, `-Close`,
  `-Smooth`, `-MinHole`, and `-Textured` for the old embroidered look. Run without
  `-Final` to get a preview first. Uses System.Drawing + an inline C# routine.
  After changing the logo, rerun `tools/build-stone-logo.ps1` so the 3D/stone
  versions match.
- **3D / stone logo versions (design preview only):** `tools/build-stone-logo.ps1`
  renders 3D chiselled versions of `logo-full-dark.png` to `Images/logo-stone-*.png`
  (granite, marble, obsidian, sandstone, slate tablet, gilded limestone tablet) and
  `Images/logo-3d-*.png` (the same shape in each design's logo colour: black, ivory,
  white, brown, green, gold, blue). These ARE published (top-level `Images/`), but
  only used when picked in the design preview's **Logo** menu; the normal site
  still uses the flat `logo-full-dark.png`. The script uses an inline C# routine
  (height map from distance to the letter edges + lighting + noise textures);
  variant settings are the `$variants` table. `tools/logo-lab.html` (local only,
  via the preview server) shows every design with a chosen logo side by side.

## Band facts (as of Dec 2026)

- Roots in Køge; three musicians formed it in 2015 as **Mosaik**, renamed Hollow Hour
  when a fourth member joined. Singles in 2022.
- **Current lineup:** Jonas (vocals, the only original member left), and recently
  joined Daniele (guitar), Josh (bass), Rasmus (drums). The new members did not play
  on the album, so album copy says "Hollow Hour's", not "our".
- Debut album **"Till the Grey Skies Are Gone"** (spelled *Grey*, as on the cover),
  released 20 January 2023; 10 tracks; produced by Claudio Andersen and Nicklas Sonne,
  mixed/mastered by Chris Kreutzfeldt. Cover: `Images/Album Cover - Till the gray skies are gone.jpg`.
  It is not new anymore, so don't call it "out now".

### Unconfirmed / known gaps (ask the band before filling these in)

- Record label: sources disagree (Prime Collective vs independent), so it's omitted.
- YouTube link is a single music video, not a channel. Spotify link is the artist page
  (ID taken from an embed), not the album.
- No public contact emails, Instagram/TikTok, Apple Music or Bandcamp were found.
  Contact currently points to Facebook (`facebook.com/HollowHourMusic`).
- No upcoming shows known.
- The mailing-list form is not connected to a service (`mailingList.formAction` is
  empty), so it only shows a thank-you message.
- Never invent band facts; leave things out and say what's missing.

## Privacy (strict, the repo and site are public)

The band wants **no personal data** in this repository, its Git history or the
published site, now or in the future. Before every commit and push:

- **Git identity:** commits must use the GitHub noreply email
  (`<id>+<username>@users.noreply.github.com`), never a real address. Check with
  `git config user.email`. Never commit with a personal email, even once: removing it
  later means rewriting history.
- **Files:** no private email addresses, phone numbers, home addresses, or paths
  from anyone's computer (Windows/Mac user folders, AppData, temp or scratchpad
  folders). Public band contact (Facebook page, a band booking email if they create
  one) is fine.
- **Names:** band members' **full names are allowed only in the member list**
  (`about.members[].name` in `content/content.js`). Everywhere else (bio text, other
  content, docs such as this file, code comments, commit messages, the Git author
  name) use first names only, or none. Credits for outside people who are publicly
  credited on the album (e.g. producers) are fine.
- **Photo exception (approved by the user, Dec 2026):** `Images/dirty-secret-*.png`
  are made from a photo of one band member that is already public elsewhere,
  for the "Dirty Secret" joke design. Don't name him anywhere. Any other photo of
  a person still needs the band's explicit OK first.
- **Images:** check new photos/artwork for metadata (EXIF/XMP: GPS location, camera
  owner, author names, file paths) and strip it before committing.
- **Config/tool files** (e.g. `.claude/launch.json`, scripts) must use relative paths only.
- **Outside services:** never put personal details in requests, URLs or forms.
- **Automatic check:** `.githooks/commit-msg` blocks commit messages containing email
  addresses or member full names. `.githooks/pre-commit` blocks commits with a non-noreply email,
  added email addresses/local paths, photos with GPS data, or a member's full name
  (as written in the member list) appearing anywhere outside that list or as the Git
  author name. It can't catch a last name used on its own, so check that by hand. Enable it in every
  clone with `git config core.hooksPath .githooks` (check it's set before committing).
  Don't bypass it with `--no-verify`; fix the problem instead.
- If personal data is ever found in history, stop and tell the user before pushing.

## Working conventions

- The user is a band member and not a web developer: explain things plainly.
- Commit with a clear message when asked; push to GitHub only when asked.
