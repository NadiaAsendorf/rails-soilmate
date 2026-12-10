import { Controller } from "@hotwired/stimulus"
import { burst } from "controllers/burst_controller"

// A little celebration when a task is ticked done (components/_task_card, _crop_task_card, _task_row;
// TasksHelper#task_done_form adds this controller to the form). The tick pops, leaves and
// sparkles burst out of it, the card turns green and settles; then the form is sent and the
// page reloads like before. Styles: components/_task_done.scss; the burst: burst_controller.js.
// With "reduce motion" switched on (phone or computer settings) the form is sent straight away.
const WAIT_MS = 650 // how long the celebration plays before the page reloads

export default class extends Controller {
  celebrate(event) {
    // Second time round (sent by us below): let Turbo send the form as usual.
    // The mark lives on the form, not in this controller: Today reloads with Turbo's morph, which
    // keeps the same elements and controllers, so a flag kept here would stay "on" and the
    // celebration would never play again after ticking, unticking and ticking the task.
    if (this.element.dataset.celebrated) {
      delete this.element.dataset.celebrated
      return
    }
    if (this.reducedMotion) return

    event.preventDefault()
    const card = this.element.closest(".sm-task__subtask, .sm-task, .sm-task-row-quick, .sm-task-row") || this.element
    card.classList.add("is-completing")
    burst(this.element.querySelector(".sm-task__box") || event.submitter || this.element)

    setTimeout(() => {
      this.element.dataset.celebrated = "true"
      this.element.requestSubmit(event.submitter)
    }, WAIT_MS)
  }

  // The leftovers of an earlier celebration go (morph can keep them when the page reloads)
  connect() {
    this.element.querySelectorAll(".sm-burst").forEach((cloud) => cloud.remove())
    delete this.element.dataset.celebrated
  }

  get reducedMotion() {
    return window.matchMedia("(prefers-reduced-motion: reduce)").matches
  }
}
