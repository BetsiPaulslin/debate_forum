// app/javascript/controllers/clipboard_controller.js

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button"]

  copy(event) {
    event.preventDefault()

    navigator.clipboard.writeText(this.element.dataset.clipboardText)
      .then(() => {
        this.dispatch("copied", {
          target: document,
          detail: {
            message: "Copied to clipboard!",
            type: "success"
          }
        })

        this.animateButton(this.buttonTarget)
      })
      .catch(() => {
        this.dispatch("copyFailed", {
          target: document,
          detail: {
            message: "Failed to copy",
            type: "error"
          }
        })
      })
  }
}