import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["replies", "form", "button", "count"]

  connect() {
    // Initialize state
    this.isOpen = true
  }

  // Toggle replies visibility
  toggleReplies(event) {
    event.preventDefault()
    this.isOpen = !this.isOpen
    
    if (this.isOpen) {
      this.showReplies()
    } else {
      this.hideReplies()
    }
  }

  showReplies() {
    if (this.hasRepliesTarget) {
      this.repliesTarget.classList.remove("hidden")
      this.repliesTarget.classList.add("block")
    }
  }

  hideReplies() {
    if (this.hasRepliesTarget) {
      this.repliesTarget.classList.add("hidden")
      this.repliesTarget.classList.remove("block")
    }
  }

  // Show reply form
  showReplyForm(event) {
    event.preventDefault()
    this.hideAllForms()
    
    if (this.hasFormTarget) {
      this.formTarget.classList.remove("hidden")
      this.formTarget.classList.add("block")
      this.focusTextarea()
    }
  }

  hideReplyForm(event) {
    if (event) event.preventDefault()
    
    if (this.hasFormTarget) {
      this.formTarget.classList.add("hidden")
      this.formTarget.classList.remove("block")
    }
  }

  // Hide all forms in the same claim
  hideAllForms() {
    const claimElement = this.element.closest("article")
    if (claimElement) {
      const forms = claimElement.querySelectorAll('[data-reply-target="form"]')
      forms.forEach(form => {
        form.classList.add("hidden")
        form.classList.remove("block")
      })
    }
  }

  // Update reply count
  updateCount(count) {
    this.replyCount = count
    if (this.hasCountTarget) {
      this.countTarget.textContent = count
    }
    if (this.hasButtonTarget) {
      this.buttonTarget.innerHTML = this.isOpen 
        ? `Hide Replies (${count})` 
        : `Show Replies (${count})`
    }
  }

  focusTextarea() {
    setTimeout(() => {
      if (this.hasTextareaTarget) {
        this.textareaTarget.focus()
        // Place cursor at the end
        const length = this.textareaTarget.value.length
        this.textareaTarget.setSelectionRange(length, length)
      } else {
        // Fallback: find textarea in form
        const textarea = this.formTarget?.querySelector('textarea')
        if (textarea) {
          textarea.focus()
          const length = textarea.value.length
          textarea.setSelectionRange(length, length)
        }
      }
    }, 150) // Slightly longer delay for smooth animation
  }
}