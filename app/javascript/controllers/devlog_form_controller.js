import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "closeButton"]

  connect() {
    this.close()
  }

  toggle(event) {
    if (event) event.preventDefault()
    this.formTarget.hidden = !this.formTarget.hidden
  }

  close() {
    this.formTarget.hidden = true
  }

  open() {
    this.formTarget.hidden = false
  }
}
