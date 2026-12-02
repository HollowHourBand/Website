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
- Empty lists hide their UI: no releases → no grid, no shows → "no shows" text,
  no members → member list hidden, empty `hero.eyebrow` → hidden.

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
  `logo-full-light.png` (footer) and `logo-full-white-bg.png` by writing
  "HOLLOW HOUR" (Times New Roman Bold, filled with the H's own stitch texture) into
  the gap. Run without `-Final` to get a preview first. Uses System.Drawing.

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

## Working conventions

- The user is a band member and not a web developer: explain things plainly.
- Commit with a clear message when asked; push to GitHub only when asked.
