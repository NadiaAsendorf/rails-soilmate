import { Controller } from "@hotwired/stimulus"

// Removes its element: used by flash toasts. Auto-hides after `delay` ms (0 = never).
export default class extends Controller {
  static values = { delay: { type: Number, default: 5000 } }

  connect() {
    if (this.delayValue > 0) this.timeout = setTimeout(() => this.close(), this.delayValue)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }

  close() {
    this.element.remove()
  }
}
