/* About: band bio + member list (the list is hidden while it's empty) */

/* Small black instrument icons shown next to each member's role.
   The icon is picked from the role text: "Vocals" -> microphone,
   "Guitar" -> guitar, "Bass" -> bass, "Drums" -> drum and sticks.
   Roles that match none of these simply get no icon. */
const INSTRUMENT_ICONS = {
  mic: `
    <g transform="rotate(-28 12 12)">
      <circle cx="12" cy="6" r="4.6"/>
      <path d="M8.6 10.4h6.8l-1.5 10.6q-.15 1.2-1.9 1.2t-1.9-1.2z"/>
      <rect x="10.6" y="11.6" width="2.8" height="1.1" rx=".5" fill="var(--paper)"/>
    </g>`,
  // Electric guitar: short neck, big single-cutaway body with two pickups
  guitar: `
    <g transform="rotate(38 12 12)">
      <path d="M10.4 1.2h3.2l-.3 3h-2.6z"/>
      <rect x="11.2" y="4" width="1.6" height="8.5"/>
      <path d="M11.2 12C9.4 10.9 7.6 11.4 7.5 13.1c-.1 1 .4 1.9.6 2.4-1.7.8-2.6 2.3-2.4 4 .3 2.6 2.9 4.1 6.3 4.1s6-1.5 6.3-4.1c.2-1.7-.8-3.2-2.2-3.9.5-.9.6-2-.1-2.3-.6-.3-1.4.3-2.3.6l-.7-1.9z"/>
      <rect x="9.9" y="15.3" width="4.2" height="1.2" rx=".3" fill="var(--paper)"/>
      <rect x="9.9" y="18.1" width="4.2" height="1.2" rx=".3" fill="var(--paper)"/>
    </g>`,
  // Bass: long thin neck, slimmer body, four tuning pegs, leaning the other way
  bass: `
    <g transform="rotate(-38 12 12)">
      <path d="M11.1 -1.4h2.2l.2 3.4h-2.6z"/>
      <path d="M13.3 -.9h1.1v.7h-1.1zM13.3 .6h1.1v.7h-1.1zM9.6 -.9h1.1v.7H9.6zM9.6 .6h1.1v.7H9.6z"/>
      <rect x="11.45" y="1.8" width="1.1" height="13.6"/>
      <path d="M11 15.2c-.3-1.8-1.3-3.4-2.2-3.1-.8.3-.5 2 .1 3.4-1.4.7-2.1 2.2-1.8 3.8.4 2.3 2.4 3.6 4.9 3.6s4.5-1.3 4.9-3.6c.3-1.6-.4-3-1.6-3.7.4-.8.3-1.7-.3-1.8-.6-.1-1.2.5-1.8 1.3-.4-.1-.8-.1-1.2-.1z"/>
      <rect x="10.2" y="17.6" width="3.6" height="1" rx=".3" fill="var(--paper)"/>
    </g>`,
  drums: `
    <path d="M3 12.2c0-1.6 4-2.9 9-2.9s9 1.3 9 2.9-4 2.9-9 2.9-9-1.3-9-2.9z"/>
    <path d="M3 13.9c1.4 1.4 5 2.3 9 2.3s7.6-.9 9-2.3V19c0 1.7-4 3-9 3s-9-1.3-9-3z"/>
    <g stroke="currentColor" stroke-width="1.5" stroke-linecap="round">
      <path d="M4.5 2.2 14 9.6M19.5 2.2 10 9.6"/>
    </g>`,
};

function instrumentIcon(role) {
  const r = String(role || "").toLowerCase();
  const key =
    /vocal|sing|voice/.test(r) ? "mic" :
    /bass/.test(r)             ? "bass" :
    /guitar/.test(r)           ? "guitar" :
    /drum|percussion/.test(r)  ? "drums" : "";
  if (!key) return "";
  return `<svg class="member-icon" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true" focusable="false">${INSTRUMENT_ICONS[key]}</svg>`;
}

Sections.register("about", {
  render(content) {
    const about = content.about;

    const paragraphs = about.paragraphs.map(p => `<p>${esc(p)}</p>`).join("");
    const members = about.members.map(m => `
      <li>
        <span class="member-icon-cell">${instrumentIcon(m.role)}</span>
        <span class="member-name">${esc(m.name)}</span>
        <span class="member-role">${esc(m.role)}</span>
      </li>`).join("");

    return `
      <section class="section" id="about">
        <div class="container about${members ? "" : " about-solo"}">
          <div class="about-text reveal">
            <p class="eyebrow">${esc(about.eyebrow)}</p>
            <h2>${esc(about.heading)}</h2>
            <p class="lead">${esc(about.lead)}</p>
            ${paragraphs}
          </div>
          ${members ? `<ul class="members reveal">${members}</ul>` : ""}
        </div>
      </section>`;
  },
});
