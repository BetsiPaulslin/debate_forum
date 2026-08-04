// app/javascript/controllers/chat/commands_controller.js

import BaseController from 'controllers/chat/base_controller'
import UIController from 'controllers/chat/ui_controller'

export default class CommandsController extends BaseController {
  constructor(context) {
    super(context)
    this.ui = new UIController(context)
  }

  handleCommand(message) {
    const [command, ...args] = message.split(' ')
    const cmd = command.toLowerCase()
    
    const commands = {
      '/help': { description: 'Show available commands', handler: this.showHelp.bind(this) },
      '/category': { description: 'Request a new category', handler: this.context.categoryController.startCategoryRequest.bind(this.context.categoryController) },
      '/topics': { description: 'Show popular topics', handler: this.context.topicsController.showTopics.bind(this.context.topicsController) },
      '/clear': { description: 'Clear chat history', handler: this.clearChat.bind(this) }
    }

    if (this.isAdmin) {
      commands['/debate'] = { description: 'Create a new debate', handler: this.context.debateController.startDebateCreation.bind(this.context.debateController) }
      commands['/category'] = { description: 'Create a new category', handler: this.context.categoryController.startCategoryRequest.bind(this.context.categoryController) }
    }
    
    if (commands[cmd]) {
      commands[cmd].handler(args)
    } else {
      this.context.addMessage(`Unknown command: ${cmd}. Type /help to see available commands.`, "system")
    }
  }

  showHelp() {
    let helpText = "Available Commands\n\n"
    helpText += "/help - Show available commands\n"
    helpText += "/debate - Create a new debate\n"
    helpText += "/category - Request a new category\n"
    helpText += "/topics - Show popular topics\n"
    helpText += "/clear - Clear chat history\n"
    helpText += "\nYou can also ask me anything about debates, topics, or the platform!"
    
    this.context.addMessage(helpText, "assistant")
  }

  clearChat() {
    this.context.messagesTarget.innerHTML = ""
    this.context.addMessage("Chat history cleared. How can I help you?", "assistant")
  }
}