import { Controller } from "@hotwired/stimulus"

const HEX = /^#[0-9a-fA-F]{6}$/
const ROLE = {
  "branding[background_hex]": "previewBg",
  "branding[accent_hex]": "previewAccent",
  "branding[panel_color]": "previewPanel"
}
const PARAM = { previewBg: "bg", previewAccent: "accent", previewPanel: "panel" }
const BACKGROUND = "branding[background_hex]"
const ACCENT = "branding[accent_hex]"
const BACKGROUND_CODE = "branding[background_hex_custom]"
const COMBO = "combo"
const TONES_PATH = "/owner/brand_color_tones"
const ACCENT_PATH = "/owner/brand_accent_swatches"
const COMBOS_PATH = "/owner/brand_color_combos"
const COMBOS_FRAME_ID = "color-combos"
const ACCENT_FRAME_ID = "accent-swatches"
const ABANDONED = "abandoned"
const SUPERSEDED = "superseded"
const SHEET_VERSION = 2
const TONES_VERSION = 3
const ACCENT_VERSION = 2
const SAMPLE_SIZE = 32

export default class extends Controller {
  static targets = ["preview"]

  suggestedPath = COMBOS_PATH

  connect() {
    this.element.querySelectorAll('input[type="radio"]:checked').forEach((radio) => this.#applyRadio(radio))
    this.element.querySelectorAll("fieldset").forEach((fieldset) => this.#restoreInUse(fieldset))
    this.dispatch("connected")
  }

  switchTab(event) {
    const attribute = event.currentTarget.dataset.colorTabButton
    this.element.querySelectorAll("[data-color-tab]").forEach((group) => { group.classList.toggle("hidden", group.dataset.colorTab !== attribute) })
    this.element.querySelectorAll("[data-color-tab-button]").forEach((button) => {
      button.setAttribute("aria-pressed", String(button.dataset.colorTabButton === attribute))
    })
  }

  openCustomizer(event) {
    const fieldset = event.currentTarget.closest("fieldset")
    const custom = this.#customRadio(fieldset)
    this.beforeCustomizing = { fieldset, background: this.#currentColor(BACKGROUND), accent: this.#currentColor(ACCENT) }
    const color = this.#currentColor(custom.name)

    custom.checked = true
    this.#showCustomizer(fieldset.closest("[data-color-tab]").dataset.colorTab)
    this.#loadTones(fieldset, color ?? fieldset.querySelector("[data-code]").value)
  }

  confirmCustomizer() {
    const { fieldset } = this.beforeCustomizing
    const color = this.#currentColor(this.#customRadio(fieldset).name)
    if (!color) { fieldset.querySelector("[data-code]").focus(); return false }

    this.#useColor(fieldset, color)
    this.#closeCustomizer()
    return true
  }

  cancelCustomizer() {
    if (!this.beforeCustomizing) return false

    const { fieldset, background, accent } = this.beforeCustomizing
    const custom = this.#customRadio(fieldset)
    custom.checked = false
    if (accent) this.#useColor(this.#fieldsetOf(ACCENT), accent)
    if (custom.name === BACKGROUND) {
      if (background) this.#useColor(fieldset, background)
      else this.#paint(ROLE[BACKGROUND], "none")
      this.#refreshAccent()
    }
    this.#closeCustomizer()
    return true
  }

  choose(event) {
    const radio = event.target
    if (radio.name === COMBO) { this.#applyCombo(radio); return }
    if (radio.dataset.tone) { this.#takeTone(radio); return }

    this.#applyRadio(radio)
    this.#openOn(radio)
    if (radio.name === BACKGROUND && radio.checked && radio.value !== "custom") this.#refreshAccent()
  }

  reveal() {
    this.element.querySelectorAll("[data-combos]").forEach((element) => { element.hidden = true })
    this.element.querySelector("[data-color-detail]")?.classList.remove("hidden")
    ;[ BACKGROUND, ACCENT ].forEach((name) => {
      const color = this.#currentColor(name)
      if (color) this.#loadTones(this.element.querySelector(`input[name="${name}"]`).closest("fieldset"), color)
    })
  }

  suggestFrom(logo) {
    const source = logo?.src ?? null
    if (source === this.logoSource) return
    this.logoSource = source

    if (!logo) { this.#suggest(null); return }

    this.#sampleBrandColor(logo).then((brand) => {
      if (source === this.logoSource) this.#suggest(brand)
    })
  }

  chooseHue(event) {
    const radio = event.target
    const frame = radio.closest("fieldset").querySelector('turbo-frame[id^="tones-"]')
    const step = frame.querySelector("[data-tone]:checked")?.dataset.step ?? frame.dataset.currentStep
    const group = frame.querySelector(`[data-tone-group="${radio.value}"]`)
    frame.querySelectorAll("[data-tone-group]").forEach((candidate) => { candidate.hidden = candidate !== group })

    const tone = this.#closestTone(group, Number(step))
    tone.checked = true
    this.#takeTone(tone)
  }

  syncFromText(event) {
    this.#syncCustom(event)
    const code = event.target
    if (event.detail?.restored) this.#restoreInUse(code.closest("fieldset"))
    if (event.detail?.restored || !HEX.test(code.value)) return

    this.#loadTones(code.closest("fieldset"), code.value.toUpperCase())
    if (code.name === BACKGROUND_CODE) this.#refreshAccent()
  }

  arrive(event) {
    const frame = event.target
    if (frame.id.startsWith("tones-")) this.#arriveTones(frame)
    else if (frame.id === COMBOS_FRAME_ID) this.#settleSuggestions()
    else this.#arriveAccent(frame)
  }

  preloadSwatches(event) {
    const { id } = event.target
    if (id === COMBOS_FRAME_ID) return

    const { render, newFrame } = event.detail
    event.detail.render = (current, next) => {
      const skipReason = this.#skipReason(current, next)
      if (id === ACCENT_FRAME_ID) this.accentSkipReason = skipReason
      if (skipReason) return

      if (id === ACCENT_FRAME_ID && this.#personalized(current.closest("fieldset"))) this.#uncheck(next)
      return render(current, next)
    }
    if (this.#skipReason(event.target, newFrame)) return

    const link = newFrame.querySelector('link[rel="stylesheet"]')
    if (!link) return

    const href = link.getAttribute("href")
    event.preventDefault()
    this.#loadStylesheet(`swatch-sheet-${id}`, href).then(() => event.detail.resume())
  }

  #suggest(brand) {
    const path = brand ? `${COMBOS_PATH}?brand=${encodeURIComponent(brand)}` : COMBOS_PATH
    this.element.querySelectorAll("[data-suggestion-source]").forEach((subtitle) => {
      subtitle.hidden = (subtitle.dataset.suggestionSource === "logo") !== !!brand
    })
    if (path === this.suggestedPath) { this.#settleSuggestions(); return }

    this.suggestedPath = path
    this.previousPairs = this.#combos().map((combo) => this.#pairOf(combo))
    this.element.querySelector(`turbo-frame#${COMBOS_FRAME_ID}`).src = path
  }

  #settleSuggestions() {
    const combos = this.#combos()
    const current = this.#currentPair()
    const chosen = combos.find((combo) => this.#pairOf(combo) === current)
    if (chosen) { chosen.checked = true; return }

    if (this.previousPairs?.includes(current)) {
      combos[0].checked = true
      this.#applyCombo(combos[0])
      return
    }

    combos.forEach((combo) => { combo.checked = false })
    this.reveal()
  }

  #combos() {
    return [ ...this.element.querySelectorAll(`input[name="${COMBO}"]`) ]
  }

  #pairOf(combo) {
    return `${combo.dataset.background}/${combo.dataset.accent}`
  }

  #currentPair() {
    return `${this.#currentColor(BACKGROUND)}/${this.#currentColor(ACCENT)}`
  }

  #applyCombo(radio) {
    [ [ BACKGROUND, radio.dataset.background ], [ ACCENT, radio.dataset.accent ] ].forEach(([ name, hex ]) => {
      const fieldset = this.#fieldsetOf(name)
      if (this.#oneAtATime(fieldset)) { this.#useColor(fieldset, hex); return }

      fieldset.querySelector("[data-code]").value = hex
      this.#customRadio(fieldset).checked = true
      this.#applyCustom(fieldset)
    })
    this.#refreshAccent()
  }

  #oneAtATime(fieldset) { return !!fieldset.querySelector("[data-customize-open]") }

  #customRadio(fieldset) { return fieldset.querySelector('input[value="custom"]') }

  #personalized(fieldset) { return this.#customRadio(fieldset).checked && this.beforeCustomizing?.fieldset !== fieldset }

  #uncheck(frame) { frame.querySelectorAll('input[type="radio"]').forEach((radio) => { radio.checked = false }) }

  #fieldsetOf(name) { return this.element.querySelector(`input[name="${name}"]`).closest("fieldset") }

  #useColor(fieldset, hex) {
    const radio = this.#bringFirst(fieldset, hex.toUpperCase())
    const code = fieldset.querySelector("[data-code]")
    radio.checked = true
    code.value = radio.value
    this.#flag(code, fieldset.querySelector("[data-color-error]"), false)
    this.#applyRadio(radio)
  }

  #bringFirst(fieldset, hex) {
    const options = [ ...fieldset.querySelectorAll("[data-swatch-row] [data-row-option]:has(input[type='radio'])") ]
    const list = options[0].parentElement
    const known = options.find((option) => option.querySelector("input").value.toUpperCase() === hex)
    const option = known ?? this.#inUseOption(options[0], hex)
    if (!known) options.find((candidate) => "inUse" in candidate.querySelector("input").dataset)?.remove()

    const first = list.querySelector("[data-row-option]")
    if (option !== first) list.insertBefore(option, first)
    return option.querySelector("input")
  }

  #inUseOption(template, hex) {
    const option = template.cloneNode(true)
    const radio = option.querySelector("input")
    radio.checked = false
    radio.value = hex
    radio.setAttribute("aria-label", hex)
    radio.dataset.inUse = ""
    delete radio.dataset.accent
    option.querySelector("[data-swatch]").dataset.swatch = hex
    this.#loadStylesheet(`swatch-sheet-in-use-${ROLE[radio.name]}`, `/swatches.css?colors=${hex.slice(1)}`)
    return option
  }

