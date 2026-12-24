import { Controller } from "@hotwired/stimulus"

const SELECTED = [ "ring-[3px]", "ring-inset", "ring-(--theme-accent)" ]

export default class extends Controller {
  static targets = [ "frame" ]

  connect() {
    this.desktop = window.matchMedia("(min-width: 64rem)")
    this.desktop.addEventListener("change", this.apply)
    this.apply()
  }

  disconnect() {
    this.desktop.removeEventListener("change", this.apply)
  }

  apply = () => {
    const links = this.#links()
    if (this.desktop.matches) {
      links.forEach((link) => link.setAttribute("data-turbo-frame", this.frameTarget.id))
      if (!this.frameTarget.getAttribute("src") && links[0]) this.frameTarget.setAttribute("src", links[0].href)
      this.#markSelected(links.find((link) => link.href === this.frameTarget.src))
    } else {
      links.forEach((link) => link.removeAttribute("data-turbo-frame"))
      this.#markSelected(null)
    }
  }

  select(event) {
    const link = event.target.closest("a[href]")
    if (link && this.desktop.matches) this.#markSelected(link)
  }

  #links() {
    return [ ...this.element.querySelectorAll("[data-catalog] a[href]") ]
  }

  #markSelected(link) {
    this.#links().forEach((candidate) => candidate.closest("li")?.classList.remove(...SELECTED))
    link?.closest("li")?.classList.add(...SELECTED)
  }
}
