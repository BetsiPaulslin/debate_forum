import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["hidden", "form"]
  static values = {
    delay: Number
  }

  connect() {
    this.timeout = null
  }

  check(event) {
    clearTimeout(this.timeout)

    this.timeout = setTimeout(() => {
      this.hiddenTarget.value = event.target.value
      this.formTarget.requestSubmit()
    }, this.delayValue || 400)
  }
}