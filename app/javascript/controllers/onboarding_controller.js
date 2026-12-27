import { Controller } from "@hotwired/stimulus"

const COLOR_HELPERS = /^(combo|tone-.*)$/

export default class extends Controller {
  static targets = [
    "section", "back", "servicesList", "serviceRowTemplate", "count",
    "dayCount", "breakToggle", "break", "shortcut",
    "serviceName", "serviceDuration", "servicePrice",
    "cardLabel", "commitLabel", "serviceNameError",
    "serviceDurationError", "serviceDurationBox", "brandNameError",
    "weekdaysError", "rangeError", "breakInvertedError", "breakBoundsError"
  ]
  static values = {
    tenant: String, open: String,
    newServiceLabel: String, editingLabel: String,
    addServiceLabel: String, saveServiceLabel: String,
    durationMin: Number, durationMax: Number, durationStep: Number,
    durationMessage: String, brandNameMessage: String
  }

  connect() {
    this.editingRow = null
    this.serviceDurationErrorTarget.textContent = this.durationMessageValue
    this.brandNameErrorTarget.textContent = this.brandNameMessageValue
    this.draft = this.#readDraft()
    this.#restoreLogo()
    if (!this.#servicesPrefilled()) this.#restoreServices()
    this.#restoreFields()
    this.#syncBreak()
    this.paintIdentity()
    this.syncLogo()
    this.index = this.#initialIndex()
    this.#render()
    this.updateDayCount()
    this.#updateServiceCount()
  }

  next() {
    const section = this.#currentSectionName()
    if (section === "services" && !this.#commitServiceDraft()) return
    if (section === "name" && !this.#brandNameValid()) return

    this.#go(this.index + 1)
  }

  back() { this.#go(this.index - 1) }

  applyShortcut(event) {
    const weekdays = event.currentTarget.dataset.weekdays.split(",")
    this.element.querySelectorAll('input[name="working_hours[weekdays][]"]').forEach((checkbox) => {
      checkbox.checked = weekdays.includes(checkbox.value)
    })
    this.updateDayCount()
    this.#save()
  }

  updateDayCount() {
    const count = this.#checkedWeekdays().length
    this.dayCountTarget.textContent = count === 0 ? "Nenhum dia marcado" : `${count} ${count === 1 ? "dia marcado" : "dias marcados"}`
    if (count > 0) this.weekdaysErrorTarget.hidden = true
    this.#syncShortcuts()
  }

  toggleBreak() {
    if (this.breakToggleTarget.checked) {
      this.breakTarget.hidden = false
      this.#fillBreakDefaults()
    } else {
      this.breakTarget.hidden = true
      this.#breakFields().forEach((field) => { field.value = "" })
      this.hideBreakErrors()
    }
    this.#save()
  }

  hideBreakErrors() {
    this.breakInvertedErrorTarget.hidden = true
    this.breakBoundsErrorTarget.hidden = true
    this.#acceptFields(this.#breakFields())
  }

  hideRangeError() {
    this.rangeErrorTarget.hidden = true
    this.#acceptFields(this.#rangeFields())
  }

  paintIdentity() {
    const name = this.element.querySelector("#tenant_name").value.trim()
    this.element.querySelectorAll("[data-brand-name]").forEach((label) => { label.textContent = name })
    this.element.querySelectorAll("[data-brand-initial]").forEach((emblem) => { emblem.textContent = name.charAt(0).toUpperCase() })
  }

  syncLogo() {
    const logo = this.element.querySelector('[data-logo-target="preview"]')
    const signedId = this.element.querySelector('[data-logo-target="signedId"]')?.value
    if (logo.hidden && signedId) return

    const source = logo.hidden ? null : logo
    this.#paintPreviewLogo(source)
    if (source) this.element.querySelector("[data-logo-card] img").src = source.src

    const colors = this.element.querySelector('[data-controller~="color-swatch"]')
    this.application.getControllerForElementAndIdentifier(colors, "color-swatch")?.suggestFrom(source)
  }

  addService() {
    if (!this.#validateDraft()) return

    this.#commitRow()
  }

  editService(event) {
    const row = event.target.closest("[data-service-row]")
    this.#enterEdit(row)

    this.serviceNameTarget.value = this.#rowField(row, "name")
    this.serviceDurationTarget.value = this.#rowField(row, "duration_minutes")
    this.servicePriceTarget.value = this.#rowField(row, "price")
    this.serviceNameTarget.focus()
    this.#updateServiceCount()
  }

  removeService(event) {
    const row = event.target.closest("[data-service-row]")
    if (row === this.editingRow) this.#exitEdit()
    row.remove()
    this.#save()
  }

  save() { this.#save() }

  submit(event) {
    if (this.index !== this.sectionTargets.length - 1) {
      event.preventDefault()
      return
    }

    this.#clearAnticipated()

    if (this.#checkedWeekdays().length === 0) {
      this.weekdaysErrorTarget.hidden = false
      event.preventDefault()
      this.element.querySelector('input[name="working_hours[weekdays][]"]').focus()
      return
    }

    const violation = this.#breakViolation()
    if (violation) {
      this.#refuseFields(this.#breakFields(), violation === "inverted" ? this.breakInvertedErrorTarget : this.breakBoundsErrorTarget)
      event.preventDefault()
      return
    }

    if (this.#logoUploading()) {
      event.preventDefault()
      const form = event.target
      if (event.submitter) {
        event.submitter.disabled = true
        event.submitter.textContent = "Enviando a sua logo…"
      }
      this.element.addEventListener("logo:settled", () => form.requestSubmit(), { once: true })
      return
    }

    this.clear()
  }

  #logoUploading() {
    return !!this.element.querySelector("[data-upload-state='uploading']")
  }

  clear() {
    try { localStorage.removeItem(this.#key()) } catch (error) {}
  }

  #go(target) {
    const clamped = Math.max(0, Math.min(target, this.sectionTargets.length - 1))
    const paint = () => { this.#exitEdit(); this.index = clamped; this.#render(); this.#save() }
    if (document.startViewTransition) document.startViewTransition(paint)
    else paint()
  }

  #render() {
    this.sectionTargets.forEach((section, position) => { section.hidden = position !== this.index })
    this.backTargets.forEach((button) => { button.hidden = this.index === 0 })
  }

  #initialIndex() {
    if (this.openValue && this.openValue !== "welcome") return this.#indexOf(this.openValue)
    if (this.draft && this.draft.section) return this.#indexOf(this.draft.section)
    return 0
  }

  #indexOf(name) {
    return Math.max(0, this.sectionTargets.findIndex((section) => section.dataset.onboardingSection === name))
  }

  #key() {
    return `zubio:onboarding:${this.tenantValue}`
  }

  #readDraft() {
    try {
      const raw = localStorage.getItem(this.#key())
      return raw ? JSON.parse(raw) : null
    } catch (error) {
      return null
    }
  }

  #servicesPrefilled() {
    return "onboardingServicesPrefilled" in this.servicesListTarget.dataset
  }

  #save() {
    try {
      localStorage.setItem(this.#key(), JSON.stringify({
        section: this.#currentSectionName(),
        fields: this.#serializeFields(),
        services: this.#serializeServices(),
        logo: this.#serializeLogo()
      }))
    } catch (error) {}

