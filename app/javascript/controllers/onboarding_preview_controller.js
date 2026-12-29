import { Controller } from "@hotwired/stimulus"
import { compactDurationLabel, compactPriceLabel } from "onboarding/service_format"
import { showcaseLine } from "onboarding/working_hours_summary"

const HIGHLIGHT_CLASSES = [ "outline-2", "outline-dashed", "outline-offset-2", "outline-(--theme-accent)" ]

export default class extends Controller {
  connect() {
    this.render()
  }

  render() {
    const root = this.element.closest('[data-controller~="onboarding"]')
    if (!root) return

    const cards = this.element.querySelector("[data-preview-cards]")
    const template = this.element.querySelector("template[data-preview-card-template]")
    if (cards && template) this.#renderCards(root, cards, template)

    const prompt = this.element.querySelector("[data-preview-prompt]")
    if (prompt) this.#renderPrompt(root, prompt)
  }

  #renderCards(root, cards, template) {
    const services = this.#draftServices(root)

    cards.querySelectorAll("[data-preview-card]").forEach((card) => card.remove())
    cards.querySelectorAll("[data-preview-blank-card]").forEach((card) => { card.hidden = services.length > 0 })

    services.forEach((service) => cards.appendChild(this.#buildCard(template, service)))
  }

  #draftServices(root) {
    const services = [ ...root.querySelectorAll("[data-service-row]") ].map((row) => ({
      name: row.querySelector('[data-service-field="name"]').value,
      durationMinutes: row.querySelector('[data-service-field="duration_minutes"]').value,
      price: row.querySelector('[data-service-field="price"]').value,
      highlight: false
    }))

    if (root.hasAttribute("data-onboarding-draft-ready")) {
      services.push({
        name: root.querySelector("#service_name").value,
        durationMinutes: root.querySelector("#service_duration_minutes").value,
        price: root.querySelector("#service_price").value,
        highlight: true
      })
    }

    return services
  }

  #buildCard(template, service) {
    const fragment = template.content.cloneNode(true)
    const card = fragment.querySelector("[data-preview-card]")
    card.querySelector("[data-preview-card-name]").textContent = service.name
    card.querySelector("[data-preview-card-duration]").textContent = compactDurationLabel(service.durationMinutes)
    card.querySelector("[data-preview-card-price]").textContent = compactPriceLabel(service.price)
    if (service.highlight) card.classList.add(...HIGHLIGHT_CLASSES)
    return card
  }

  #renderPrompt(root, prompt) {
    const weekdays = [ ...root.querySelectorAll('input[name="working_hours[weekdays][]"]:checked') ].map((checkbox) => parseInt(checkbox.value, 10))
    const opensAt = root.querySelector("#working_hours_opens_at")?.value
    const closesAt = root.querySelector("#working_hours_closes_at")?.value
    prompt.textContent = showcaseLine(weekdays, opensAt, closesAt) ?? "Horários a definir"
  }
}
