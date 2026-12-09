import { Controller } from "@hotwired/stimulus"

// Opens a <dialog> as a modal (the live garden's "Edit garden" form on My Space).
// The browser handles Esc and keeps focus inside; a click on the dimmed backdrop closes it too.
//   <div data-controller="modal">
//     <button data-action="modal#open">Edit garden</button>
//     <dialog data-modal-target="dialog" data-action="click->modal#backdrop"> … <button data-action="modal#close"> </dialog>
//   </div>
export default class extends Controller {
  static targets = ["dialog"]

  open() {
    this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
  }

  // A click on the dialog element itself (not its content) is a click on the backdrop
  backdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }
}
