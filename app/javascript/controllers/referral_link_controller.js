import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "button", "status"]

  async copy() {
    const link = this.inputTarget.value

    try {
      await navigator.clipboard.writeText(link)
    } catch {
      this.inputTarget.select()
      document.execCommand("copy")
    }

    this.buttonTarget.textContent = "Copied!"
    this.statusTarget.textContent = "Referral link copied to your clipboard."
    window.clearTimeout(this.resetTimeout)
    this.resetTimeout = window.setTimeout(() => this.reset(), 2000)
  }

  reset() {
    this.buttonTarget.textContent = "Copy link"
    this.statusTarget.textContent = ""
  }

  disconnect() {
    window.clearTimeout(this.resetTimeout)
  }
}
