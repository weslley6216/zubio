import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    const field = this.element.querySelector('[aria-invalid="true"]')
    if (!field) return

    field.focus({ preventScroll: true })
    field.scrollIntoView({ block: "center" })
  }
}
