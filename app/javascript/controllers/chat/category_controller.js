// app/javascript/controllers/chat/category_controller.js

import BaseController from 'controllers/chat/base_controller'
import UIController from 'controllers/chat/ui_controller'

export default class CategoryController extends BaseController {
  constructor(context) {
    super(context)
    this.ui = new UIController(context)
    this.categoryName = ""
  }

  startCategoryRequest() {
    this.context.addMessage("Request a new category!", "assistant")
    this.context.addMessage("Please enter the category name:", "assistant")
    
    this.context.inputTarget.placeholder = "Enter category name..."
    this.context.inputTarget.focus()
    this.waitingForCategory = true
  }

  handleCategoryInput() {
    const name = this.context.inputTarget.value.trim()
    if (!name) return
    
    this.categoryName = name
    this.waitingForCategory = false
    this.context.addMessage(name, "user")
    this.context.inputTarget.value = ""
    this.context.inputTarget.placeholder = "Ask anything..."
    
    this.context.addMessage("Please provide a brief description for this category:", "assistant")
    this.waitingForCategoryDescription = true
    this.context.inputTarget.placeholder = "Enter category description..."
    this.context.inputTarget.focus()
  }

  handleCategoryDescriptionInput() {
    const description = this.context.inputTarget.value.trim()
    if (!description) return
    
    this.waitingForCategoryDescription = false
    this.context.addMessage(description, "user")
    this.context.inputTarget.value = ""
    this.context.inputTarget.placeholder = "Ask anything..."
    
    fetch("/categories", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
      },
      body: JSON.stringify({
        category: {
          name: this.categoryName,
          description: description
        }
      })
    })
    .then(response => response.json())
    .then(data => {
      if (data.success) {
        this.context.addMessage("Category request submitted!", "assistant")
        this.context.addMessage("We'll review it and get back to you shortly.", "assistant")
      } else {
        this.context.addMessage("Failed to submit request. Please try again.", "system")
      }
    })
    .catch(() => {
      this.context.addMessage("Failed to submit request. Please try again.", "system")
    })
  }
}