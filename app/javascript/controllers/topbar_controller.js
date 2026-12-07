import { Controller } from "@hotwired/stimulus"

// The glass top bar (components/_topbar.html.erb, styles in components/_hero.scss):
// see-through while it sits on the photo, translucent green (data-scrolled) once the white sheet
// scrolls under it, so the white links stay readable. Pages without a photo keep their solid bar.
export default class extends Controller {
  connect() {
    this.sheet = document.querySelector(".sm-sheet")
    if (!this.sheet || !this.element.closest(".sm-hero")) return

    this.update = this.update.bind(this)
    window.addEventListener("scroll", this.update, { passive: true })
    window.addEventListener("resize", this.update)
    this.update()
  }

  disconnect() {
    if (!this.update) return

    window.removeEventListener("scroll", this.update)
    window.removeEventListener("resize", this.update)
  }

  // Scrolled = the top of the sheet has reached the bottom of the bar
  update() {
    const scrolled = this.sheet.getBoundingClientRect().top <= this.element.offsetHeight
    this.element.toggleAttribute("data-scrolled", scrolled)
  }
}
