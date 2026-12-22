import { Controller } from "@hotwired/stimulus"

// Loads an iframe (data-src) only when it comes into view, so the homepage
// does not pull in several SoundCloud players up front. Players inside a
// collapsed homepage section stay unloaded until the section is opened.
export default class extends Controller {
  static targets = ["frame"]

  connect() {
    if (!this.hasFrameTarget || this.frameTarget.getAttribute("src")) return

    if (!("IntersectionObserver" in window)) {
      this.load()
      return
    }

    this.observer = new IntersectionObserver((entries) => {
      if (entries.some((entry) => entry.isIntersecting)) this.load()
    }, { rootMargin: "200px 0px" })
    this.observer.observe(this.element)
  }

  disconnect() {
    this.observer?.disconnect()
  }

  load() {
    this.observer?.disconnect()
    this.frameTarget.src = this.frameTarget.dataset.src
  }
}
