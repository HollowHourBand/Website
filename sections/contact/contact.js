/* Contact: mailing-list sign-up + contact emails */

Sections.register("contact", {
  render(content) {
    const ml = content.mailingList;
    const contact = content.contact;

    // Each entry is an email address or a plain link
    const emails = contact.emails.map(e => `
      <dt>${esc(e.label)}</dt>
      <dd>${e.email
        ? `<a href="mailto:${esc(e.email)}">${esc(e.email)}</a>`
        : `<a href="${esc(e.url)}" target="_blank" rel="noopener">${esc(e.text || e.url)}</a>`}</dd>`).join("");

    return `
      <section class="section section-alt" id="contact">
        <div class="container contact">
          <div class="reveal">
            <p class="eyebrow">${esc(ml.eyebrow)}</p>
            <h2>${esc(ml.heading)}</h2>
            <p>${esc(ml.text)}</p>
            <form class="signup">
              <label class="sr-only" for="signup-email">Email address</label>
              <input id="signup-email" type="email" name="email" placeholder="${esc(ml.placeholder)}" required autocomplete="email">
              <button class="btn btn-primary" type="submit">${esc(ml.buttonLabel)}</button>
            </form>
            <p class="form-note" role="status" aria-live="polite"></p>
          </div>

          <div class="contact-list reveal">
            <h3>${esc(contact.heading)}</h3>
            <dl>${emails}</dl>
          </div>
        </div>
      </section>`;
  },

  init(section, content) {
    const ml = content.mailingList;
    const form = section.querySelector(".signup");
    const note = section.querySelector(".form-note");

    // A real mailing-list service is set: let the form submit to it
    if (ml.formAction) {
      form.action = ml.formAction;
      form.method = "post";
      return;
    }

    // No service yet: just show the thank-you message
    form.addEventListener("submit", e => {
      e.preventDefault();
      note.textContent = ml.thanksMessage;
      note.classList.add("ok");
      form.reset();
    });
  },
});
