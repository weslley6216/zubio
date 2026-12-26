import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "period"]
  static values = { open: String }
  static classes = ["active", "resting"]

  connect() {
    this.desktop = window.matchMedia("(min-width: 64rem)")
    this.desktop.addEventListener("change", this.apply)
    this.apply()
  }

  disconnect() {
    this.desktop.removeEventListener("change", this.apply)
  }

  apply = () => {
    if (this.desktop.matches) {
      this.periodTargets.forEach((period) => { period.hidden = false })
      return
    }
    this.periodTargets.forEach((period) => { period.hidden = period.dataset.periodKey !== this.openValue })
    this.tabTargets.forEach((tab) => this.#paint(tab, tab.dataset.periodKey === this.openValue))
  }

  select(event) {
    this.openValue = event.currentTarget.dataset.periodKey
    this.apply()
  }

  #paint(tab, active) {
    tab.setAttribute("aria-pressed", String(active))
    tab.classList.remove(...(active ? this.restingClasses : this.activeClasses))
    tab.classList.add(...(active ? this.activeClasses : this.restingClasses))
  }
}
