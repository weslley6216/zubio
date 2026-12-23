import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.#format()
  }

  format() {
    this.#format()
  }

  #format() {
    const digits = this.element.value.replace(/\D/g, "").replace(/^55(?=\d{10,11}$)/, "").slice(0, 11)
    this.element.value = this.#masked(digits)
  }

  #masked(digits) {
    if (digits.length === 0) return ""
    const ddd = digits.slice(0, 2)
    if (digits.length <= 2) return `(${ddd}`
    const rest = digits.slice(2)
    const pivot = digits.length > 10 ? 5 : 4
    const head = rest.slice(0, pivot)
    const tail = rest.slice(pivot)
    return tail ? `(${ddd}) ${head}-${tail}` : `(${ddd}) ${head}`
  }
}
