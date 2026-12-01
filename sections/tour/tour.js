/* Tour: list of upcoming shows (past shows are hidden automatically) */

Sections.register("tour", {
  render(content) {
    const tour = content.tour;

    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const upcoming = tour.shows
      .map(s => ({ ...s, when: new Date(s.date + "T00:00:00") }))
      .filter(s => s.when >= today)
      .sort((a, b) => a.when - b.when);

    const month = new Intl.DateTimeFormat("en", { month: "short" });

    const list = upcoming.map(show => `
      <li class="show reveal">
        <time class="show-date" datetime="${esc(show.date)}">
          <span class="mon">${month.format(show.when)}</span>
          <span class="day">${show.when.getDate()}</span>
        </time>
        <div>
          <div class="show-city">${esc(show.city)}</div>
          <div class="show-venue">${esc(show.venue)}</div>
        </div>
        <div class="show-action">${ticketButton(show)}</div>
      </li>`).join("");

    return `
      <section class="section section-alt" id="tour">
        <div class="container">
          ${sectionHead(tour.eyebrow, tour.heading)}
          ${upcoming.length
            ? `<ul class="shows">${list}</ul>`
            : `<p class="shows-empty">${esc(tour.emptyText)}</p>`}
        </div>
      </section>`;
  },
});

function ticketButton(show) {
  const status = (show.status || "").trim();
  if (status.toLowerCase() === "sold out") {
    return `<span class="status sold">Sold out</span>`;
  }
  if (show.tickets) {
    const label = status ? `Tickets · ${esc(status)}` : "Tickets";
    return `<a class="btn btn-ghost" href="${esc(show.tickets)}" target="_blank" rel="noopener">${label}</a>`;
  }
  return `<span class="status">On sale soon</span>`;
}
