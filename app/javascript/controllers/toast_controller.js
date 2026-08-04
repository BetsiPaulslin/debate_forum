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

  show(event) {
    const { message, type } = event.detail

    this.messageTarget.textContent = message

    this.element.classList.remove("success", "error")
    this.element.classList.add(type)
    this.element.classList.add("show")

    clearTimeout(this.timeout)

    this.timeout = setTimeout(() => {
      this.element.classList.remove("show")
    }, 3000)
  }
}