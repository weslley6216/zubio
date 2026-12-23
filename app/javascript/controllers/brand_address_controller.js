import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["name", "address", "namePreview"]
  static values = { suffix: String, maxLength: Number }

  connect() {
    this.render()
  }

  render() {
    const slug = this.#slugify(this.nameTarget.value)
    const address = slug ? `${slug}.${this.suffixValue}` : this.suffixValue
    this.addressTargets.forEach((target) => { target.textContent = address })
    this.namePreviewTargets.forEach((target) => { target.textContent = this.nameTarget.value })
  }

  #slugify(value) {
    return value
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "")
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-+|-+$/g, "")
      .slice(0, this.maxLengthValue)
  }
}
