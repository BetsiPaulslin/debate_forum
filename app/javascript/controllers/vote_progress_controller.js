import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "progressBar",
    "progressLabel",
    "percentage",
    "remaining",
    "excellent",
    "good",
    "moderate",
    "weak",
    "stickyProgressBar",
    "stickyProgressLabel",
    "stickyPercentage",
    "stickyBar",
    "submitButton"
  ]

  static values = {
    total: Number
  }

 connect() {
  this.refreshCounts()
  this.updateUI()
}

update() {
  this.refreshCounts()
  this.updateUI()
}

refreshCounts() {
  const selectedOptions = this.element.querySelectorAll(".vote-option.selected")

  this.counts = {
    excellent: 0,
    good: 0,
    moderate: 0,
    weak: 0
  }

  selectedOptions.forEach((button) => {
    const label = button
      .querySelector(".option-label")
      ?.textContent.trim()
      .toLowerCase()

    if (label in this.counts) {
      this.counts[label]++
    }
  })

  this.ratedCount = selectedOptions.length
}

updateUI() {
  const pct = this.totalValue === 0
    ? 0
    : Math.round((this.ratedCount / this.totalValue) * 100)

  if(this.hasProgressBarTarget){
    this.progressBarTarget.style.width = `${pct}%`
  }
  if(this.hasProgressLabelTarget){
    this.progressLabelTarget.textContent =
      `${this.ratedCount} / ${this.totalValue} rated`
  }

  this.percentageTarget.textContent = `${pct}% complete`
  this.remainingTarget.textContent =
    `${this.totalValue - this.ratedCount} remaining`

  this.excellentTarget.textContent = this.counts.excellent
  this.goodTarget.textContent = this.counts.good
  this.moderateTarget.textContent = this.counts.moderate
  this.weakTarget.textContent = this.counts.weak

  this.stickyProgressBarTarget.style.width = `${pct}%`
  this.stickyProgressLabelTarget.textContent =
    `${this.ratedCount} / ${this.totalValue} rated`
  this.stickyPercentageTarget.textContent = `${pct}%`

  this.stickyBarTarget.classList.toggle(
    "visible",
    this.ratedCount > 0
  )

  this.submitButtonTarget.disabled =
    this.ratedCount !== this.totalValue
}
}