    this.syncLogo()
    this.#updateServiceCount()
  }

  #paintPreviewLogo(source) {
    const preview = this.element.querySelector('[data-color-swatch-target="preview"]')
    const image = preview.querySelector("[data-brand-logo]") || preview.querySelector("[data-brand-logo-slot]")
    const initial = preview.querySelector("[data-brand-initial]")

    if (source && image.src !== source.src) image.src = source.src
    image.hidden = !source
    if (initial) initial.hidden = !!source
  }

  #serializeLogo() {
    const logoEl = this.element.querySelector('[data-controller~="logo"]')
    const signedId = logoEl?.querySelector('[data-logo-target="signedId"]')?.value
    if (!signedId) return null

    return { signedId, filename: logoEl.dataset.logoFilename ?? "" }
  }

  #restoreLogo() {
    if (!this.draft?.logo?.signedId) return

    const logoEl = this.element.querySelector('[data-controller~="logo"]')
    if (!logoEl) return

    const signedIdField = logoEl.querySelector('[data-logo-target="signedId"]')
    if (signedIdField) signedIdField.value = this.draft.logo.signedId
    logoEl.dataset.logoFilename = this.draft.logo.filename ?? ""

    this.application.getControllerForElementAndIdentifier(logoEl, "logo")?.restoreFromDraft()
  }

  #currentSectionName() {
    return this.sectionTargets[this.index]?.dataset.onboardingSection
  }

  #breakFields() {
    return [ ...this.breakTarget.querySelectorAll("input") ]
  }

  #rangeFields() {
    return [ ...this.element.querySelectorAll("#working_hours_opens_at, #working_hours_closes_at") ]
  }

  #refuseFields(fields, error) {
    error.hidden = false
    fields.forEach((field) => {
      field.setAttribute("aria-invalid", "true")
      field.setAttribute("aria-describedby", error.id)
    })
    fields[0].focus()
  }

  #acceptFields(fields) {
    fields.forEach((field) => {
      field.removeAttribute("aria-invalid")
      field.removeAttribute("aria-describedby")
    })
  }

  #syncBreak() {
    const filled = this.#breakFields().some((field) => field.value)
    this.breakToggleTarget.checked = filled
    this.breakTarget.hidden = !filled
  }

  #fillBreakDefaults() {
    const [ starts, ends ] = this.#breakFields()
    if (!starts.value) starts.value = "12:00"
    if (!ends.value) ends.value = "13:00"
  }

  #checkedWeekdays() {
    return [ ...this.element.querySelectorAll('input[name="working_hours[weekdays][]"]:checked') ].map((checkbox) => checkbox.value)
  }

  #syncShortcuts() {
    const checked = new Set(this.#checkedWeekdays())
    this.shortcutTargets.forEach((button) => {
      const days = button.dataset.weekdays.split(",")
      const matches = days.length === checked.size && days.every((day) => checked.has(day))
      button.classList.toggle("border-ink", matches)
      button.classList.toggle("border-line-strong", !matches)
    })
  }

  #clearAnticipated() {
    this.weekdaysErrorTarget.hidden = true
    this.hideBreakErrors()
  }

  #breakViolation() {
    if (this.breakTarget.hidden) return null

    const [ starts, ends ] = this.#breakFields().map((field) => field.value)
    if (!starts || !ends) return null
    if (ends <= starts) return "inverted"

    const opens = this.element.querySelector("#working_hours_opens_at").value
    const closes = this.element.querySelector("#working_hours_closes_at").value
    if (this.#rangeWellFormed(opens, closes) && (starts < opens || ends > closes)) return "bounds"

    return null
  }

  #rangeWellFormed(opens, closes) {
    return !!opens && !!closes && opens < closes
  }

  #serializeFields() {
    const fields = {}
    this.element.querySelectorAll("input[name], textarea[name]").forEach((field) => {
      if (field.type === "file" || field.type === "hidden" || field.name.startsWith("services[]")) return

      if (field.type === "checkbox" && field.name.endsWith("[]")) {
        if (field.checked) fields[field.name] = [ ...(fields[field.name] || []), field.value ]
      } else if (field.type === "radio") {
        if (field.checked) fields[field.name] = field.value
      } else if (field.type !== "checkbox") {
        fields[field.name] = field.value
      }
    })
    return fields
  }

  #serializeServices() {
    return [ ...this.servicesListTarget.querySelectorAll("[data-service-row]") ].map((row) => ({
      name: this.#rowField(row, "name"),
      duration_minutes: this.#rowField(row, "duration_minutes"),
      price: this.#rowField(row, "price")
    }))
  }

  #restoreFields() {
    if (!this.draft) return

    Object.entries(this.draft.fields || {}).forEach(([ name, value ]) => this.#restoreField(name, value))
  }

  #restoreField(name, value) {
    if (COLOR_HELPERS.test(name)) return

    this.element.querySelectorAll(`[name="${CSS.escape(name)}"]`).forEach((field) => {
      if (field.type === "checkbox") {
        field.checked = [].concat(value).includes(field.value)
      } else if (field.type === "radio") {
        field.checked = field.value === value
      } else {
        field.value = value
      }
      field.dispatchEvent(new CustomEvent("input", { bubbles: true, detail: { restored: true } }))
      field.dispatchEvent(new Event("change", { bubbles: true }))
    })
  }

  #restoreServices() {
    const services = this.draft?.services || []
    if (services.length === 0) return

    this.servicesListTarget.innerHTML = ""
    services.forEach((service) => {
      const fragment = this.serviceRowTemplateTarget.content.cloneNode(true)
      this.#fillRow(fragment.querySelector("[data-service-row]"), service)
      this.servicesListTarget.appendChild(fragment)
    })
  }

  #fillRow(row, service) {
    row.querySelector("[data-service-name]").textContent = service.name
    row.querySelector("[data-service-meta]").textContent = this.#metaLabel(service)
    row.querySelector("[data-service-errors]").replaceChildren()
    this.#setRowField(row, "name", service.name)
    this.#setRowField(row, "duration_minutes", service.duration_minutes)
    this.#setRowField(row, "price", service.price)
  }

  #metaLabel(service) {
    const duration = this.#durationLabel(service.duration_minutes)
    if (!duration) return ""

    return `${duration} · ${this.#priceLabel(service.price)}`
  }

  #durationLabel(minutes) {
    const value = parseInt(minutes, 10)
    if (!value) return ""

    const hours = Math.floor(value / 60)
    const rest = value % 60
    return [ hours > 0 ? `${hours} h` : null, rest > 0 ? `${rest} min` : null ].filter(Boolean).join(" ")
  }

  #priceLabel(price) {
    const cents = this.#priceCents(price)
    if (cents === null) return "Sob consulta"

    const reais = Math.floor(cents / 100)
    const fraction = String(cents % 100).padStart(2, "0")
    const grouped = String(reais).replace(/\B(?=(\d{3})+(?!\d))/g, ".")
    return `R$ ${grouped},${fraction}`
  }

  #priceCents(price) {
    const amount = String(price ?? "").replace(/^\s+|\s+$/g, "").replace(/^R\$\s*/, "")
    if (amount === "") return null

    const brazilian = /^(\d{1,3}(?:\.\d{3})+|\d+)(?:,(\d{1,2}))?$/
    const dotDecimal = /^(\d+)\.(\d{1,2})$/
    const match = amount.match(brazilian) || amount.match(dotDecimal)
    if (!match) return null

    const reais = match[1].replaceAll(".", "")
    const fraction = (match[2] || "").padEnd(2, "0")
    return parseInt(reais, 10) * 100 + parseInt(fraction, 10)
  }

  #rowField(row, attribute) {
    return row.querySelector(`[data-service-field="${attribute}"]`).value
  }

  #setRowField(row, attribute, value) {
    row.querySelector(`[data-service-field="${attribute}"]`).value = value ?? ""
  }

  #clearDraft() {
    this.serviceNameTarget.value = ""
    this.serviceDurationTarget.value = ""
    this.servicePriceTarget.value = ""
  }

  #draftEmpty() {
    return !this.serviceNameTarget.value.trim() && !this.serviceDurationTarget.value.trim() && !this.servicePriceTarget.value.trim()
  }

  #validateDraft() {
    const name = this.serviceNameTarget.value.trim()
    if (!name) { this.#showNameError(); return false }
    this.#clearNameError()

    if (!this.#validDuration(this.serviceDurationTarget.value)) { this.#showDurationError(); return false }
    this.#clearDurationError()

    return true
  }

  #validDuration(raw) {
    const value = Number(raw)
    if (!Number.isInteger(value)) return false
    if (value < this.durationMinValue || value > this.durationMaxValue) return false

    return value % this.durationStepValue === 0
  }

  #commitServiceDraft() {
    if (!this.editingRow && this.#draftEmpty()) return true
    if (!this.#validateDraft()) return false

    this.#commitRow()
    return true
  }

  #commitRow() {
    const service = {
      name: this.serviceNameTarget.value.trim(), duration_minutes: this.serviceDurationTarget.value, price: this.servicePriceTarget.value
    }

    if (this.editingRow) {
      this.#fillRow(this.editingRow, service)
      this.#exitEdit()
    } else {
      const fragment = this.serviceRowTemplateTarget.content.cloneNode(true)
      this.#fillRow(fragment.querySelector("[data-service-row]"), service)
      this.servicesListTarget.appendChild(fragment)
      this.#clearDraft()
    }

    this.#save()
  }

  #brandNameValid() {
    const field = this.element.querySelector("#tenant_name")
    if (field.value.trim()) {
      field.removeAttribute("aria-invalid")
      field.removeAttribute("aria-describedby")
      this.brandNameErrorTarget.hidden = true
      return true
    }

    field.setAttribute("aria-invalid", "true")
    field.setAttribute("aria-describedby", this.brandNameErrorTarget.id)
    this.brandNameErrorTarget.hidden = false
    field.focus()
    return false
  }

  #enterEdit(row) {
    this.#exitEdit()
    this.editingRow = row
    row.dataset.editing = "true"
    row.classList.remove("border-line")
    row.classList.add("border-(--theme-accent)", "border-2")
    this.cardLabelTarget.textContent = this.editingLabelValue
    this.commitLabelTarget.textContent = this.saveServiceLabelValue
  }

  #exitEdit() {
    this.#clearNameError()
    this.#clearDurationError()
    if (!this.editingRow) return
    delete this.editingRow.dataset.editing
    this.editingRow.classList.remove("border-(--theme-accent)", "border-2")
    this.editingRow.classList.add("border-line")
    this.editingRow = null
    this.cardLabelTarget.textContent = this.newServiceLabelValue
    this.commitLabelTarget.textContent = this.addServiceLabelValue
    this.#clearDraft()
  }

  #showNameError() {
    this.serviceNameTarget.setAttribute("aria-invalid", "true")
    this.serviceNameTarget.setAttribute("aria-describedby", this.serviceNameErrorTarget.id)
    this.serviceNameErrorTarget.hidden = false
    this.serviceNameTarget.focus()
  }

  #clearNameError() {
    this.serviceNameTarget.removeAttribute("aria-invalid")
    this.serviceNameTarget.removeAttribute("aria-describedby")
    this.serviceNameErrorTarget.hidden = true
  }

  #showDurationError() {
    this.serviceDurationTarget.setAttribute("aria-invalid", "true")
    this.serviceDurationTarget.setAttribute("aria-describedby", this.serviceDurationErrorTarget.id)
    this.serviceDurationErrorTarget.hidden = false
    this.serviceDurationBoxTarget.classList.remove("border-line-strong")
    this.serviceDurationBoxTarget.classList.add("border-danger", "border-2")
    this.serviceDurationTarget.focus()
  }

  #clearDurationError() {
    this.serviceDurationTarget.removeAttribute("aria-invalid")
    this.serviceDurationTarget.removeAttribute("aria-describedby")
    this.serviceDurationErrorTarget.hidden = true
    this.serviceDurationBoxTarget.classList.remove("border-danger", "border-2")
    this.serviceDurationBoxTarget.classList.add("border-line-strong")
  }

  #updateServiceCount() {
    if (!this.hasCountTarget) return

    const count = this.servicesListTarget.querySelectorAll("[data-service-row]").length + (this.#draftReady() ? 1 : 0)
    this.countTarget.textContent = count === 0 ? "Continuar" : `Continuar com ${count} ${count === 1 ? "serviço" : "serviços"}`
  }

  #draftReady() {
    return !this.editingRow && !!this.serviceNameTarget.value.trim() && this.#validDuration(this.serviceDurationTarget.value)
  }
}
