// app/javascript/controllers/chat/debate_controller.js

import BaseController from 'controllers/chat/base_controller'
import UIController from 'controllers/chat/ui_controller'

export default class DebateController extends BaseController {
  constructor(context) {
    super(context)
    this.ui = new UIController(context)
    this.waitingForTopic = false
    this.waitingForElaboration = false
    this.waitingForStartDate = false
  }

  // ============================================
  // HELPERS - Access context targets
  // ============================================

  get inputTarget() {
    return this.context.inputTarget
  }

  get messagesTarget() {
    return this.context.messagesTarget
  }

  // ============================================
  // START DEBATE CREATION
  // ============================================

  startDebateCreation() {
    this.currentStep = 1
    this.debateData = {}
    this.waitingForTitle = false
    this.waitingForDescription = false
    this.waitingForTopic = false
    this.waitingForElaboration = false
    this.waitingForStartDate = false
    this.isManualInput = false

    this.context.addMessage("Let's create a new debate! I'll guide you through it.", "assistant")

    setTimeout(() => {
      this.askCategory()
    }, 500)
  }

  // ============================================
  // STEP 1: SELECT CATEGORY
  // ============================================

  askCategory() {
    this.context.addMessage("Step 1: Select a Category", "assistant")

    fetch("/categories", {
      headers: {
        "Accept": "application/json"
      }
    }).then(response => response.json())
      .then(data => {
        const categories = data.categories || []

        const optionsDiv = document.createElement("div")
        optionsDiv.className = "flex flex-wrap gap-2 mt-2"

        categories.forEach(cat => {
          const btn = document.createElement("button")
          btn.textContent = cat.name
          btn.className = "text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:border-gold/30 hover:text-primary transition-colors"
          btn.dataset.categoryId = cat.id
          btn.dataset.categoryName = cat.name
          btn.addEventListener("click", () => {
            this.selectCategory(cat.id, cat.name)
          })
          optionsDiv.appendChild(btn)
        })

        this.messagesTarget.appendChild(optionsDiv)
        this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
      })
      .catch(() => {
        this.context.addMessage("Could not load categories. Please try again.", "system")
      })
  }

  selectCategory(id, name) {
    this.debateData.category_id = id
    this.debateData.category_name = name

    this.context.addMessage(`Selected: ${name}`, "user")

    setTimeout(() => {
      this.askTitleOrGenerate()
    }, 500)
  }

  // ============================================
  // STEP 2: AI GENERATE OR MANUAL INPUT
  // ============================================

  askTitleOrGenerate() {
    this.context.addMessage("Step 2: Debate Title & Description", "assistant")
    this.context.addMessage("Choose how you want to create your debate content:", "assistant")

    const optionsDiv = document.createElement("div")
    optionsDiv.className = "flex flex-wrap gap-2 mt-2"
    optionsDiv.innerHTML = `
      <button data-action="click->chat#useAIGenerate" 
              class="text-xs px-4 py-2 bg-gold/20 border border-gold/30 text-gold rounded-full hover:bg-gold/30 transition-colors flex items-center gap-1">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z"/></svg>
        AI Generate
      </button>
      <button data-action="click->chat#useManualInput" 
              class="text-xs px-4 py-2 bg-surface border border-border text-secondary rounded-full hover:border-gold/30 hover:text-primary transition-colors flex items-center gap-1">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z"/></svg>
        Manual Input
      </button>
      <button data-action="click->chat#cancelAction" 
              class="text-xs px-3 py-2 bg-surface border border-border text-muted rounded-full hover:bg-surfaceAlt transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/></svg>
        Cancel
      </button>
    `
    this.messagesTarget.appendChild(optionsDiv)
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
  }

  // ============================================
  // USE AI GENERATE
  // ============================================

  useAIGenerate() {
    this.context.addMessage("Let's generate a debate together!", "assistant")
    this.context.addMessage("What topic or theme would you like the debate to be about?", "assistant")

    this.inputTarget.placeholder = "e.g., AI, climate change, education..."
    this.inputTarget.focus()
    this.waitingForTopic = true
  }

