import { Controller } from "@hotwired/stimulus"

// The side panel on laptops: the AI chat (✨ button) and Log harvest slide in from the right, and the page
// you were on stays visible (markup in app/views/layouts/application.html.erb, styles in
// components/_side_panel.scss). The page shown inside is the chat or harvest page's "side_panel" frame.
// - On laptops the button or link loads its page into the panel's turbo frame (data-turbo-frame)
// - On phones and tablets nothing changes: it goes to the page itself
// - The X or the Escape key close the panel
// Use: data-action="click->side-panel#open" on a link, "submit->side-panel#open" on a form.
export default class extends Controller {
  static targets = ["panel"]
  static values = { media: { type: String, default: "(min-width: 1024px)" } } // $sm-bp-wide

  // Runs just before Turbo follows the link or sends the form (Turbo reads data-turbo-frame right after)
  open(event) {
    const trigger = event.currentTarget
    if (!this.hasPanelTarget || !window.matchMedia(this.mediaValue).matches) {
      delete trigger.dataset.turboFrame
      return
    }

    trigger.dataset.turboFrame = "side_panel"
    this.panelTarget.setAttribute("data-open", "")
    this.panelTarget.setAttribute("aria-hidden", "false")
  }

  close() {
    if (!this.hasPanelTarget || !this.panelTarget.hasAttribute("data-open")) return

    this.panelTarget.removeAttribute("data-open")
    this.panelTarget.setAttribute("aria-hidden", "true")
  }
}
