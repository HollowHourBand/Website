# Hollow Hour — website

A plain HTML/CSS/JavaScript site. No build step: open `index.html` in a browser.

## Changing text, music, shows and links

Everything you'd want to edit is in **`content/content.js`** — band tagline,
releases and streaming links, tour dates, bio, members, contact emails and
social links. Instructions are at the top of that file.

Cover art: put images in `assets/covers/` and set `cover: "assets/covers/name.jpg"`
on the release in `content/content.js`.

## Project structure

```
index.html            Page skeleton: lists the sections in order
content/content.js    ALL texts and data (edit this)
css/base.css          Colours, fonts, buttons and shared layout
css/designs/          Alternative designs for the design preview (one file each)
css/design-switcher.css  Styles of the design preview bar
js/core.js            Small helpers used by the sections
js/main.js            Builds the page from the sections
js/designs.js         Design preview bar (list of designs is at the top)
sections/
  header/   header.js  header.css    Band name + menu
  hero/     hero.js    hero.css      Opening screen with the logo
  music/    music.js   music.css     Featured release + release grid
  tour/     tour.js    tour.css      Tour dates
  about/    about.js   about.css     Bio + members
  contact/  contact.js contact.css   Mailing list + contact emails
  footer/   footer.js  footer.css    Light logo, social links, copyright
assets/               Favicon
Images/               Logo files (logo-full-dark.png is used on the site)
```

Each section's `.js` file holds its HTML and any behaviour; its `.css` file
holds its styles.

- **Reorder or remove a section:** move or delete its `<div data-section="...">`
  line in `index.html`.
- **Add a section:** create `sections/<name>/<name>.js` and `<name>.css`
  (copy an existing one), then add its `<link>`, `<script>` and
  `<div data-section="<name>">` lines to `index.html`.
- **Change colours or fonts:** edit the variables at the top of `css/base.css`.

## Trying out other designs

Add `?designs` to the address (e.g. https://hollowhour.band/?designs or
http://localhost:8080/?designs) to show a **Design preview** bar at the top. Use it
to flip between completely different looks for the whole site. Normal visitors
never see the bar and always get the original design.

- `?design=monolith` opens one design directly. **Copy link** in the bar gives
  that link, ready to send to the band.
- The **Logo** menu in the bar swaps the logo for 3D versions: "3D in the design's
  colour" (matches each design), fixed 3D colours, or stone materials (granite,
  marble, sandstone, tablets...). Links can include it, e.g. `?design=occult&logo=3d`.
- The **Glow** menu adds a glow around the logo: like the design, none, a colour
  (white, gold, ember red, green, ice blue, violet) or a slowly pulsing version,
  e.g. `?design=monolith&logo=3d&glow=red-pulse`.
  The 3D logos are made by `tools/build-stone-logo.ps1`; `tools/logo-lab.html`
  (open via the local preview server) shows all designs with one logo side by side.
- The **×** hides the bar again on that device.
- Each design is one file in `css/designs/` that restyles the whole page. To add one,
  create `css/designs/<id>.css` and add a line to the list at the top of `js/designs.js`.

## Previewing the site

Opening `index.html` directly works. For a local web server (closer to how it runs
online), from the project folder:

```powershell
powershell -ExecutionPolicy Bypass -File tools\serve.ps1
```

then open http://localhost:8080/ (Ctrl+C to stop).

## Tools

- `tools/serve.ps1`: the local preview server above.
- `tools/build-logo.ps1`: rebuilds the logo files in `Images/` from the original
  `Images/LOGO.png`: cleans it into a smooth, solid shape, makes the left and right
  sides exact mirror images, and writes "HOLLOW HOUR" into the gap of the H.
  Afterwards run `tools/build-stone-logo.ps1` to update the 3D/stone versions. Run it without
  options for a preview (`Images/preview.png`), add `-Final` to overwrite the logo
  files. Options at the top of the script change the font, text and size.

## Publishing

The site is published to GitHub Pages at https://hollowhour.band/
automatically on every push to `main`, by `.github/workflows/pages.yml`. Only the
website files are published; see that file for the list. Check progress or
re-publish from the repository's **Actions** tab.
