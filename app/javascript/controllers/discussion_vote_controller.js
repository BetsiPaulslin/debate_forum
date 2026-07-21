import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["count", "upvote", "downvote"]

  upvote(event) {
    event.preventDefault()
    this.discussionVote('up')
  }

  downvote(event) {
    event.preventDefault()
    this.discussionVote('down')
  }

  discussionVote(value) {
    const claimId = this.element.dataset.claimId
    const debateId = this.element.dataset.debateId
    const discussionVoteId = this.element.dataset.discussionVoteId || null
    const currentVote = this.getCurrentVote()

    debugger

    // If clicking same vote, remove it
    if (currentVote === value) {
      this.removeVote(claimId, debateId)
      return
    }

    const url = `/debates/${debateId}/claims/${claimId}/discussion_vote`
    const formData = new FormData()
    formData.append('discussion_vote[vote_value]', value)
    let formMethod = "POST"
    if(discussionVoteId){
      formMethod = "PATCH"
    }
    
    // Use fetch with proper headers
    fetch(url, {
      method: formMethod,
      headers: {
        'Accept': 'text/vnd.turbo-stream.html',
        'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
      },
      body: formData
    })
    .then(response => response.text())
    .then(html => {
      Turbo.renderStreamMessage(html)
    })
    .catch(error => console.error('Error:', error))
    
  }

  removeVote(claimId, debateId) {
    fetch(`/debates/${debateId}/claims/${claimId}/discussion_vote`, {
      method: 'DELETE',
      headers: {
        'Accept': 'text/vnd.turbo-stream.html',
        'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
      }
    })
    .then(response => response.text())
    .then(html => {
      Turbo.renderStreamMessage(html)
    })
    .catch(error => console.error('Error:', error))
  }

  getCurrentVote() {
    const vote_button = event.currentTarget.querySelector('svg')

    if (vote_button && vote_button.classList.contains('text-gold')) {
      return 'up'
    }
    if (vote_button && vote_button.classList.contains('text-danger')) {
      return 'down'
    }
    return null
  }
}