  handleTopicInput() {
    const topic = this.inputTarget.value.trim()
    if (!topic) return

    this.debateData.topic = topic
    this.waitingForTopic = false
    this.context.addMessage(`Topic: ${topic}`, "user")
    this.inputTarget.value = ""

    setTimeout(() => {
      this.askTopicElaboration()
    }, 500)
  }

  askTopicElaboration() {
    this.context.addMessage("Tell me more about what you want in this debate.", "assistant")
    this.context.addMessage("For example:", "assistant")
    this.context.addMessage("• Any specific angle or perspective?", "assistant")
    this.context.addMessage("• Should it be beginner-friendly or advanced?", "assistant")
    this.context.addMessage("• Any key points you want included?", "assistant")
    this.context.addMessage("(Type 'skip' to generate now)", "assistant")

    this.inputTarget.placeholder = "Describe what you want..."
    this.inputTarget.focus()
    this.waitingForElaboration = true
  }

  handleElaborationInput() {
    const elaboration = this.inputTarget.value.trim()
    this.waitingForElaboration = false

    if (elaboration.toLowerCase() !== 'skip') {
      this.debateData.elaboration = elaboration
      this.context.addMessage(elaboration, "user")
    } else {
      this.context.addMessage("Skipping elaboration.", "user")
    }

    this.inputTarget.value = ""

    setTimeout(() => {
      this.askStartDate()
    }, 500)
  }

  // ============================================
  // STEP 3: START DATE
  // ============================================

  askStartDate() {
    this.context.addMessage("When should the debate start?", "assistant")
    this.context.addMessage("Options:", "assistant")
    this.context.addMessage("• now - Start immediately", "assistant")
    this.context.addMessage("• today - Start today at noon", "assistant")
    this.context.addMessage("• tomorrow - Start tomorrow at noon", "assistant")
    this.context.addMessage("• 2d - Start in 2 days", "assistant")
    this.context.addMessage("• 1w - Start in 1 week", "assistant")

    const optionsDiv = document.createElement("div")
    optionsDiv.className = "flex flex-wrap gap-2 mt-2"
    optionsDiv.innerHTML = `
      <button data-action="click->chat#setStartDate" data-date="now" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:border-gold/30 hover:text-primary transition-colors">
        Now
      </button>
      <button data-action="click->chat#setStartDate" data-date="today" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:border-gold/30 hover:text-primary transition-colors">
        Today
      </button>
      <button data-action="click->chat#setStartDate" data-date="tomorrow" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:border-gold/30 hover:text-primary transition-colors">
        Tomorrow
      </button>
      <button data-action="click->chat#setStartDate" data-date="2d" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:border-gold/30 hover:text-primary transition-colors">
        2 Days
      </button>
      <button data-action="click->chat#setStartDate" data-date="1w" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:border-gold/30 hover:text-primary transition-colors">
        1 Week
      </button>
    `
    this.messagesTarget.appendChild(optionsDiv)
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
    this.waitingForStartDate = true
  }

  setStartDate(event) {
    const dateValue = event.currentTarget.dataset.date
    this.debateData.start_date = dateValue
    this.waitingForStartDate = false

    const displayMap = {
      'now': 'Now',
      'today': 'Today at noon',
      'tomorrow': 'Tomorrow at noon',
      '2d': 'In 2 days at noon',
      '1w': 'In 1 week at noon'
    }
    this.context.addMessage(`Start date: ${displayMap[dateValue] || dateValue}`, "user")

    setTimeout(() => {
      this.generateDebateContent()
    }, 500)
  }

  // ============================================
  // GENERATE DEBATE CONTENT
  // ============================================

