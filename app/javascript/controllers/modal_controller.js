// app/javascript/controllers/modal_controller.js

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["modal", "overlay"]

  openModal(event) {
    event.preventDefault()
    
    const modalPath = event.currentTarget.dataset.modalPath
    
    if (!modalPath) {
      console.error('No modal path provided')
      return
    }
    
    fetch(modalPath, {
      headers: {
        'Accept': 'text/vnd.turbo-stream.html',
        'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
      }
    })
    .then(response => response.text())
    .then(html => {
      var existing = document.getElementById('report-modal');
      if (existing) existing.remove();
      document.body.insertAdjacentHTML('beforeend', html);
      
      // Modal will be found by the observer
    })
    .catch(error => {
      console.error('Error loading modal:', error);
    })
  }

  showModal() {
    if (this.hasModalTarget) {
      this.modalTarget.style.opacity = '1'
      this.modalTarget.style.transform = 'scale(1)'
    }
  }

  close(event) {
    if (event) event.preventDefault()
    this.closeModal()
  }

  closeOnOverlay(event) {
    if (event.target === this.element) {
      this.closeModal()
    }
  }

  closeModal() {
    if (this.hasModalTarget) {
      this.modalTarget.style.opacity = '0'
      this.modalTarget.style.transform = 'scale(0.9)'
      setTimeout(() => {
        if (this.hasModalTarget) {
          this.modalTarget.remove()
        }
      }, 200)
    }
  }

  handleKeydown(event) {
    if (event.key === "Escape") {
      this.closeModal()
    }
  }

  connect() {
    document.addEventListener("keydown", this.handleKeydown.bind(this))
    
    // Observer to find modal when inserted
    const observer = new MutationObserver((mutations) => {
      mutations.forEach((mutation) => {
        if (mutation.type === 'childList') {
          // Find modal with data-controller="modal" that has modal target
          const modal = document.querySelector('[data-controller="modal"]')
          if (modal) {
            // If this controller instance has modal target, show it
            if (this.hasModalTarget) {
              setTimeout(() => {
                this.showModal()
              }, 10)
            }
          }
        }
      })
    })
    
    observer.observe(document.body, { 
      childList: true 
    })
  }

  disconnect() {
    document.removeEventListener("keydown", this.handleKeydown.bind(this))
  }
}