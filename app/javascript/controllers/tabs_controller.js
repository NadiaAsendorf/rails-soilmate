import { Controller } from "@hotwired/stimulus"

// Tabs: a row of buttons (role="tab") that each show one panel (role="tabpanel") and hide the others.
// Used by the calendar's week chips (shared/_calendar). The first tab is selected in the HTML,
// so the page works before this controller loads.
export default class extends Controller {
  static targets = ["tab", "panel"]

  select(event) {
    const chosen = event.currentTarget
    this.tabTargets.forEach((tab) => {
      tab.setAttribute("aria-selected", tab === chosen)
    })
    this.panelTargets.forEach((panel) => {
      panel.hidden = panel.id !== chosen.getAttribute("aria-controls")
    })
    // Keep the chosen chip in view when the strip scrolls sideways
    chosen.scrollIntoView({ block: "nearest", inline: "nearest", behavior: "smooth" })
  }
}
