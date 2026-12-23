import { Controller } from "@hotwired/stimulus"

const HEX = /^#[0-9a-fA-F]{6}$/
const ROLE = {
  "branding[brand_background]": "previewBg",
  "branding[brand_600]": "previewAccent",
  "branding[panel_color]": "previewPanel"
}
const PARAM = { previewBg: "bg", previewAccent: "accent", previewPanel: "panel" }
const BACKGROUND = "branding[brand_background]"
const ACCENT = "branding[brand_600]"
const BACKGROUND_CODE = "branding[brand_background_custom]"
const COMBO = "combo"
const TONES_PATH = "/owner/brand_color_tones"
const ACCENT_PATH = "/owner/brand_accent_swatches"
const COMBOS_PATH = "/owner/brand_color_combos"
const COMBOS_FRAME_ID = "color-combos"
const HUE_DELAY = 150
const SHEET_VERSION = 2
const SAMPLE_SIZE = 32

export default class extends Controller {
  static targets = ["preview"]

  connect() {
    this.element.querySelectorAll('input[type="radio"]:checked').forEach((radio) => this.#applyRadio(radio))
    this.#maybeReveal()
  }

  disconnect() {
    clearTimeout(this.hueTimer)
  }

  choose(event) {
    const radio = event.target
    if (radio.name === COMBO) { this.#applyCombo(radio); return }
    if (radio.dataset.tone) { this.#takeTone(radio); return }

    this.#applyRadio(radio)
    if (radio.name === BACKGROUND && radio.checked && radio.value !== "custom") this.#refreshAccent()
  }

  reveal() {
    this.element.querySelectorAll("[data-combos]").forEach((element) => { element.hidden = true })
    this.element.querySelector("[data-color-detail]")?.classList.remove("hidden")
  }

  extractBrand(logoPreview) {
    const src = logoPreview?.src || null
    if (src === this.lastLogoSrc) return
    this.lastLogoSrc = src

    if (!logoPreview) { this.#requestCombos(null); return }

    this.#sampleBrandColor(logoPreview).then((hex) => this.#requestCombos(hex))
  }

  dragHue(event) {
    const fieldset = event.target.closest("fieldset")
    const hue = event.target.value
    clearTimeout(this.hueTimer)
    this.hueTimer = setTimeout(() => this.#loadTones(fieldset, { hue }), HUE_DELAY)
  }

  chooseNeutral(event) {
    this.#loadTones(event.target.closest("fieldset"), { hue: "neutral" })
  }

  syncFromText(event) {
    this.#syncCustom(event)
    const code = event.target
    if (event.detail?.restored || !HEX.test(code.value)) return

    this.#loadTones(code.closest("fieldset"), { hex: code.value.toUpperCase() })
    if (code.name === BACKGROUND_CODE) this.#refreshAccent()
  }

  arrive(event) {
    const frame = event.target
    if (frame.id.startsWith("tones-")) this.#arriveTones(frame)
    else if (frame.id === COMBOS_FRAME_ID) this.#arriveCombo(frame)
    else this.#arriveAccent(frame)
  }

  #arriveCombo(frame) {
    const checked = frame.querySelector(`input[name="${COMBO}"]:checked`)
    if (checked) this.#applyCombo(checked)
  }

  #applyCombo(radio) {
    [ [ BACKGROUND, radio.dataset.background ], [ ACCENT, radio.dataset.accent ] ].forEach(([ name, hex ]) => {
      const fieldset = this.element.querySelector(`input[name="${name}"]`).closest("fieldset")
      const custom = fieldset.querySelector('input[value="custom"]')
      fieldset.querySelector("[data-code]").value = hex
      custom.checked = true
      this.#applyCustom(fieldset)
    })
    this.#refreshAccent()
  }

  #maybeReveal() {
    const customChecked = this.element.querySelector(
      `input[name="${BACKGROUND}"][value="custom"]:checked, input[name="${ACCENT}"][value="custom"]:checked`
    )
    if (customChecked) this.reveal()
  }

  #requestCombos(hex) {
    if (!hex) return

    const frame = this.element.querySelector(`turbo-frame#${COMBOS_FRAME_ID}`)
    if (frame) frame.src = `${COMBOS_PATH}?brand=${encodeURIComponent(hex)}`
  }

  #sampleBrandColor(img) {
    return new Promise((resolve) => {
      const sample = () => resolve(this.#dominantHue(img))
      if (img.complete && img.naturalWidth > 0) sample()
      else img.addEventListener("load", sample, { once: true })
    })
  }

  #dominantHue(img) {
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
    const hue = frame.querySelector("[data-tone-row]")?.dataset.toneHue
    if (hue && hue !== "neutral") frame.closest("fieldset").querySelector("input[data-hue]").value = hue

    const tone = frame.querySelector("[data-tone]:checked")
    if (tone) this.#takeTone(tone)
  }

  #arriveAccent(frame) {
    const radio = frame.querySelector('input[type="radio"]:checked')
    if (radio) this.#applyRadio(radio)
  }

  #takeTone(tone) {
    const fieldset = tone.closest("fieldset")
    const custom = fieldset.querySelector('input[value="custom"]')
    fieldset.querySelector("[data-code]").value = tone.value
    custom.checked = true
    this.#applyCustom(fieldset)
    if (custom.name === BACKGROUND) this.#refreshAccent()
  }

  #loadTones(fieldset, query) {
    const frame = fieldset.querySelector('turbo-frame[id^="tones-"]')
    const params = new URLSearchParams({ role: frame.id.replace("tones-", ""), ...query })
    const background = this.#currentBackground()
    if (background) params.set("bg", background)
    frame.src = `${TONES_PATH}?${params}`
  }

  #refreshAccent() {
    queueMicrotask(() => {
      const background = this.#currentBackground()
      if (!background) return

      const accentCustom = this.element.querySelector(`input[name="${ACCENT}"][value="custom"]`)
      if (accentCustom?.checked) {
        const code = accentCustom.closest("fieldset").querySelector("[data-code]")
        if (HEX.test(code.value)) this.#loadTones(accentCustom.closest("fieldset"), { hex: code.value.toUpperCase() })
      }

      const frame = this.element.querySelector("turbo-frame#accent-swatches")
      if (!frame) return
      const params = new URLSearchParams({ bg: background })
      const chosen = frame.querySelector('input[type="radio"]:checked')
      if (chosen) params.set("selected", chosen.dataset.accent)
      frame.src = `${ACCENT_PATH}?${params}`
    })
  }

  #currentBackground() {
    const radio = this.element.querySelector(`input[name="${BACKGROUND}"]:checked`)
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
    const reajusted = radio.dataset.accent && radio.dataset.accent.toUpperCase() !== hex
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
