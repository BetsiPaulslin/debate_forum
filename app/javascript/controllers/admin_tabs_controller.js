// app/javascript/controllers/admin_tabs_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab"]

  switch(event) {    
    // Update active tab styling
    this.tabTargets.forEach(tab => {
      tab.classList.toggle("active", tab.dataset.tab === event.currentTarget.dataset.tab)
    })
  }
}