import { Controller } from "@hotwired/stimulus"

// The bottom navigation (tab bar + AI button, .sm-dock in the layout). Like a phone browser's bar:
// scrolling down hides it (data-hidden) to give the page more room, scrolling up brings it back.
// Only phones react to data-hidden (components/_tabbar.scss); tablets and laptops keep it in place.
export default class extends Controller {
  connect() {
    this.lastY = window.scrollY
    this.update = this.update.bind(this)
    window.addEventListener("scroll", this.update, { passive: true })
  }

  disconnect() {
    window.removeEventListener("scroll", this.update)
  }

  update() {
    const y = window.scrollY
    const change = y - this.lastY
    if (Math.abs(change) < 8) return // ignore tiny wobbles

    const nearTop = y < 80
    const atBottom = window.innerHeight + y >= document.documentElement.scrollHeight - 4
    // Hide going down; show going up, near the top, and at the very end of the page
    this.element.toggleAttribute("data-hidden", change > 0 && !nearTop && !atBottom)
    this.lastY = y
  }
}
