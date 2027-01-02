import { Controller } from "@hotwired/stimulus"
import { MIN_SCALE, MAX_SCALE, WHOLE_IMAGE, placeImage } from "logo/framing"

const ZOOM_STEP = 5
const NUDGE = 0.02
const ARROWS = { ArrowLeft: [ -1, 0 ], ArrowRight: [ 1, 0 ], ArrowUp: [ 0, -1 ], ArrowDown: [ 0, 1 ] }

export default class extends Controller {
  static targets = [ "stage", "window", "image", "range" ]

  adjust(bitmap, url, frame, background) {
    this.bitmap = bitmap
    this.frame = { ...frame }
    this.minScale = Math.min(MIN_SCALE, frame.scale)
    this.pointers = new Map()
    this.chosenFrame = null
    this.imageTargets.forEach((image) => { image.src = url })
    this.windowTarget.style.backgroundColor = background
    this.#paint()
    this.element.showModal()

    return new Promise((resolve) => { this.resolve = resolve })
  }

  use() {
    this.chosenFrame = this.frame
    this.element.close()
  }

  cancel() {
    this.element.close()
  }

  closed() {
    this.resolve?.(this.chosenFrame)
  }

  slide() {
    this.#zoomTo(this.minScale * ((MAX_SCALE / this.minScale) ** (this.rangeTarget.value / 100)))
  }

  zoomIn() {
    this.#slideBy(ZOOM_STEP)
  }

  zoomOut() {
    this.#slideBy(-ZOOM_STEP)
  }

  nudge(event) {
    const direction = ARROWS[event.key]
    if (!direction) return

    event.preventDefault()
    this.frame = {
      scale: this.frame.scale,
      x: this.#follow("x", 0, direction[0] * NUDGE, 1, this.frame.scale),
      y: this.#follow("y", 0, direction[1] * NUDGE, 1, this.frame.scale)
    }
    this.#paint()
  }

  grab(event) {
    event.preventDefault()
    this.stageTarget.setPointerCapture(event.pointerId)
    this.pointers.set(event.pointerId, { x: event.clientX, y: event.clientY })
  }

  move(event) {
    if (!this.pointers.has(event.pointerId)) return

    const before = this.#grip()
    this.pointers.set(event.pointerId, { x: event.clientX, y: event.clientY })
    const after = this.#grip()
    const { left, top, width } = this.windowTarget.getBoundingClientRect()
    const scale = before.spread > 0 ? this.#clampScale(this.frame.scale * after.spread / before.spread) : this.frame.scale
    const growth = scale / this.frame.scale

    this.frame = {
      scale,
      x: this.#follow("x", (before.x - left) / width, (after.x - left) / width, growth, scale),
      y: this.#follow("y", (before.y - top) / width, (after.y - top) / width, growth, scale)
    }
    this.#paint()
  }

  release(event) {
    this.pointers.delete(event.pointerId)
  }

  #grip() {
    const points = [ ...this.pointers.values() ].slice(0, 2)
    const [ first, second = first ] = points

    return {
      x: (first.x + second.x) / 2,
      y: (first.y + second.y) / 2,
      spread: Math.hypot(first.x - second.x, first.y - second.y)
    }
  }

  #follow(axis, before, after, growth, scale) {
    const center = 0.5 + (this.frame[axis] * this.frame.scale / 2)
    const moved = after + ((center - before) * growth)
    const { width, height } = placeImage(this.bitmap, WHOLE_IMAGE)
    const limit = axis === "x" ? width : height

    return Math.min(Math.max((moved - 0.5) * 2 / scale, -limit), limit)
  }

  #slideBy(step) {
    this.rangeTarget.value = Number(this.rangeTarget.value) + step
    this.slide()
  }

  #zoomTo(scale) {
    this.frame.scale = this.#clampScale(scale)
    this.#paint()
  }

  #clampScale(scale) {
    return Math.min(Math.max(scale, this.minScale), MAX_SCALE)
  }

  #paint() {
    const { centerX, centerY, width, height } = placeImage(this.bitmap, this.frame)
    this.imageTargets.forEach((image) => {
      image.style.left = `${centerX * 100}%`
      image.style.top = `${centerY * 100}%`
      image.style.width = `${width * 100}%`
      image.style.height = `${height * 100}%`
    })

    const zoom = 100 * Math.log(this.frame.scale / this.minScale) / Math.log(MAX_SCALE / this.minScale)
    this.rangeTarget.value = zoom
    this.rangeTarget.style.setProperty("--zoom", `${zoom}%`)
  }
}
