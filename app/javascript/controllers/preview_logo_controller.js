import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.sync()
  }

  sync() {
    const logo = document.querySelector('[data-logo-target="preview"]')
    const image = this.element.querySelector("[data-brand-logo], [data-brand-logo-slot]")
    const initial = this.element.querySelector("[data-brand-initial]")

    if (!logo.hidden) image.src = logo.src
    image.hidden = logo.hidden
    if (initial) initial.hidden = !logo.hidden
  }
}
