import { Controller } from "@hotwired/stimulus"

const SUMMARY_SEPARATOR = " · "
const CONFIRM_LABEL = "Confirmar"

export default class extends Controller {
  static targets = [
    "slot", "input", "submit", "time", "day", "takenNotice", "dataStep", "prompt", "summary",
    "summaryService", "summaryDay", "summaryMeta", "confirm", "dataTime"
  ]
  static values = {
    label: { type: String, default: "Confirmar" }, includeDay: { type: Boolean, default: false }, day: String,
    emptyLabel: String, timePrefix: { type: String, default: "às " }, appendTime: { type: Boolean, default: true }
  }

  connect() {
    const preselected = this.slotTargets.find((slot) => slot.getAttribute("aria-pressed") === "true")
    const noticeAlreadyShown = this.hasTakenNoticeTarget && !this.takenNoticeTarget.hidden
    if (preselected) this.#choose(preselected, { keepNotice: noticeAlreadyShown })
  }

  select(event) { this.#choose(event.currentTarget) }

  resetDay(event) {
    this.#clear()
    if (this.includeDayValue) this.dayValue = event.currentTarget.dataset.dayLabel
    this.submitTarget.textContent = this.#emptyLabel()
    if (this.hasDayTarget) this.dayTarget.textContent = `${event.currentTarget.dataset.dayLabel}${SUMMARY_SEPARATOR}`
  }

  reconcile() {
    const chosen = this.inputTarget.value
    if (!chosen) return
    const slot = this.slotTargets.find((candidate) => candidate.dataset.startsAt === chosen)
    if (slot) return this.#choose(slot)
    this.#clear()
    if (this.hasTakenNoticeTarget) this.takenNoticeTarget.hidden = false
  }

  #clear() {
    this.slotTargets.forEach((slot) => slot.setAttribute("aria-pressed", "false"))
    this.inputTarget.value = ""
    this.submitTarget.disabled = true
    this.submitTarget.textContent = this.#emptyLabel()
    if (this.hasTimeTarget) this.timeTarget.textContent = ""
    this.#hideNotice()
    this.#hideData()
    this.#hideSummary()
  }

  #choose(slot, { keepNotice = false } = {}) {
    this.slotTargets.forEach((candidate) => candidate.setAttribute("aria-pressed", String(candidate === slot)))
    this.inputTarget.value = slot.dataset.startsAt
    this.submitTarget.disabled = false
    this.submitTarget.textContent = this.appendTimeValue
      ? `${this.#dayPrefix()} ${this.includeDayValue ? this.timePrefixValue : ""}${slot.dataset.time}`
      : this.labelValue
    if (this.hasTimeTarget) this.timeTarget.textContent = `${slot.dataset.time}${SUMMARY_SEPARATOR}`
    if (!keepNotice) this.#hideNotice()
    this.#revealData()
    this.#showSummary()
    this.#carryTimeToGoogle(slot)
    if (this.hasConfirmTarget) this.confirmTarget.textContent = `${CONFIRM_LABEL} ${slot.dataset.time}`
    if (this.hasDataTimeTarget) this.dataTimeTarget.textContent = slot.dataset.time
  }

  #hideNotice() {
    if (this.hasTakenNoticeTarget) this.takenNoticeTarget.hidden = true
  }

  #revealData() {
    if (this.hasDataStepTarget) this.dataStepTarget.hidden = false
  }

  #hideData() {
    if (this.hasDataStepTarget) this.dataStepTarget.hidden = true
  }

  #showSummary() {
    if (this.hasPromptTarget) this.promptTarget.hidden = true
    if (this.hasSummaryTarget) this.summaryTarget.hidden = false
    if (this.hasSummaryServiceTarget) this.summaryServiceTarget.hidden = true
    if (this.hasSummaryDayTarget) this.summaryDayTarget.hidden = false
    if (this.hasSummaryMetaTarget) this.summaryMetaTarget.hidden = false
  }

  #hideSummary() {
    if (this.hasPromptTarget) this.promptTarget.hidden = false
    if (this.hasSummaryTarget) this.summaryTarget.hidden = true
    if (this.hasSummaryServiceTarget) this.summaryServiceTarget.hidden = false
    if (this.hasSummaryDayTarget) this.summaryDayTarget.hidden = true
    if (this.hasSummaryMetaTarget) this.summaryMetaTarget.hidden = true
  }

  #carryTimeToGoogle(slot) {
    const googleLink = this.element.querySelector("[data-google-button]")
    if (!googleLink) return

    const url = new URL(googleLink.href)
    url.searchParams.set("starts_at", slot.dataset.startsAt)
    googleLink.href = url.toString()
  }

  #emptyLabel() { return this.emptyLabelValue || this.#dayPrefix() }

  #dayPrefix() {
    return this.includeDayValue && this.dayValue ? `${this.labelValue} ${this.dayValue}` : this.labelValue
  }
}
