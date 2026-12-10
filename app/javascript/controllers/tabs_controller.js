import { Controller } from "@hotwired/stimulus"

// Tabs: a row of buttons (role="tab") that each show one panel (role="tabpanel") and hide the others.
// Used by the calendar (shared/_calendar): its month tabs, and inside each month its week chips (a tabs
// controller inside another: Stimulus keeps their tabs apart). The first tab is selected in the HTML,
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
  }
}
