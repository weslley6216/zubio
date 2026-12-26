import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["schedule", "data"]
  static values = { start: { type: String, default: "schedule" } }

  connect() {
    this.#show(this.startValue)
  }

  next(event) {
    event.preventDefault()
    this.#show("data")
    window.scrollTo(0, 0)
  }

  back(event) {
    if (!this.hasDataTarget || this.dataTarget.hidden) return

    event.preventDefault()
    this.#show("schedule")
  }

  #show(step) {
    if (this.hasScheduleTarget) this.scheduleTarget.hidden = step !== "schedule"
    if (this.hasDataTarget) this.dataTarget.hidden = step !== "data"
  }
}
