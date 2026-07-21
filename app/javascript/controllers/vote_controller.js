import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]

  vote(event) {
    event.stopPropagation()

    const option = event.currentTarget
    const value = option.dataset.value
    this.inputTarget.value = option.dataset.value

    const options = this.element.querySelectorAll(".vote-option")
    const previous = this.element.dataset.prevRating

    // Toggle off
    if (option.classList.contains("selected")) {
      option.classList.remove("selected", "saved")

      delete this.element.dataset.prevRating

      this.dispatch("changed", {
        detail: {
          previous,
          current: null
        }
      })

      return
    }

    options.forEach(el => {
      el.classList.remove("selected", "saved")
    })

    option.classList.add("selected")

    this.element.dataset.prevRating = value


    this.dispatch("changed", {
      detail: {
        previous,
        current: value
      }
    })
  }
}