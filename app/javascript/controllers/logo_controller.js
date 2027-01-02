import { Controller } from "@hotwired/stimulus"
import { DirectUpload } from "@rails/activestorage"
import { reduceImage, autoFrame, renderSquare } from "logo/framing"

export default class extends Controller {
  static targets = [ "preview", "placeholder", "noLogo", "signedId", "sourceSignedId", "sourceFile", "state", "frame" ]
  static values = {
    url: String, maxBytes: Number, contentTypes: Array,
    blobPath: String, sourceBlobPath: String, existingSourceUrl: String
  }

  generation = 0

  connect() {
    this.restoreFromDraft()
    this.element.addEventListener("logo-crop:used", (event) => {
      const { blob, frame, background } = event.detail
      this.#commitFrame(blob, frame, background)
    })
  }

  restoreFromDraft() {
    if (this.hasSignedIdTarget && this.signedIdTarget.value && this.element.dataset.logoFilename && this.hasPreviewTarget && this.previewTarget.hidden) {
      this.#restorePreview()
    }
  }

  choose(event) {
    const [ file ] = event.target.files
    this.activeFileInput = event.target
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
    const frame = this.frameTarget.value ? JSON.parse(this.frameTarget.value) : {}
    const background = frame.bg || this.background || "#ffffff"
    this.#openCropper(this.bitmap || this.#existingSourceUrl(), frame, background)
  }

  refuseOutside(event) {
    if (event.defaultPrevented || !event.dataTransfer?.types.includes("Files")) return

    event.preventDefault()
    event.dataTransfer.dropEffect = "none"
  }

  async #handle(file) {
    if (!file) return

    this.generation++
    const generation = this.generation

    if (!this.#accepts(file)) {
      this.#reject()
      return
    }

    this.element.dataset.logoFilename = file.name

    const { bitmap, blob: sourceBlob } = await reduceImage(file)
    if (generation !== this.generation) return

    this.bitmap = bitmap
    this.pendingSourceBlob = sourceBlob

    const { frame, background, flat } = autoFrame(bitmap)
    this.background = background

    if (flat) {
      const squareBlob = await renderSquare(bitmap, frame, background)
      if (generation !== this.generation) return
      this.#commitFrame(squareBlob, frame, background)
    } else {
      this.#openCropper(bitmap, { scale: 1, x: 0, y: 0 }, background)
    }
  }

  #openCropper(source, frame, background) {
    const cropperElement = this.element.querySelector("[data-controller='logo-crop']")
    const cropper = this.application.getControllerForElementAndIdentifier(cropperElement, "logo-crop")
    cropper.open(source, frame, background)
  }

  #existingSourceUrl() {
    if (this.hasSourceBlobPathValue && this.hasSourceSignedIdTarget && this.sourceSignedIdTarget.value) {
      return this.sourceBlobPathValue
        .replace("SIGNEDID", this.sourceSignedIdTarget.value)
        .replace("FILENAME", encodeURIComponent(this.element.dataset.logoFilename || ""))
    }
    if (this.hasExistingSourceUrlValue) return this.existingSourceUrlValue

    return this.element.querySelector("[data-brand-logo]")?.src
  }

  #commitFrame(squareBlob, frame, background) {
    const generation = this.generation

    this.frameTarget.value = JSON.stringify({ ...frame, bg: background })
    this.#showPreview(squareBlob)

    const sourceBlob = this.pendingSourceBlob
    this.pendingSourceBlob = null

    if (this.hasUrlValue) {
      this.#uploadPair(squareBlob, sourceBlob, generation)
    } else {
      this.#injectPair(squareBlob, sourceBlob)
    }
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
    if (this.hasSourceSignedIdTarget) this.sourceSignedIdTarget.value = ""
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

  async #uploadPair(squareBlob, sourceBlob, generation) {
    this.element.dataset.uploadState = "uploading"
    this.#state("Enviando a sua logo…")
    this.signedIdTarget.value = ""

    const uploads = [ this.#uploadBlob(squareBlob, "logo", generation) ]
    if (sourceBlob) {
      this.sourceSignedIdTarget.value = ""
      uploads.push(this.#uploadBlob(sourceBlob, "logo_source", generation))
    }

    const results = await Promise.all(uploads)
    if (generation !== this.generation) return

    if (results.some((result) => result.error)) {
      this.#forget()
      this.element.dataset.uploadState = "failed"
      this.#state("Não deu para enviar a logo. Escolha a imagem de novo.", true)
    } else {
      this.element.dataset.uploadState = "done"
      this.#state("Logo enviada.")
    }
    this.dispatch("settled")
  }

  #uploadBlob(blob, kind, generation) {
    const filename = this.element.dataset.logoFilename || "logo.png"
    const file = new File([ blob ], filename, { type: blob.type })

    return new Promise((resolve) => {
      new DirectUpload(file, this.urlValue).create((error, uploadedBlob) => {
        if (generation === this.generation && !error) {
          if (kind === "logo") this.signedIdTarget.value = uploadedBlob.signed_id
          else this.sourceSignedIdTarget.value = uploadedBlob.signed_id
        }
        resolve({ error })
      })
    })
  }

  #injectPair(squareBlob, sourceBlob) {
    const filename = this.element.dataset.logoFilename || "logo.png"
    this.#injectFile(this.#logoFileInput(), squareBlob, filename)
    if (sourceBlob && this.hasSourceFileTarget) this.#injectFile(this.sourceFileTarget, sourceBlob, filename)
  }

  #logoFileInput() {
    return this.activeFileInput || this.element.querySelector('input[type=file][name="branding[logo]"]')
  }

  #injectFile(input, blob, filename) {
    const transfer = new DataTransfer()
    transfer.items.add(new File([ blob ], filename, { type: blob.type }))
    input.files = transfer.files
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
