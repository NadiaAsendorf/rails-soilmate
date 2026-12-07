import { Controller } from "@hotwired/stimulus"

// Saves a form as soon as a choice is made, e.g. the crop page's status dropdown:
//   <form data-controller="auto-submit"> <select data-action="change->auto-submit#submit">
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}
