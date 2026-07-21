// app/javascript/controllers/tag_input_controller.js

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "hidden", "tagList"]
  static MAX_TAGS = 10

  connect() {
    this.tags = this.parseTags(this.hiddenTarget.value)
    this.renderTags()
    this.updateCount()
  }

  parseTags(value) {
    if (!value) return []
    return value.split(",").map(t => t.trim()).filter(t => t.length > 0)
  }

  addTag() {
    const input = this.inputTarget
    const value = input.value.trim()
    
    if (!value) return
    
    // Extract hashtag
    const tag = value.replace(/^#/, "").toLowerCase()
    
    if (tag && !this.tags.includes(tag) && this.tags.length < this.constructor.MAX_TAGS) {
      this.tags.push(tag)
      this.updateInput()
      this.renderTags()
      this.updateCount()
    }
    
    input.value = ""
  }

  removeTag(event) {
    const tag = event.currentTarget.dataset.tag
    this.tags = this.tags.filter(t => t !== tag)
    this.updateInput()
    this.renderTags()
    this.updateCount()
  }

  updateInput() {
    this.hiddenTarget.value = this.tags.join(", ")
  }

  renderTags() {
    if (this.hasTagListTarget) {
      this.tagListTarget.innerHTML = this.tags.map(tag => `
        <span class="interest-chip">
          #${tag}
          <button type="button" 
                  data-action="click->tag-input#removeTag" 
                  data-tag="${tag}" 
                  class="tag-remove">
            ×
          </button>
        </span>
      `).join("")
    }
  }

  updateCount() {
    const count = this.tags.length
    const max = this.constructor.MAX_TAGS
    const countElement = this.element.querySelector('.tag-count')
    if (countElement) {
      countElement.textContent = `${count}/${max}`
      if (count >= max) {
        countElement.style.color = '#ef4444'
        this.inputTarget.disabled = true
        this.inputTarget.placeholder = "Max tags reached"
      } else {
        countElement.style.color = '#6b7280'
        this.inputTarget.disabled = false
        this.inputTarget.placeholder = "Type #hashtag and press Enter"
      }
    }
  }

  handleKeydown(event) {
    if (event.key === "Enter") {
      event.preventDefault()
      this.addTag()
    }
    
    if (event.key === "Backspace" && this.inputTarget.value === "" && this.tags.length > 0) {
      this.tags.pop()
      this.updateInput()
      this.renderTags()
      this.updateCount()
    }
  }

  handleInput(event) {
    const input = event.currentTarget
    const value = input.value
    
    // Auto-complete # when typing
    const words = value.split(/\s+/)
    const lastWord = words[words.length - 1]
    
    if (lastWord && !lastWord.startsWith("#") && lastWord.length > 0 && !value.endsWith(" ")) {
      const newValue = words.slice(0, -1).join(" ") + (words.length > 1 ? " " : "") + "#" + lastWord
      input.value = newValue
    }
  }
}