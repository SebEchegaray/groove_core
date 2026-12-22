import { Controller } from "@hotwired/stimulus"
import Lenis from "lenis"

// Smooth wheel scrolling. Touch screens and reduced-motion users keep native
// scrolling. Lives on <body>, so each Turbo visit starts a fresh instance.
export default class extends Controller {
  connect() {
    this.lenis = new Lenis({ autoRaf: true, stopInertiaOnNavigate: true })
    this.sync = () => this.lenis.resize()
    document.addEventListener("turbo:load", this.sync)
  }

  disconnect() {
    document.removeEventListener("turbo:load", this.sync)
    this.lenis.destroy()
    this.lenis = null
  }
}
