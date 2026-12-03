import { Controller } from "@hotwired/stimulus"

// The thank-you dialog after logging a harvest (components/_celebration): opens by itself,
// closes with its button, Escape, or a click outside the card.
export default class extends Controller {
  connect() {
    if (!this.element.open) this.element.showModal()
  }

  close() {
    this.element.close()
    this.element.remove()
  }

  closeOnBackdrop(event) {
    if (event.target === this.element) this.close()
  }
}
