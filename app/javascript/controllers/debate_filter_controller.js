import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  search(event) {
    // Debounce search
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.element.closest('form').submit()
    }, 300)
  }

  sort(event) {
    event.currentTarget.closest('form').submit()
  }
}