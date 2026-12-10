import { Controller } from "@hotwired/stimulus"

// Opens a <dialog> as a modal, in one of two ways:
//
// 1. By itself when the page loads: the controller sits on the <dialog> (e.g. components/_crop_review for admins).
//      <dialog data-controller="modal" data-action="click->modal#closeOnBackdrop"> … </dialog>
//
// 2. From a button: the controller sits on a wrapper with a dialog target (the live garden's "Edit garden" form
//    on My Space).
//      <div data-controller="modal">
//        <button data-action="modal#open">Edit garden</button>
//        <dialog data-modal-target="dialog" data-action="click->modal#backdrop"> … <button data-action="modal#close"> </dialog>
//      </div>
//
// The browser handles Escape and keeps focus inside; a click on the dimmed backdrop closes it too.
export default class extends Controller {
  static targets = ["dialog"]

  connect() {
    // Without a dialog target the element is the dialog itself, and it opens straight away
    if (!this.hasDialogTarget && !this.element.open) this.element.showModal()
  }

  open() {
    this.dialog.showModal()
  }

  close() {
    this.dialog.close()
  }

  // A click on the dialog element itself (not its content) is a click on the backdrop
  backdrop(event) {
    if (event.target === this.dialog) this.close()
  }

  closeOnBackdrop(event) {
    this.backdrop(event)
  }

  get dialog() {
    return this.hasDialogTarget ? this.dialogTarget : this.element
  }
}
