// app/javascript/controllers/chat/base_controller.js

export default class BaseController {
  constructor(context) {
    this.context = context
    this.isOpen = false
    this.currentStep = 0
    this.debateData = {}
    this.waitingForTitle = false
    this.waitingForDescription = false
    this.waitingForCategory = false
    this.waitingForCategoryDescription = false
    this.isEditingTitle = false
    this.isEditingDescription = false
    this.isManualInput = false
    this.categoryName = ""
  }


  cancelAction() {
    this.currentStep = 0
    this.debateData = {}
    this.waitingForTitle = false
    this.waitingForDescription = false
    this.waitingForCategory = false
    this.waitingForCategoryDescription = false
    this.isEditingTitle = false
    this.isEditingDescription = false
    this.context.inputTarget.placeholder = "Ask anything..."
    this.context.addMessage("Action cancelled. How can I help you?", "assistant")
  }
}