import { Controller } from "@hotwired/stimulus"

// Sends a form when Enter is pressed in its text area, like in chat apps
// (used by the AI chat: app/views/messages/_form.html.erb).
// Shift + Enter still adds a new line.
export default class extends Controller {
  // Runs on Enter in the text area
  submit(event) {
    // Shift + Enter: let the browser add a new line
    if (event.shiftKey) return
    // Still typing an accented letter or a word in Japanese/Chinese: Enter confirms the letter, not the message
    if (event.isComposing) return

    // Don't add a new line: we send instead
    event.preventDefault()

    // Nothing written yet: nothing to send
    if (event.target.value.trim() === "") return
    // Turbo marks the form busy while the previous message is being sent: don't send twice
    if (this.element.getAttribute("aria-busy") === "true") return

    // Same as clicking the Send button (Turbo shows "Soilmate is thinking…")
    this.element.requestSubmit()
  }
}
