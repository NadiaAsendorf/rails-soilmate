import { Controller } from "@hotwired/stimulus"

// Photo upload area (app/views/onboarding/_photo.html.erb).
// - Shows a preview of the chosen photo right away
// - Computers: the photo can be dragged and dropped onto the area
// - Phones: "Open camera" takes a picture and puts it in the real file field
export default class extends Controller {
  static targets = ["input", "preview", "icon", "label"]

  // Runs when a photo is picked in the real file field: show its preview
  show() {
    const file = this.inputTarget.files[0]
    if (!file) return

    // A temporary link to the file on the user's device, so we can show it before uploading
    this.previewTarget.src = URL.createObjectURL(file)
    this.previewTarget.hidden = false
    this.iconTarget.hidden = true
    this.labelTarget.textContent = "Tap to choose another photo"
  }

  // Runs after taking a picture with "Open camera".
  // The camera field has no name (it is not sent), so we copy its picture into the real field.
  useCamera(event) {
    if (event.target.files.length === 0) return

    this.inputTarget.files = event.target.files
    this.show()
  }

  // A file is dragged over the area: highlight it and allow the drop
  dragOver(event) {
    event.preventDefault()
    this.element.classList.add("sm-upload--active")
  }

  // The file left the area without being dropped: remove the highlight
  dragLeave() {
    this.element.classList.remove("sm-upload--active")
  }

  // A file was dropped on the area: put it in the real field and show it
  drop(event) {
    event.preventDefault()
    this.dragLeave()
    if (event.dataTransfer.files.length === 0) return

    this.inputTarget.files = event.dataTransfer.files
    this.show()
  }

  // Stimulus calls this when the area leaves the page: free the temporary preview link
  disconnect() {
    if (this.previewTarget.src.startsWith("blob:")) URL.revokeObjectURL(this.previewTarget.src)
  }
}
