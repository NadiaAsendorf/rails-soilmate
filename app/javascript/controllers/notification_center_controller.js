import { Controller } from "@hotwired/stimulus"

// Notification panel under the bell, like the Mac's Notification Center
// (markup in app/views/components/_topbar.html.erb, styles in components/_notification_center.scss).
// - The bell opens and closes it (it slides and fades in and out)
// - The X, the Escape key or a click outside close it
// - Its content is the notifications page, loaded into a turbo frame each time it opens.
//   Loading marks the notifications as seen, so the red badge on the bell goes away.
export default class extends Controller {
  static targets = ["bell", "badge", "panel", "frame"]
  static values = { url: String }

  // Bell click: open or close, instead of going to the notifications page
  toggle(event) {
    event.preventDefault()
    this.isOpen ? this.close() : this.open()
  }

  open() {
    this.panelTarget.setAttribute("data-open", "")
    this.panelTarget.setAttribute("aria-hidden", "false")
    this.bellTarget.setAttribute("aria-expanded", "true")
    this.load()
    this.clearBadge()
  }

  close() {
    if (!this.isOpen) return

    this.panelTarget.removeAttribute("data-open")
    this.panelTarget.setAttribute("aria-hidden", "true")
    this.bellTarget.setAttribute("aria-expanded", "false")
    // If the keyboard was inside the panel, bring it back to the bell
    if (this.panelTarget.contains(document.activeElement)) this.bellTarget.focus()
  }

  // A click anywhere else on the page closes the panel
  clickOutside(event) {
    if (this.isOpen && !this.element.contains(event.target)) this.close()
  }

  // Loads the notifications into the panel; on later openings, loads them again so they're up to date
  load() {
    const frame = this.frameTarget
    if (frame.getAttribute("src") === this.urlValue) {
      frame.reload()
    } else {
      frame.src = this.urlValue
    }
  }

  // Opening counts as having seen them: remove the red number from the bell
  clearBadge() {
    if (this.hasBadgeTarget) this.badgeTarget.remove()
    this.bellTarget.removeAttribute("data-unread")
    this.bellTarget.setAttribute("aria-label", "Notifications")
  }

  get isOpen() {
    return this.panelTarget.hasAttribute("data-open")
  }
}
