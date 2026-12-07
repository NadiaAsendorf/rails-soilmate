import { Controller } from "@hotwired/stimulus"

// Folds a card's content away on phones (components/card with foldable: "key"), e.g. Today's tasks
// to reach the calendar. The choice is kept in the browser (localStorage) under the key, so it
// stays folded when the page reloads after ticking a task. The CSS only hides it below 640px.
export default class extends Controller {
  static targets = ["body", "button"]
  static values = { key: String }

  connect() {
    this.show(localStorage.getItem(this.storageKey) !== "folded")
  }

  toggle() {
    const open = this.element.classList.contains("is-folded")
    localStorage.setItem(this.storageKey, open ? "open" : "folded")
    this.show(open)
  }

  show(open) {
    this.element.classList.toggle("is-folded", !open)
    this.buttonTarget.setAttribute("aria-expanded", open)
  }

  get storageKey() {
    return `soilmate-fold-${this.keyValue}`
  }
}
