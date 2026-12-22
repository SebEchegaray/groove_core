import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["trigger"]
  static classes = ["expanded"]

  toggle() {
    const expanded = this.element.classList.toggle(this.expandedClass)
    this.triggerTarget.setAttribute("aria-expanded", expanded)
  }
}
