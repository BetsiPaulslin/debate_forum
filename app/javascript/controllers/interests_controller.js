import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["inputs"]

  connect() {
    this.selected = new Set()

    this.updateUI()
  }

  toggle(event) {
    const chip = event.currentTarget
    const interest = chip.dataset.interest

    if (this.selected.has(interest)) {
      this.selected.delete(interest)
    } else {
      this.selected.add(interest)
    }

    this.updateUI()
    this.syncInput()
  }

  updateUI() {
    this.element.querySelectorAll("[data-interest]").forEach(chip => {
      chip.classList.toggle(
        "selected",
        this.selected.has(chip.dataset.interest)
      )
    })
  }

  syncInput() {
    this.inputsTarget.innerHTML = ""

    this.selected.forEach((interest) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = "user[interests][]"
      input.value = interest

      this.inputsTarget.appendChild(input)
    })
  }
}