import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "tagContainer",
    "search",
    "results",
    "hiddenFields",
    "topics"
  ]

  connect() {
    this.topics = JSON.parse(this.topicsTarget.value)

    this.selected = Array.from(
      this.hiddenFieldsTarget.querySelectorAll("input")
    ).map(input => input.value)

    this.renderTags()
  }

  filter() {
    const query = this.searchTarget.value.trim().toLowerCase()

    if (!query) {
      this.hideResults()
      return
    }

    const matches = this.topics.filter(topic =>
      topic.toLowerCase().includes(query) &&
      !this.selected.includes(topic)
    )

    this.renderResults(matches)
  }

  renderResults(matches) {
    if (matches.length === 0) {
      this.hideResults()
      return
    }

    this.resultsTarget.innerHTML = matches
      .slice(0, 8)
      .map(topic => `
        <button
          type="button"
          class="item block w-full px-3 py-2 text-left hover:bg-surface"
          data-action="click->profile-interests#select"
          data-interest="${topic}">
          ${topic}
        </button>
      `)
      .join("")

    this.resultsTarget.classList.remove("hidden")
  }

  select(event) {
    const interest = event.currentTarget.dataset.interest

    if (!this.selected.includes(interest)) {
      this.selected.push(interest)
    }

    this.searchTarget.value = ""
    this.hideResults()

    this.renderTags()
    this.syncHiddenFields()
  }

  remove(event) {
    const interest = event.currentTarget.dataset.interest

    this.selected = this.selected.filter(i => i !== interest)

    this.renderTags()
    this.syncHiddenFields()
  }

  renderTags() {
    this.tagContainerTarget.innerHTML = this.selected
      .map(interest => `
        <span class="tag-chip">
          ${interest}
          <button
            type="button"
            class="remove"
            data-action="click->profile-interests#remove"
            data-interest="${interest}">
            &times;
          </button>
        </span>
      `)
      .join("")
  }

  syncHiddenFields() {
    this.hiddenFieldsTarget.innerHTML = ""

    this.selected.forEach(interest => {
      this.hiddenFieldsTarget.insertAdjacentHTML(
        "beforeend",
        `<input type="hidden" name="user[interests][]" value="${interest}">`
      )
    })
  }

  keydown(event) {
    if (event.key === "Escape") {
      this.hideResults()
      return
    }

    if (event.key === "Enter") {
      event.preventDefault()

      const first = this.resultsTarget.querySelector("[data-interest]")
      if (first) first.click()
    }
  }

  hideResults() {
    this.resultsTarget.innerHTML = ""
    this.resultsTarget.classList.add("hidden")
  }
}