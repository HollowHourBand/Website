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
   - Links you don't have yet can stay as "#".
   ================================================================== */

window.SITE_CONTENT = {

  /* ---------------- The band ---------------- */
  band: {
    name: "Hollow Hour",
    tagline: "Songs for the time between midnight and morning.",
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
    eyebrow: "New single out now",
    primaryButton: "Listen now",
    secondaryButton: "See tour dates",
  },

  /* ---------------- Music ---------------- */
  music: {
    eyebrow: "Discography",
    heading: "Music",

    // The big release at the top of the music section
    featured: {
      title: "Lanterns in the Static",
      label: "Latest release · Single · 2026",
      description: "Our newest single — recorded live in one room over three late nights. Replace this text with a short note about the song.",
      cover: "",   // e.g. "assets/covers/lanterns.jpg" — leave "" for a placeholder
      links: [
        { label: "Spotify",     url: "#" },
        { label: "Apple Music", url: "#" },
        { label: "Bandcamp",    url: "#" },
        { label: "YouTube",     url: "#" },
      ],
    },

    // Older releases, shown in a grid below
    releases: [
      { title: "Quiet Machines", info: "EP · 2025",       cover: "", url: "" },
      { title: "After the Bells", info: "Single · 2025",  cover: "", url: "" },
      { title: "Small Hours",    info: "Debut EP · 2024", cover: "", url: "" },
    ],
  },

  /* ---------------- Tour ---------------- */
  tour: {
    eyebrow: "Live",
    heading: "Tour dates",
    emptyText: "No shows announced right now — sign up below to hear first.",

    // date:    "YYYY-MM-DD"  (past shows are hidden automatically)
    // tickets: link to the ticket page, or "" if not on sale yet
    // status:  "" or "sold out" or "few left"
    shows: [
      { date: "2027-01-23", city: "Copenhagen, DK", venue: "Venue Name", tickets: "#", status: "" },
      { date: "2027-02-06", city: "Aarhus, DK",     venue: "Venue Name", tickets: "#", status: "few left" },
      { date: "2027-02-14", city: "Berlin, DE",     venue: "Venue Name", tickets: "#", status: "" },
      { date: "2027-02-20", city: "Hamburg, DE",    venue: "Venue Name", tickets: "",  status: "sold out" },
      { date: "2027-03-05", city: "Stockholm, SE",  venue: "Venue Name", tickets: "",  status: "" },
    ],
  },

  /* ---------------- About ---------------- */
  about: {
    eyebrow: "The band",
    heading: "About",
    lead: "Hollow Hour is a band that writes for the quiet stretch of night when everything feels a little closer to the surface.",
    // Each text in this list becomes its own paragraph
    paragraphs: [
      "Replace this with your story: where you're from, how you started, what you sound like and who you sound a bit like. Two or three short paragraphs work best.",
    ],
    members: [
      { name: "Member Name", role: "Vocals, guitar" },
      { name: "Member Name", role: "Guitar" },
      { name: "Member Name", role: "Bass" },
      { name: "Member Name", role: "Drums" },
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
    emails: [
      { label: "Booking", email: "booking@example.com" },
      { label: "Press",   email: "press@example.com" },
      { label: "General", email: "hello@example.com" },
    ],
  },

  /* ---------------- Social media (shown in the footer) ---------------- */
  socials: [
    { label: "Instagram", url: "#" },
    { label: "TikTok",    url: "#" },
    { label: "YouTube",   url: "#" },
    { label: "Spotify",   url: "#" },
  ],
};
