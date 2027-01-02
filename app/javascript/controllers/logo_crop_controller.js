import { Controller } from "@hotwired/stimulus"
import { renderSquare } from "logo/framing"

const MIN_SCALE = 1.0
const MAX_SCALE = 8.0

export default class extends Controller {
  static targets = [ "window", "image", "range", "knob" ]

  open(source, frame, background) {
    this.background = background
    this.frame = { scale: frame.scale || 1, x: frame.x || 0, y: frame.y || 0 }
    this.previousFrame = { ...this.frame }

    if (typeof source === "string") {
      this.imageTarget.src = source
      this.bitmap = null
      this.bitmapPromise = this.#loadBitmap(source)
    } else {
      this.bitmap = source
      this.imageTarget.src = ""
    }

    this.#applyFrame()
    this.element.hidden = false
  }

  cancel() {
    this.frame = { ...this.previousFrame }
    this.element.hidden = true
    this.dispatch("cancelled")
  }

  async use() {
    if (!this.bitmap) await this.bitmapPromise
    const blob = await renderSquare(this.bitmap, this.frame, this.background)
    this.element.hidden = true
    this.dispatch("used", { detail: { blob, frame: this.frame, background: this.background } })
  }

  zoomIn() {
    this.#setScale(this.frame.scale + 0.2)
  }

  zoomOut() {
    this.#setScale(this.frame.scale - 0.2)
  }

  scrub(event) {
    const move = (moveEvent) => {
      const rect = this.rangeTarget.getBoundingClientRect()
      const ratio = Math.min(Math.max((moveEvent.clientX - rect.left) / rect.width, 0), 1)
      this.#setScale(MIN_SCALE + (ratio * (MAX_SCALE - MIN_SCALE)))
    }
    const stop = () => {
      window.removeEventListener("pointermove", move)
      window.removeEventListener("pointerup", stop)
    }
    window.addEventListener("pointermove", move)
    window.addEventListener("pointerup", stop)
    move(event)
  }

  pan(event) {
    const startX = event.clientX
    const startY = event.clientY
    const startFrame = { ...this.frame }
    const rect = this.windowTarget.getBoundingClientRect()

    const move = (moveEvent) => {
      const dx = (moveEvent.clientX - startX) / rect.width
      const dy = (moveEvent.clientY - startY) / rect.height
      this.frame.x = this.#clampAxis(startFrame.x + (dx * 2))
      this.frame.y = this.#clampAxis(startFrame.y + (dy * 2))
      this.#applyFrame()
    }
    const stop = () => {
      window.removeEventListener("pointermove", move)
      window.removeEventListener("pointerup", stop)
    }
    window.addEventListener("pointermove", move)
    window.addEventListener("pointerup", stop)
  }

  async #loadBitmap(url) {
    const response = await fetch(url)
    const blob = await response.blob()
    this.bitmap = await createImageBitmap(blob)
  }

  #setScale(scale) {
    this.frame.scale = Math.min(Math.max(scale, MIN_SCALE), MAX_SCALE)
    this.#applyFrame()
  }

  #clampAxis(value) {
    return Math.min(Math.max(value, -1), 1)
  }

  #applyFrame() {
    const percent = ((this.frame.scale - MIN_SCALE) / (MAX_SCALE - MIN_SCALE)) * 100
    this.knobTarget.style.left = `${percent}%`
    this.imageTarget.style.transform = `translate(-50%, -50%) translate(${this.frame.x * 50}%, ${this.frame.y * 50}%) scale(${this.frame.scale})`
  }
}
