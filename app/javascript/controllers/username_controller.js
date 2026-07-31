// app/javascript/controllers/username_controller.js

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["hidden"]
  static values = {
    delay: Number,
    url: String
  }

  connect() {
    this.timeout = null
  }

  check(event) {
    clearTimeout(this.timeout)

    this.timeout = setTimeout(() => {
      const value = event.target.value
      if (this.hasHiddenTarget) {
        this.hiddenTarget.value = value
      }
      this.sendRequest(value)
    }, this.delayValue || 400)
  }

  sendRequest(value) {
    const url = new URL(this.urlValue, window.location.origin)
    url.searchParams.set("username", value)

    fetch(url, {
      method: "GET",
      headers: {
        "Accept": "text/vnd.turbo-stream.html",
        "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
      }
    })
    .then(response => response.text())
    .then(html => {
      if (html) {
        Turbo.renderStreamMessage(html)
      }
    })
    .catch(error => console.error("Error:", error))
  }
}