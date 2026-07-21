import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["message"]

  connect() {
    if (this.messageTarget.textContent != "") {
      this.element.classList.add("show")

      clearTimeout(this.timeout)

      this.timeout = setTimeout(() => {
        this.element.classList.remove("show")
      }, 3000)
    }
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}