import { Controller } from "@hotwired/stimulus"

// A dialog that opens by itself when the page loads (e.g. components/_crop_review for admins).
// Escape closes it (the browser does that for dialogs); so does a click outside the card.
export default class extends Controller {
  connect() {
    if (!this.element.open) this.element.showModal()
  }

  close() {
    this.element.close()
  }

  closeOnBackdrop(event) {
    if (event.target === this.element) this.close()
  }
}
