import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "panel"]

  connect() {
    const activeTab =
      this.tabTargets.find(tab => tab.classList.contains("active")) ||
      this.tabTargets[0]

    if (activeTab) this.show(activeTab.dataset.tab)
  }

  switch(event) {
    event.preventDefault()
    this.show(event.currentTarget.dataset.tab)
  }

  show(name) {
    this.tabTargets.forEach(tab => {
      tab.classList.toggle("active", tab.dataset.tab === name)
    })

    this.panelTargets.forEach(panel => {
      panel.classList.toggle("hidden", panel.dataset.tab !== name)
    })
  }
}