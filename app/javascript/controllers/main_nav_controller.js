import { Controller } from "@hotwired/stimulus"

// Folds the main navigation into a menu on small screens. The links are only
// hidden once this controller is running (the `main-nav--js` class), so the
// navigation never disappears if JavaScript fails to load.
export default class extends Controller {
  static targets = ["toggle", "label", "list"]

  connect() {
    this.element.classList.add("main-nav--js")
    this.close()

    // Matches the lg breakpoint, where the full row of links comes back.
    this.desktop = window.matchMedia("(min-width: 992px)")
    this.closeOnDesktop = (event) => { if (event.matches) this.close() }
    this.desktop.addEventListener("change", this.closeOnDesktop)
  }

  disconnect() {
    this.desktop?.removeEventListener("change", this.closeOnDesktop)
    this.element.classList.remove("main-nav--js")
  }

  toggle() {
    this.isOpen ? this.close() : this.open()
  }

  open() {
    this.element.classList.add("main-nav--open")
    this.toggleTarget.setAttribute("aria-expanded", "true")
    this.labelTarget.textContent = "Close"
  }

  close() {
    this.element.classList.remove("main-nav--open")
    this.toggleTarget.setAttribute("aria-expanded", "false")
    this.labelTarget.textContent = "Menu"
  }

  // Escape closes the menu and gives focus back to the button.
  escape() {
    if (!this.isOpen) return
    this.close()
    this.toggleTarget.focus()
  }

  clickOutside(event) {
    if (this.isOpen && !this.element.contains(event.target)) this.close()
  }

  get isOpen() {
    return this.element.classList.contains("main-nav--open")
  }
}