  #restoreInUse(fieldset) {
    if (!this.#oneAtATime(fieldset)) return

    const custom = this.#customRadio(fieldset)
    const code = fieldset.querySelector("[data-code]")
    const chosen = this.element.querySelector(`input[name="${custom.name}"]:checked`)
    if (chosen && chosen !== custom) return
    if (!HEX.test(code.value) || (!chosen && code.value === code.defaultValue)) return

    this.#useColor(fieldset, code.value)
    if (custom.name === BACKGROUND) this.#refreshAccent()
  }

  #showCustomizer(attribute) {
    this.element.dataset.customizing = attribute
    this.element.querySelectorAll("[data-customize-title]").forEach((title) => { title.hidden = title.dataset.customizeTitle !== attribute })
  }

  #closeCustomizer() {
    this.beforeCustomizing = null
    delete this.element.dataset.customizing
    this.element.querySelectorAll("[data-customize-title]").forEach((title) => { title.hidden = true })
  }

  #sampleBrandColor(img) {
    return new Promise((resolve) => {
      const sample = () => resolve(this.#dominantColor(img))
      if (img.complete && img.naturalWidth > 0) sample()
      else {
        img.addEventListener("load", sample, { once: true })
        img.addEventListener("error", () => resolve(null), { once: true })
      }
    })
  }

  #dominantColor(img) {
    try {
      const canvas = document.createElement("canvas")
      canvas.width = SAMPLE_SIZE
      canvas.height = SAMPLE_SIZE
      const context = canvas.getContext("2d")
      context.drawImage(img, 0, 0, SAMPLE_SIZE, SAMPLE_SIZE)
      const { data } = context.getImageData(0, 0, SAMPLE_SIZE, SAMPLE_SIZE)

      const buckets = new Map()
      for (let index = 0; index < data.length; index += 4) {
        const [ r, g, b, a ] = [ data[index], data[index + 1], data[index + 2], data[index + 3] ]
        if (a < 200) continue

        const { s, l } = this.#hsl(r, g, b)
        if (s < 0.15 || l < 0.08 || l > 0.92) continue

        const key = `${r >> 3}-${g >> 3}-${b >> 3}`
        const bucket = buckets.get(key) || { r, g, b, s, count: 0 }
        bucket.count++
        buckets.set(key, bucket)
      }

      let best = null
      let bestScore = -1
      buckets.forEach((bucket) => {
        const score = bucket.s * bucket.count
        if (score > bestScore) { bestScore = score; best = bucket }
      })

      if (!best) return null

      return `#${[ best.r, best.g, best.b ].map((channel) => Math.round(channel).toString(16).padStart(2, "0")).join("").toUpperCase()}`
    } catch (error) {
      return null
    }
  }

  #hsl(r, g, b) {
    const [ red, green, blue ] = [ r, g, b ].map((channel) => channel / 255)
    const max = Math.max(red, green, blue)
    const min = Math.min(red, green, blue)
    const l = (max + min) / 2
    const s = max === min ? 0 : (l > 0.5 ? (max - min) / (2 - max - min) : (max - min) / (max + min))
    return { s, l }
  }

  #arriveTones(frame) {
    const tone = frame.querySelector("[data-tone]:checked")
    if (!tone) return

    const fieldset = tone.closest("fieldset")
    const code = fieldset.querySelector("[data-code]")
    if (!HEX.test(code.value)) return

    const color = code.value.toUpperCase()
    if (this.#supersedingColor(frame) || this.#drawnFor(frame) !== color) { this.#loadTones(fieldset, color); return }

    const hue = tone.closest("[data-tone-group]").dataset.toneGroup
    fieldset.querySelector(`input[name^="hue-"][value="${hue}"]`).checked = true
    if (fieldset.querySelector('input[value="custom"]').checked) { this.#takeTone(tone); return }

    if (this.#oneAtATime(fieldset)) {
      if (this.#madeForAnotherBackground(frame)) return
      const inUse = this.#currentColor(this.#customRadio(fieldset).name)
      if (inUse === code.value.toUpperCase() && inUse !== tone.value) {
        this.#useColor(fieldset, tone.value)
        if (this.#customRadio(fieldset).name === BACKGROUND) this.#refreshAccent()
        return
      }
    }

    code.value = tone.value
  }

  #madeForAnotherBackground(frame) {
    const sheet = new URL(frame.querySelector('link[rel="stylesheet"]').href)
    return frame.id === "tones-accent_hex" && sheet.searchParams.get("bg") !== this.#currentBackground()
  }

  #drawnFor(frame) { return frame.querySelector("link[data-reference]")?.dataset.reference }

  #arriveAccent(frame) {
    const skipReason = this.accentSkipReason
    this.accentSkipReason = null
    if (skipReason === SUPERSEDED) this.#refreshAccent()
    if (skipReason) return

    const radio = frame.querySelector('input[type="radio"]:checked')
    if (!radio) return

    const fieldset = frame.closest("fieldset")
    if (this.beforeCustomizing?.fieldset === fieldset) {
      this.beforeCustomizing.accent = radio.value
      this.#customRadio(fieldset).checked = true
      return
    }

    if (this.#oneAtATime(fieldset)) this.#useColor(fieldset, radio.value)
    else this.#applyRadio(radio)
  }

  #closestTone(group, step) {
    const distance = (tone) => Math.abs(Number(tone.dataset.step) - step)
    return [ ...group.querySelectorAll("[data-tone]") ].reduce((closest, tone) => (distance(tone) < distance(closest) ? tone : closest))
  }

  #openOn(radio) {
    if (!ROLE[radio.name] || !HEX.test(radio.value)) return

    const fieldset = radio.closest("fieldset")
    this.#flag(fieldset.querySelector("[data-code]"), fieldset.querySelector("[data-color-error]"), false)
    this.#loadTones(fieldset, radio.value.toUpperCase())
  }

  #showChip(fieldset, hex) {
    const chip = fieldset.querySelector("[data-custom-chip]")
    if (!chip) return

    chip.dataset.swatch = hex
    chip.hidden = false
  }

  #takeTone(tone) {
    const fieldset = tone.closest("fieldset")
    const custom = fieldset.querySelector('input[value="custom"]')
    const code = fieldset.querySelector("[data-code]")
    code.value = tone.value
    custom.checked = true
    this.#flag(code, fieldset.querySelector("[data-color-error]"), false)
    this.#showChip(fieldset, tone.value)
    this.#paint(ROLE[custom.name], tone.value)
    if (custom.name === BACKGROUND) this.#refreshAccent()
  }

  #loadTones(fieldset, hex) {
    fieldset.querySelector("[data-code]").value = hex
    const frame = fieldset.querySelector('turbo-frame[id^="tones-"]')
    const params = new URLSearchParams({ v: TONES_VERSION, role: frame.id.replace("tones-", ""), hex })
    const background = this.#currentBackground()
    if (background) params.set("bg", background)
    frame.src = `${TONES_PATH}?${params}`
  }

  #supersedingColor(frame) {
    const color = frame.closest("fieldset").querySelector("[data-code]").value.toUpperCase()
    const requested = new URL(frame.src, window.location.origin).searchParams.get("hex")
    return HEX.test(color) && color !== requested ? color : null
  }

  #skipReason(frame, next) {
    if (frame.id.startsWith("tones-")) return this.#supersedingColor(frame) ? SUPERSEDED : null

    const { background, choice } = next.querySelector("link").dataset
    if (background !== this.#currentBackground()) return ABANDONED

    const [ chosen, arriving ] = [ frame, next ].map((element) => element.querySelector('input[type="radio"]:checked'))
    if (!chosen || chosen.value === arriving?.value) return null
    return (chosen.dataset.accent || chosen.value) === choice ? null : SUPERSEDED
  }

  #accentChoice(frame) {
    const chosen = frame.querySelector('input[type="radio"]:checked')
    if (!chosen) return {}

    return chosen.dataset.accent ? { selected: chosen.dataset.accent } : { in_use: chosen.value }
  }

  #refreshAccent() {
    queueMicrotask(() => {
      const background = this.#currentBackground()
      if (!background) return

      const accentField = this.element.querySelector(`input[name="${ACCENT}"]`)
      const accent = accentField && this.#currentColor(ACCENT)
      if (accent) this.#loadTones(accentField.closest("fieldset"), accent)

      const frame = this.element.querySelector(`turbo-frame#${ACCENT_FRAME_ID}`)
      if (!frame) return
      const params = new URLSearchParams({ bg: background, ...this.#accentChoice(frame), v: ACCENT_VERSION })
      frame.src = `${ACCENT_PATH}?${params}`
    })
  }

  #currentBackground() { return this.#currentColor(BACKGROUND) }

  #currentColor(name) {
    const radio = this.element.querySelector(`input[name="${name}"]:checked`)
    if (!radio) return null
    if (radio.value !== "custom") return radio.value.toUpperCase()

    const code = radio.closest("fieldset").querySelector("[data-code]").value
    return HEX.test(code) ? code.toUpperCase() : null
  }

  #syncCustom(event) {
    const fieldset = event.target.closest("fieldset")
    const custom = fieldset.querySelector('input[value="custom"]')
    if (!event.detail?.restored) custom.checked = true
    if (custom.checked) this.#applyCustom(fieldset)
  }

  #applyRadio(radio) {
    const role = ROLE[radio.name]
    if (!role || !radio.checked) return

    if (radio.dataset.hex) { this.#applyDataHex(role, radio); return }
    if (radio.value === "custom") this.#applyCustom(radio.closest("fieldset"))
    else if (HEX.test(radio.value)) this.#applyHex(role, radio.value.toUpperCase(), radio)
  }

  #applyDataHex(role, radio) {
    const hex = radio.dataset.hex.toUpperCase()
    this.#ensureSheet(role, hex).then((loaded) => {
      if (loaded && radio.checked) this.#paint(role, hex)
    })
  }

  #applyHex(role, hex, radio) {
    const reajusted = "inUse" in radio.dataset || (radio.dataset.accent && radio.dataset.accent.toUpperCase() !== hex)
    if (!reajusted) { this.#paint(role, hex); return }

    this.#ensureSheet(role, hex).then((loaded) => {
      if (loaded && radio.checked) this.#paint(role, hex)
    })
  }

  #applyCustom(fieldset) {
    const radio = fieldset.querySelector('input[value="custom"]')
    const role = ROLE[radio.name]
    const code = fieldset.querySelector("[data-code]")
    const message = fieldset.querySelector("[data-color-error]")

    if (HEX.test(code.value)) {
      this.#flag(code, message, false)
      const hex = code.value.toUpperCase()
      this.#ensureSheet(role, hex).then((loaded) => {
        if (loaded && radio.checked && code.value.toUpperCase() === hex) this.#paint(role, hex)
      })
    } else {
      this.#flag(code, message, true)
    }
  }

  #ensureSheet(role, hex) {
    const param = PARAM[role]
    const id = `preview-sheet-${param}`
    const href = `/preview.css?v=${SHEET_VERSION}&${param}=${encodeURIComponent(hex)}`
    return this.#loadStylesheet(id, href)
  }

  #loadStylesheet(id, href) {
    return new Promise((resolve) => {
      let link = document.getElementById(id)
      if (link && link.getAttribute("href") === href && link.dataset.state) { resolve(link.dataset.state === "loaded"); return }
      if (!link) {
        link = document.createElement("link")
        link.id = id
        link.rel = "stylesheet"
        document.head.appendChild(link)
      }
      link.addEventListener("load", () => { link.dataset.state = "loaded"; resolve(true) }, { once: true })
      link.addEventListener("error", () => { link.remove(); resolve(false) }, { once: true })
      if (link.getAttribute("href") !== href) {
        delete link.dataset.state
        link.setAttribute("href", href)
      }
    })
  }

  #paint(role, value) {
    if (this.hasPreviewTarget) this.previewTarget.dataset[role] = value
    const scope = this.element.closest("[data-preview-bg]")
    if (scope) scope.dataset[role] = value
  }

  #flag(code, message, invalid) {
    if (invalid) {
      code.setAttribute("aria-invalid", "true")
      code.setAttribute("aria-describedby", message.id)
    } else {
      code.removeAttribute("aria-invalid")
      code.removeAttribute("aria-describedby")
    }
    message.hidden = !invalid
  }
}
