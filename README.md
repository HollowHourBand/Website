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
js/core.js            Small helpers used by the sections
js/main.js            Builds the page from the sections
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
