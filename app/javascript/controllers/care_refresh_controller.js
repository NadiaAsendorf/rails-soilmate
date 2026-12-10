import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Today, right after a plan is made: its weeks of care are planned in the background (CareTaskPlanJob,
// about 20 seconds). While the "Planning your next three weeks…" note is on the page, reload the page every
// few seconds; Today morphs in place (turbo_refreshes_with :morph), so it doesn't jump. Once the care is
// there the note is gone, this controller disconnects and the reloading stops. The server stops showing the
// note after Plan::CARE_PLANNING_TIME (3 minutes), so it never reloads forever.
const EVERY_MS = 5000

export default class extends Controller {
  connect() {
    this.timer = setInterval(() => Turbo.visit(window.location.href, { action: "replace" }), EVERY_MS)
  }

  disconnect() {
    clearInterval(this.timer)
  }
}
