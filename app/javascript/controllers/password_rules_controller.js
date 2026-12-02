import { Controller } from "@hotwired/stimulus"

// Password + confirmation fields (app/views/components/_password_fields.html.erb).
// - Ticks each password rule as soon as the password follows it
// - Says whether the confirmation matches the password
// - Show/Hide button to see the password as text
// The real check happens on the server (User#password_follows_rules); this only helps while typing.
export default class extends Controller {
  static targets = ["password", "confirmation", "rule", "match", "toggle"]

  // Runs on every key typed in either field
  check() {
    const password = this.passwordTarget.value

    // Each rule has its pattern in data-pattern (copied from User::PASSWORD_RULES)
    this.ruleTargets.forEach((rule) => {
      const followed = new RegExp(rule.dataset.pattern).test(password)
      rule.classList.toggle("sm-password__rule--met", followed)
      rule.querySelector("[data-state]").textContent = followed ? "(done)" : "(missing)"
    })

    this.checkMatch(password)
  }

  // Shows "Passwords match" or "Passwords don't match yet" once something is typed in the confirmation
  checkMatch(password) {
    const confirmation = this.confirmationTarget.value
    if (confirmation === "") {
      this.matchTarget.hidden = true
      return
    }

    const matches = confirmation === password
    this.matchTarget.hidden = false
    this.matchTarget.textContent = matches ? "Passwords match" : "Passwords don't match yet"
    this.matchTarget.classList.toggle("sm-password__match--ok", matches)
  }

  // Show/Hide button: switches both fields between hidden dots and plain text
  toggle() {
    const show = this.passwordTarget.type === "password"
    const type = show ? "text" : "password"
    this.passwordTarget.type = type
    this.confirmationTarget.type = type

    this.toggleTarget.textContent = show ? "Hide password" : "Show password"
    this.toggleTarget.setAttribute("aria-pressed", show)
  }
}
