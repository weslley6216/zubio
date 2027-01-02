import { Controller } from "@hotwired/stimulus"
import { DirectUpload } from "@rails/activestorage"

export default class extends Controller {
  static targets = [ "preview", "placeholder", "noLogo", "signedId", "state", "frame" ]
  static values = { url: String, maxBytes: Number, contentTypes: Array, blobPath: String, sourceBlobPath: String }

  generation = 0

  connect() {
    this.restoreFromDraft()
    this.element.addEventListener("logo-crop:used", (event) => this.#applyCroppedFrame(event.detail))
  }

  #applyCroppedFrame({ frame, background }) {
    this.frameTarget.value = JSON.stringify({ ...frame, bg: background })
  }

  restoreFromDraft() {
    if (this.hasSignedIdTarget && this.signedIdTarget.value && this.element.dataset.logoFilename && this.hasPreviewTarget && this.previewTarget.hidden) {
      this.#restorePreview()
    }
  }

  choose(event) {
    const [ file ] = event.target.files
    this.#handle(file)
  }

  dragover(event) {
    event.preventDefault()
  }

  drop(event) {
    event.preventDefault()
    const [ file ] = event.dataTransfer.files
    this.#handle(file)
  }

  edit() {
    const cropperElement = this.element.querySelector("[data-controller='logo-crop']")
    const cropper = this.application.getControllerForElementAndIdentifier(cropperElement, "logo-crop")
    const frame = this.frameTarget.value ? JSON.parse(this.frameTarget.value) : {}
    const currentImage = this.element.querySelector("[data-brand-logo]")
    const source = (this.hasPreviewTarget && !this.previewTarget.hidden) ? this.previewTarget.src : currentImage?.src
    cropper.open(source, frame, frame.bg || "#ffffff")
  }

  refuseOutside(event) {
    if (event.defaultPrevented || !event.dataTransfer?.types.includes("Files")) return

    event.preventDefault()
    event.dataTransfer.dropEffect = "none"
  }

  #handle(file) {
    if (!file) return

    this.generation++

    if (!this.#accepts(file)) {
      this.#reject()
      return
    }

    this.element.dataset.logoFilename = file.name
    this.#showPreview(file)
    if (this.hasUrlValue) this.#upload(file)
  }

  #accepts(file) {
    return this.contentTypesValue.includes(file.type) && file.size <= this.maxBytesValue
  }

  #reject() {
    this.element.querySelectorAll("input[type=file]").forEach((input) => { input.value = "" })
    this.#forget()
    this.#state("Essa imagem não foi aceita: use PNG, JPG ou WEBP com até " + this.#megabytes() + " MB.", true)
  }

  #forget() {
    if (this.hasSignedIdTarget) this.signedIdTarget.value = ""
    delete this.element.dataset.uploadState
    this.#releasePreview()
    this.previewTarget.hidden = true
    this.placeholderTarget.hidden = false
    if (this.hasNoLogoTarget) this.noLogoTarget.hidden = false
    this.dispatch("changed")
  }

  #releasePreview() {
    if (this.previewTarget.src.startsWith("blob:")) URL.revokeObjectURL(this.previewTarget.src)
  }

  #showPreview(file) {
    this.#releasePreview()
    this.previewTarget.src = URL.createObjectURL(file)
    this.previewTarget.hidden = false
    this.placeholderTarget.hidden = true
    if (this.hasNoLogoTarget) this.noLogoTarget.hidden = true
    this.dispatch("changed")
    this.#state("")
  }

  #upload(file) {
    const generation = this.generation
    this.signedIdTarget.value = ""
    this.element.dataset.uploadState = "uploading"
    this.#state("Enviando a sua logo…")

    new DirectUpload(file, this.urlValue).create((error, blob) => {
      if (generation !== this.generation) return

      if (error) {
        this.#forget()
        this.element.dataset.uploadState = "failed"
        this.#state("Não deu para enviar a logo. Escolha a imagem de novo.", true)
      } else {
        this.signedIdTarget.value = blob.signed_id
        this.element.dataset.uploadState = "done"
        this.#state("Logo enviada.")
      }
      this.dispatch("settled")
    })
  }

  #state(text, error = false) {
    this.stateTarget.textContent = text
    this.stateTarget.classList.toggle("text-danger", error)
  }

  #megabytes() {
    return Math.round(this.maxBytesValue / (1024 * 1024))
  }

  #restorePreview() {
    const url = this.blobPathValue
      .replace("SIGNEDID", this.signedIdTarget.value)
      .replace("FILENAME", encodeURIComponent(this.element.dataset.logoFilename))

    this.previewTarget.src = url
    this.previewTarget.hidden = false
    this.placeholderTarget.hidden = true
    if (this.hasNoLogoTarget) this.noLogoTarget.hidden = true
    this.dispatch("changed")
    this.element.dataset.uploadState = "done"
    this.#state("Logo enviada.")
    this.dispatch("restored")
  }
}
