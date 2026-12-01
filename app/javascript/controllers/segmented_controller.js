import { Controller } from "@hotwired/stimulus"

// Segmented toggle (app/views/components/_segmented.html.erb).
// Marks the clicked option as pressed and copies its value into the hidden input.
// With submit: true it also submits the surrounding form.
export default class extends Controller {
  static targets = ["option", "input"]
  static values = { submit: Boolean }

  select(event) {
    const chosen = event.currentTarget
    this.optionTargets.forEach((option) => {
      option.setAttribute("aria-pressed", option === chosen)
    })
    if (this.hasInputTarget) {
      this.inputTarget.value = chosen.dataset.value
      this.inputTarget.dispatchEvent(new Event("change", { bubbles: true }))
    }
    // data-segmented-submit-value="true": save straight away
    if (this.submitValue) this.element.closest("form")?.requestSubmit()
  }
}