  generateDebateContent() {
    this.context.addMessage("Generating debate content...", "system")
    this.debateData.ai_generated = true

    const payload = {
      category: this.debateData.category_name,
      topic: this.debateData.topic || "",
      elaboration: this.debateData.elaboration || "",
      start_date: this.debateData.start_date || "now"
    }

    fetch("/chat/generate_debate", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
      },
      body: JSON.stringify(payload)
    })
      .then(response => response.json())
      .then(data => {
        if (data.error) {
          this.context.addMessage("Error: " + data.error, "system")
          this.askManualInput()
          return
        }

        this.debateData.title = data.title
        this.debateData.description = data.description
        this.debateData.starts_at = data.starts_at || this.calculateStartDate(this.debateData.start_date)

        this.context.addMessage("AI Generated Content:", "assistant")
        this.context.addMessage(`Title: ${data.title}`, "assistant")
        this.context.addMessage(`Description: ${data.description}`, "assistant")
        this.context.addMessage(`Starts: ${this.formatDate(this.debateData.starts_at)}`, "assistant")

        this.showConfirmOptions()
      })
      .catch(() => {
        this.context.addMessage("Failed to generate content. Please try manual input.", "system")
        this.askManualInput()
      })
  }

  calculateStartDate(startDateValue) {
    const now = new Date()

    switch (startDateValue) {
      case 'now':
        return new Date(now.getTime() + 5 * 60000)
      case 'today':
        return new Date(now.getFullYear(), now.getMonth(), now.getDate(), 12, 0, 0)
      case 'tomorrow':
        return new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1, 12, 0, 0)
      case '2d':
        return new Date(now.getFullYear(), now.getMonth(), now.getDate() + 2, 12, 0, 0)
      case '1w':
        return new Date(now.getFullYear(), now.getMonth(), now.getDate() + 7, 12, 0, 0)
      default:
        return new Date(now.getTime() + 1 * 60 * 60 * 1000)
    }
  }

  formatDate(date) {
    return date.toLocaleDateString('en-US', {
      weekday: 'short',
      month: 'short',
      day: 'numeric',
      year: 'numeric',
      hour: 'numeric',
      minute: '2-digit'
    })
  }

  showConfirmOptions() {
    const optionsDiv = document.createElement("div")
    optionsDiv.className = "flex flex-wrap gap-2 mt-2"
    optionsDiv.innerHTML = `
      <button data-action="click->chat#confirmDebate" 
              class="text-xs px-3 py-1.5 bg-green-500/10 border border-green-500/20 text-green-400 rounded-full hover:bg-green-500/20 transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>
        Use This
      </button>
      <button data-action="click->chat#editAIGenerated" 
              class="text-xs px-3 py-1.5 bg-gold/10 border border-gold/20 text-gold rounded-full hover:bg-gold/20 transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z"/></svg>
        Edit
      </button>
      <button data-action="click->chat#askManualInput" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:bg-surfaceAlt transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z"/></svg>
        Write My Own
      </button>
      <button data-action="click->chat#regenerateAI" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:bg-surfaceAlt transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"/></svg>
        Regenerate
      </button>
    `
    this.messagesTarget.appendChild(optionsDiv)
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
  }

  // ============================================
  // REGENERATE AI
  // ============================================

  regenerateAI() {
    this.context.addMessage("Regenerating...", "system")

    const payload = {
      category: this.debateData.category_name,
      topic: this.debateData.topic || "",
      elaboration: this.debateData.elaboration || "",
      start_date: this.debateData.start_date || "now"
    }

    fetch("/chat/generate_debate", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
      },
      body: JSON.stringify(payload)
    })
      .then(response => response.json())
      .then(data => {
        if (data.error) {
          this.context.addMessage("Error: " + data.error, "system")
          return
        }

        this.debateData.title = data.title
        this.debateData.description = data.description
        this.debateData.starts_at = data.starts_at || this.calculateStartDate(this.debateData.start_date)

        this.context.addMessage("New AI Generated Content:", "assistant")
        this.context.addMessage(`Title: ${data.title}`, "assistant")
        this.context.addMessage(`Description: ${data.description}`, "assistant")
        this.context.addMessage(`Starts: ${this.formatDate(this.debateData.starts_at)}`, "assistant")

        this.showConfirmOptions()
      })
      .catch(() => {
        this.context.addMessage("Failed to regenerate. Please try again.", "system")
      })
  }

  // ============================================
  // EDIT AI GENERATED CONTENT
  // ============================================

  editAIGenerated() {
    this.context.addMessage("Edit the AI generated content.", "assistant")

    const optionsDiv = document.createElement("div")
    optionsDiv.className = "flex flex-wrap gap-2 mt-2"
    optionsDiv.innerHTML = `
      <button data-action="click->chat#editTitle" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:border-gold/30 hover:text-primary transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z"/></svg>
        Edit Title
      </button>
      <button data-action="click->chat#editDescription" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:border-gold/30 hover:text-primary transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.042A8.967 8.967 0 006 3.75c-1.052 0-2.062.18-3 .512v14.25A8.987 8.987 0 016 18c2.305 0 4.408.867 6 2.292m0-14.25a8.966 8.966 0 016-2.292c1.052 0 2.062.18 3 .512v14.25A8.987 8.987 0 0018 18a8.967 8.967 0 00-6 2.292m0-14.25v14.25"/></svg>
        Edit Description
      </button>
      <button data-action="click->chat#regenerateAI" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:bg-surfaceAlt transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"/></svg>
        Regenerate
      </button>
      <button data-action="click->chat#cancelAction" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:bg-surfaceAlt transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/></svg>
        Cancel
      </button>
    `
    this.messagesTarget.appendChild(optionsDiv)
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
  }

  // ============================================
  // MANUAL INPUT
  // ============================================

  useManualInput() {
    this.debateData.ai_generated = false
    this.isManualInput = true
    this.context.addMessage("Please enter the debate title:", "assistant")
    this.inputTarget.placeholder = "Enter debate title..."
    this.inputTarget.focus()
    this.waitingForTitle = true
  }

  askManualInput() {
    this.debateData.ai_generated = false
    this.isManualInput = true
    this.context.addMessage("Please enter the debate title:", "assistant")
    this.inputTarget.placeholder = "Enter debate title..."
    this.inputTarget.focus()
    this.waitingForTitle = true
  }

  // ============================================
  // TITLE & DESCRIPTION HANDLING
  // ============================================

  handleTitleInput() {
    const title = this.inputTarget.value.trim()
    if (!title) return

    if (this.isEditingTitle) {
      this.debateData.title = title
      this.isEditingTitle = false
      this.context.addMessage(`Title updated to: ${title}`, "user")
      this.inputTarget.value = ""
      this.inputTarget.placeholder = "Ask anything..."
      this.confirmDebate()
      return
    }

    this.debateData.title = title
    this.waitingForTitle = false

    this.context.addMessage(title, "user")
    this.inputTarget.value = ""

    setTimeout(() => {
      this.context.addMessage("Now enter the debate description:", "assistant")
      this.inputTarget.placeholder = "Enter debate description..."
      this.inputTarget.focus()
      this.waitingForDescription = true
    }, 500)
  }

  handleDescriptionInput() {
    const description = this.inputTarget.value.trim()
    if (!description) return

    if (this.isEditingDescription) {
      this.debateData.description = description
      this.isEditingDescription = false
      this.context.addMessage("Description updated.", "user")
      this.inputTarget.value = ""
      this.inputTarget.placeholder = "Ask anything..."
      this.confirmDebate()
      return
    }

    this.debateData.description = description
    this.waitingForDescription = false

    this.context.addMessage(description, "user")
    this.inputTarget.value = ""
    this.inputTarget.placeholder = "Ask anything..."

    setTimeout(() => {
      this.confirmDebate()
    }, 500)
  }

  // ============================================
  // EDIT TITLE & DESCRIPTION
  // ============================================

  editTitle() {
    this.context.addMessage(`Current title: ${this.debateData.title}`, "assistant")
    this.context.addMessage("Enter the new title:", "assistant")
    this.inputTarget.placeholder = "Enter new title..."
    this.inputTarget.focus()
    this.waitingForTitle = true
    this.isEditingTitle = true
  }

  editDescription() {
    this.context.addMessage(`Current description: ${this.debateData.description}`, "assistant")
    this.context.addMessage("Enter the new description:", "assistant")
    this.inputTarget.placeholder = "Enter new description..."
    this.inputTarget.focus()
    this.waitingForDescription = true
    this.isEditingDescription = true
  }

  // ============================================
  // CONFIRM DEBATE
  // ============================================

  confirmDebate() {
    if (!this.debateData.title || !this.debateData.description) {
      this.context.addMessage("Missing title or description. Please complete all fields.", "system")
      this.askManualInput()
      return
    }

    const generatedText = this.debateData.ai_generated ? 'AI Generated' : 'Manually Written'

    const summary = `
      Debate Summary

      Category: ${this.debateData.category_name}
      Title: ${this.debateData.title}
      Description: ${this.debateData.description}
      Starts: ${this.formatDate(new Date(this.debateData.starts_at))}

      ${generatedText}

      Ready to create this debate?
    `

    this.context.addMessage(summary, "assistant")

    const optionsDiv = document.createElement("div")
    optionsDiv.className = "flex flex-wrap gap-2 mt-2"
    optionsDiv.innerHTML = `
      <button data-action="click->chat#createDebate" 
              class="text-xs px-3 py-1.5 bg-green-500/10 border border-green-500/20 text-green-400 rounded-full hover:bg-green-500/20 transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>
        Create Debate
      </button>
      <button data-action="click->chat#editAIGenerated" 
              class="text-xs px-3 py-1.5 bg-gold/10 border border-gold/20 text-gold rounded-full hover:bg-gold/20 transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z"/></svg>
        Edit
      </button>
      <button data-action="click->chat#cancelAction" 
              class="text-xs px-3 py-1.5 bg-surface border border-border text-secondary rounded-full hover:bg-surfaceAlt transition-colors">
        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/></svg>
        Cancel
      </button>
    `
    this.messagesTarget.appendChild(optionsDiv)
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
  }

  // ============================================
  // CREATE DEBATE
  // ============================================

  createDebate() {
    this.context.addMessage("Creating debate...", "system")

    const debateData = {
      debate: {
        title: this.debateData.title,
        description: this.debateData.description,
        category_id: this.debateData.category_id,
        starts_at: this.debateData.starts_at ? new Date(this.debateData.starts_at).toISOString() : new Date().toISOString(),
        discussion_duration: 48,
        voting_duration: 72
      }
    }

    fetch("/debates/create_from_chat", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
      },
      body: JSON.stringify(debateData)
    })
      .then(response => response.json())
      .then(data => {
        if (data.success) {
          this.context.addMessage("Debate created successfully!", "assistant")
          this.context.addMessage(`${this.debateData.title} is now live!`, "assistant")

          const viewBtn = document.createElement("button")
          viewBtn.textContent = "View Debate"
          viewBtn.className = "text-xs px-3 py-1.5 bg-gold/10 border border-gold/20 text-gold rounded-full hover:bg-gold/20 transition-colors mt-2"
          viewBtn.addEventListener("click", () => {
            window.location.href = `/debates/${data.slug || data.id}`
          })
          this.messagesTarget.appendChild(viewBtn)
          this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight

          this.currentStep = 0
          this.debateData = {}
          this.inputTarget.placeholder = "Ask anything..."
        } else {
          const errors = data.errors ? data.errors.join(", ") : "Unknown error"
          this.context.addMessage(`Failed to create debate: ${errors}`, "system")
        }
      })
      .catch(() => {
        this.context.addMessage("Failed to create debate. Please try again.", "system")
      })
  }

  // ============================================
  // CANCEL
  // ============================================

  cancelAction() {
    this.currentStep = 0
    this.debateData = {}
    this.waitingForTitle = false
    this.waitingForDescription = false
    this.waitingForTopic = false
    this.waitingForElaboration = false
    this.waitingForStartDate = false
    this.isEditingTitle = false
    this.isEditingDescription = false
    this.inputTarget.placeholder = "Ask anything..."
    this.context.addMessage("Action cancelled. How can I help you?", "assistant")
  }
}