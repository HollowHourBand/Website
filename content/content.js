/* ==================================================================
   HOLLOW HOUR — SITE CONTENT
   ------------------------------------------------------------------
   All the text, music, shows and links on the website live here.
   Change anything between the quotes "..." and save the file.

   A few rules so nothing breaks:
   - Keep the quotes around text:      title: "My Song",
   - Keep the comma at the end of each line / item.
   - To add an item to a list (a show, a release, a member...),
     copy one { ... }, block, paste it below, and edit it.
   ================================================================== */

window.SITE_CONTENT = {

  /* ---------------- The band ---------------- */
  band: {
    name: "Hollow Hour",
    tagline: "Progressive metal from Copenhagen, Denmark.",
    // Logo on the opening screen (black). Leave "" to show the band name as text instead.
    logo: "Images/logo-full-dark.png",
    // Light version of the logo, shown on the black footer. Leave "" for text.
    logoLight: "Images/logo-full-light.png",
  },

  /* ---------------- Top menu ---------------- */
  // "target" must match a section: music, tour, about, contact
  nav: [
    { label: "Music",   target: "music" },
    { label: "Tour",    target: "tour" },
    { label: "About",   target: "about" },
    { label: "Contact", target: "contact" },
  ],

  /* ---------------- Opening screen ---------------- */
  hero: {
    // Small line above the logo, e.g. "New single out now". Leave "" to hide it.
    eyebrow: "",
    primaryButton: "Listen now",
    secondaryButton: "See tour dates",
  },

  /* ---------------- Music ---------------- */
  music: {
    eyebrow: "Discography",
    heading: "Music",

    // The big release at the top of the music section
    featured: {
      title: "Till the Grey Skies Are Gone",
      label: "Debut album · 20 January 2023",
      description: "Hollow Hour's first full-length album: ten songs written during and after two years of lockdown, full of shifting tempos and rhythms, heavy guitars and big melodic choruses.",
      credits: "Produced by Claudio Andersen and Nicklas Sonne · Mixed and mastered by Chris Kreutzfeldt",
      cover: "Images/Album Cover - Till the gray skies are gone.jpg",   // leave "" for a placeholder
      // Track list, in order. Delete all lines to hide it.
      tracks: [
        "I Am No God",
        "I Got the Knife",
        "Cipher",
        "Deafening",
        "Ember",
        "The Canyon",
        "Summer Sun",
        "Gemini",
        "The Mirage",
        "Neon",
      ],
      // Listening links shown as buttons. Add more (Apple Music, Bandcamp...) the same way.
      links: [
        { label: "Spotify",    url: "https://open.spotify.com/artist/18qlUkBL34VoWJcpotabUO" },
        { label: "SoundCloud", url: "https://soundcloud.com/hollowhour" },
        { label: "Music video", url: "https://www.youtube.com/watch?v=5Mu2EtUSbqQ" },
      ],
    },

    // Other releases, shown in a grid below the featured one.
    // Add one like this:
    // { title: "Song Name", info: "Single · 2027", cover: "Images/song-cover.jpg", url: "https://..." },
    // url is optional: leave it out (or "") and the cover is not clickable.
    releases: [
      // Upcoming album. Cover and song names are secret for now, so it uses the
      // "Coming soon" placeholder. Swap in the real cover when it can be shown.
      { title: "Carrion Dawn", info: "New album · Coming 2027", cover: "Images/cover-coming-soon.svg" },
    ],
  },

  /* ---------------- Tour ---------------- */
  tour: {
    eyebrow: "Live",
    heading: "Tour dates",
    emptyText: "No shows announced right now — follow us on Facebook to hear about the next one first.",

    // Add shows like this (past shows are hidden automatically):
    // { date: "2027-03-05", city: "Copenhagen, DK", venue: "Venue Name", tickets: "https://...", status: "" },
    // date:    "YYYY-MM-DD"
    // tickets: link to the ticket page, or "" if not on sale yet
    // status:  "" or "sold out" or "few left"
    shows: [
    ],
  },

  /* ---------------- About ---------------- */
  about: {
    eyebrow: "The band",
    heading: "About",
    lead: "Hollow Hour is a progressive metal band from the outskirts of Copenhagen, Denmark.",
    // Each text in this list becomes its own paragraph
    paragraphs: [
      "The band's roots are in the small Danish town of Køge, where three musicians came together in 2015, playing club shows and writing demos under the name Mosaik. When a fourth member joined, the quartet became Hollow Hour.",
      "Heavy, progressive guitars and powerful drumming meet melodic, catchy choruses in a modern sound of its own. After a string of singles in 2022, the band released its debut album, Till the Grey Skies Are Gone, in January 2023.",
      "Today, Jonas is the only original member left. He has recently been joined by Daniele on guitar, Josh on bass and Rasmus on drums — a new lineup ready for the next chapter of Hollow Hour.",
    ],
    // Band members, shown as a list next to the bio. Remove all lines to hide it.
    // Full names are allowed HERE ONLY (keep each member on one line like below).
    // Everywhere else on the site, use first names.
    members: [
      { name: "Jonas Høyrup Larsen",   role: "Vocals" },
      { name: "Daniele Cozzolino",     role: "Guitar" },
      { name: "Josh Sam Cergas",       role: "Bass" },
      { name: "Rasmus Traub Nielsen",  role: "Drums" },
    ],
  },

  /* ---------------- Mailing list ---------------- */
  mailingList: {
    eyebrow: "Stay close",
    heading: "Mailing list",
    text: "New music and shows, straight to your inbox. No spam, ever.",
    placeholder: "you@example.com",
    buttonLabel: "Sign up",
    thanksMessage: "Thanks — you're on the list.",
    // Paste the form address from your mailing-list service here
    // (Mailchimp, Buttondown, Formspree...). While it's "", the form
    // only shows the thanks message and does NOT save any emails.
    formAction: "",
  },

  /* ---------------- Contact ---------------- */
  contact: {
    heading: "Contact",
    // Each entry is either an email:  { label: "Booking", email: "booking@yourband.com" },
    // or a link:                      { label: "...", url: "https://...", text: "Link text" },
    emails: [
      { label: "Booking & press", url: "https://www.facebook.com/HollowHourMusic", text: "Message us on Facebook" },
    ],
  },

  /* ---------------- Social media (shown in the footer) ---------------- */
  socials: [
    { label: "Facebook",   url: "https://www.facebook.com/HollowHourMusic" },
    { label: "Spotify",    url: "https://open.spotify.com/artist/18qlUkBL34VoWJcpotabUO" },
    { label: "SoundCloud", url: "https://soundcloud.com/hollowhour" },
    { label: "YouTube",    url: "https://www.youtube.com/watch?v=5Mu2EtUSbqQ" },
  ],
};
