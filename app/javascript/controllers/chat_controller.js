import { Controller } from "@hotwired/stimulus"
import CommandsController from 'controllers/chat/commands_controller'
import DebateController from 'controllers/chat/debate_controller'
import CategoryController from 'controllers/chat/category_controller'
import TopicsController from 'controllers/chat/topics_controller'
import UIController from 'controllers/chat/ui_controller'

export default class extends Controller {
  static targets = ["container", "messages", "input", "sendButton", "toggleButton"]

  connect() {
    this.currentUserAdmin = this.element.dataset.chatCurrentUserAdmin === 'true'

    this.ui = new UIController(this)
    this.commandsController = new CommandsController(this)
    this.debateController = new DebateController(this)
    this.categoryController = new CategoryController(this)
    this.topicsController = new TopicsController(this)

    this.commandsController.context = this
    this.debateController.context = this
    this.categoryController.context = this
    this.topicsController.context = this

    // Set admin status on commands controller
    this.commandsController.isAdmin = this.currentUserAdmin

    this.addMessage("Hi! I'm your AI assistant. Type /help to see what I can do.", "assistant")
  }

  toggle(event) {
    this.ui.toggle(event)
  }

  sendMessage(event) {
    event.preventDefault()

    const message = this.inputTarget.value.trim()
    if (!message) return

    if (message.startsWith('/')) {
      this.commandsController.handleCommand(message)
      this.inputTarget.value = ""
      this.inputTarget.focus()
      return
    }

    if (this.debateController.waitingForTopic) {
      this.debateController.handleTopicInput()
      return
    }

    if (this.debateController.waitingForElaboration) {
      this.debateController.handleElaborationInput()
      return
    }

    if (this.debateController.waitingForTitle) {
      this.debateController.handleTitleInput()
      return
    }

    if (this.debateController.waitingForDescription) {
      this.debateController.handleDescriptionInput()
      return
    }

    if (this.categoryController.waitingForCategory) {
      this.categoryController.handleCategoryInput()
      return
    }

    if (this.categoryController.waitingForCategoryDescription) {
      this.categoryController.handleCategoryDescriptionInput()
      return
    }

    // Normal message - send to AI
    this.addMessage(message, "user")
    this.inputTarget.value = ""
    this.ui.setLoading(true)

    fetch("/chat", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
      },
      body: JSON.stringify({ message: message })
    })
      .then(response => response.json())
      .then(data => {
        this.ui.setLoading(false)
        if (data.error) {
          this.addMessage("Error: " + data.error, "system")
        } else {
          this.addMessage(data.response, "assistant")
        }
      })
      .catch(error => {
        this.ui.setLoading(false)
        this.addMessage("Error: " + error.message, "system")
      })
  }

  addMessage(text, role) {
    this.ui.addMessage(text, role)
  }

  chatIcon() {
    return this.ui.chatIcon()
  }

  closeIcon() {
    return this.ui.closeIcon()
  }

  sendIcon() {
    return this.ui.sendIcon()
  }

  loadingIcon() {
    return this.ui.loadingIcon()
  }

  handleKeydown(event) {
    if (event.key === "Enter" && !event.shiftKey) {
      event.preventDefault()
      this.sendMessage(event)
    }
  }

  useAIGenerate() {
    this.debateController.useAIGenerate()
  }

  useManualInput() {
    this.debateController.useManualInput()
  }

  confirmDebate() {
    this.debateController.confirmDebate()
  }

  createDebate() {
    this.debateController.createDebate()
  }

  editAIGenerated() {
    this.debateController.editAIGenerated()
  }

  regenerateAI() {
    this.debateController.regenerateAI()
  }

  editTitle() {
    this.debateController.editTitle()
  }

  editDescription() {
    this.debateController.editDescription()
  }

  cancelAction() {
    this.debateController.cancelAction()
    this.categoryController.cancelAction()
    this.inputTarget.placeholder = "Ask anything..."
  }

  setStartDate(event) {
    this.debateController.setStartDate(event)
  }
}