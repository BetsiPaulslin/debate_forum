// app/javascript/controllers/chat/topics_controller.js

import BaseController from 'controllers/chat/base_controller'
import UIController from 'controllers/chat/ui_controller'

export default class TopicsController extends BaseController {
  constructor(context) {
    super(context)
    this.ui = new UIController(context)
  }

  showTopics() {
    this.context.addMessage("Fetching popular topics...", "system")
    
    fetch("/topics/popular")
      .then(response => response.json())
      .then(data => {
        if (data.topics && data.topics.length > 0) {
          let topicsText = "Popular Topics\n\n"
          data.topics.forEach((topic, index) => {
            topicsText += `${index + 1}. ${topic.name} - ${topic.count} debates\n`
          })
          this.context.addMessage(topicsText, "assistant")
        } else {
          this.context.addMessage("No popular topics found yet. Start a debate!", "assistant")
        }
      })
    .catch(() => {
      this.context.addMessage("Could not fetch popular topics. Please try again.", "system")
    })
  }
}