// app/javascript/controllers/chat/ui_controller.js
import BaseController from 'controllers/chat/base_controller'

export default class UIController {
  constructor(context) {
    this.context = context
  }

  toggle(event) {
    event.preventDefault()
    this.isOpen = !this.isOpen

    if (this.isOpen) {
      this.context.containerTarget.classList.remove("hidden")
      this.context.containerTarget.classList.add("block")
      this.context.toggleButtonTarget.innerHTML = this.context.closeIcon()
      this.context.inputTarget.focus()
    } else {
      this.context.containerTarget.classList.add("hidden")
      this.context.containerTarget.classList.remove("block")
      this.context.toggleButtonTarget.innerHTML = this.context.chatIcon()
    }
  }

  addMessage(text, role) {
    const messageDiv = document.createElement("div")
    messageDiv.className = `chat-message flex items-start gap-2 ${role === 'user' ? 'justify-end' : ''}`

    const avatar = document.createElement("div")
    avatar.className = `w-6 h-6 rounded-full flex items-center justify-center text-xs font-medium flex-shrink-0 ${role === 'user'
        ? 'bg-gold/20 text-gold order-2'
        : role === 'assistant'
          ? 'bg-blue-500/20 text-blue-400 order-1'
          : 'bg-red-500/20 text-red-400 order-1'
      }`

    if (role === 'user') {
      avatar.innerHTML = `<svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/></svg>`
    } else if (role === 'assistant') {
      avatar.innerHTML = `<svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z"/></svg>`
    } else {
      avatar.innerHTML = `<svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"/></svg>`
    }

    const bubble = document.createElement("div")
    bubble.className = `px-3 py-2 rounded-lg text-sm max-w-[80%] whitespace-pre-wrap ${role === 'user'
        ? 'bg-gold/10 text-gold order-1'
        : role === 'assistant'
          ? 'bg-surface border border-border text-secondary order-2'
          : 'bg-red-500/10 border border-red-500/20 text-red-400 order-2'
      }`
    bubble.innerHTML = text.replace(/\n/g, '<br>')

    if (role === 'user') {
      messageDiv.appendChild(bubble)
      messageDiv.appendChild(avatar)
    } else {
      messageDiv.appendChild(avatar)
      messageDiv.appendChild(bubble)
    }

    this.context.messagesTarget.appendChild(messageDiv)
    this.context.messagesTarget.scrollTop = this.context.messagesTarget.scrollHeight
  }

  setLoading(loading) {
    if (loading) {
      this.context.sendButtonTarget.disabled = true
      this.context.sendButtonTarget.innerHTML = this.loadingIcon()
      this.context.inputTarget.disabled = true
    } else {
      this.context.sendButtonTarget.disabled = false
      this.context.sendButtonTarget.innerHTML = this.sendIcon()
      this.context.inputTarget.disabled = false
      this.context.inputTarget.focus()
    }
  }

  chatIcon() {
    return `<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"/></svg>`
  }

  closeIcon() {
    return `<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/></svg>`
  }

  sendIcon() {
    return `<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8"/></svg>`
  }

  loadingIcon() {
    return `<svg class="w-4 h-4 animate-spin" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"/></svg>`
  }
}