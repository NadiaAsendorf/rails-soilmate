import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"
import Swal from "sweetalert2"

// Every data-turbo-confirm in the app opens this Forest Glass dialog (SweetAlert2) instead of the
// browser's grey box. Lives on <body> (layouts/application). The form can add, all optional:
//   data-confirm-title="Start this plan?"     the heading (else "Are you sure?")
//   data-confirm-button="Yes, start it"       the confirm button (else "Yes")
//   data-confirm-cancel="Not yet"             the cancel button (else "Cancel")
//   data-confirm-loading="Planting your plan…" after confirming, a spinner with this text until the next page
// The data-turbo-confirm text itself is the dialog's message.
export default class extends Controller {
  connect() {
    Turbo.config.forms.confirm = (message, form) => this.ask(message, form)
  }

  async ask(message, form) {
    const options = form.dataset
    const result = await Swal.fire({
      title: options.confirmTitle || "Are you sure?",
      text: message,
      showCancelButton: true,
      confirmButtonText: options.confirmButton || "Yes",
      cancelButtonText: options.confirmCancel || "Cancel",
      reverseButtons: true, // cancel on the left, the action on the right
      ...this.look()
    })

    if (result.isConfirmed && options.confirmLoading) this.showLoading(options.confirmLoading)
    return result.isConfirmed
  }

  // A spinner while the server works; the next page replaces it
  showLoading(title) {
    Swal.fire({
      title,
      text: "This takes a few seconds.",
      allowOutsideClick: false,
      allowEscapeKey: false,
      showConfirmButton: false,
      didOpen: () => Swal.showLoading(),
      ...this.look()
    })
  }

  // Our own classes instead of SweetAlert's colours (components/_dialog.scss)
  look() {
    return {
      buttonsStyling: false,
      customClass: {
        popup: "sm-dialog",
        title: "sm-dialog__title",
        htmlContainer: "sm-dialog__text",
        actions: "sm-dialog__actions",
        confirmButton: "sm-btn",
        cancelButton: "sm-btn sm-btn--ghost",
        loader: "sm-dialog__loader"
      }
    }
  }
}
