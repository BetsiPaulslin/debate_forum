// app/javascript/controllers/confirmation_controller.js

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["modal", "overlay", "title", "message", "confirmButton"]

  open(event) {
    event.preventDefault()  // Stop the default behavior temporarily

    // Store the event and element
    this.pendingEvent = event
    this.pendingElement = event.currentTarget
    this.pendingForm = event.currentTarget.closest('form')

    // Store the original action
    if (this.pendingForm) {
      this.originalAction = this.pendingForm.action
      this.originalMethod = this.pendingForm.method
    }

    // Set modal content
    if (this.hasTitleTarget) {
      this.titleTarget.textContent = this.pendingElement.dataset.title || "Confirm Action"
    }
    if (this.hasMessageTarget) {
      this.messageTarget.textContent = this.pendingElement.dataset.message || "Are you sure?"
    }
    if (this.hasConfirmButtonTarget) {
      this.confirmButtonTarget.textContent = this.pendingElement.dataset.confirmText || "Confirm"
    }

    this.show()
  }

  show() {
    if (this.hasModalTarget) {
      this.modalTarget.classList.remove("hidden")
      this.modalTarget.classList.add("flex")
    }
    if (this.hasOverlayTarget) {
      this.overlayTarget.classList.remove("hidden")
    }
    document.body.classList.add("overflow-hidden")
  }

  close() {
    if (this.hasModalTarget) {
      this.modalTarget.classList.add("hidden")
      this.modalTarget.classList.remove("flex")
    }
    if (this.hasOverlayTarget) {
      this.overlayTarget.classList.add("hidden")
    }
    document.body.classList.remove("overflow-hidden")
  }

  confirm(event) {
    event.preventDefault()
    this.close()

    // After modal closes, re-trigger the default behavior
    setTimeout(() => {
      if (this.pendingForm) {
        if (this.pendingForm.dataset.turbo === "false") {
          // Submit the form naturally
          this.pendingForm.setAttribute('data-turbo', 'false')
          this.pendingForm.submit()
        }
        else {
          // Let Turbo handle the submission
          this.pendingForm.requestSubmit()
        }
      } else if (this.pendingElement) {
        // For regular links, navigate
        window.location.href = this.pendingElement.href
      }
    }, 200)
  }

  // Cancel = just close, do nothing else
  cancel(event) {
    event.preventDefault()
    this.close()
    // Nothing else - the default behavior is cancelled
  }

  handleKeydown(event) {
    if (event.key === "Escape") {
      this.cancel(event)
    }
    if (event.key === "Enter" && this.hasModalTarget && !this.modalTarget.classList.contains("hidden")) {
      this.confirm(event)
    }
  }
}