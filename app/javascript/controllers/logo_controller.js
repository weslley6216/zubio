import { Controller } from "@hotwired/stimulus"
import { DirectUpload } from "@rails/activestorage"
import { WHOLE_IMAGE, autoFrame, reduceImage, renderSquare } from "logo/framing"

export default class extends Controller {
  static targets = [ "preview", "echo", "placeholder", "noLogo", "signedId", "sourceSignedId", "sourceFile", "state", "frame", "cropper", "adjust" ]
  static values = {
    url: String, maxBytes: Number, contentTypes: Array, blobPath: String,
    storedUrl: String, storedSource: Boolean, unreadable: String
  }

  selection = 0
  generation = 0

  connect() {
    this.restoreFromDraft()
    this.stored = this.hasStoredUrlValue ? this.#snapshot() : null
    this.confirmed ||= this.stored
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

  async edit() {
    const selection = ++this.selection
    let source
    try {
      source = this.source || await this.#storedSource()
    } catch {
      this.#state(this.unreadableValue, true)
      return
    }
    if (selection !== this.selection) return

    const { bg, ...frame } = JSON.parse(this.frameTarget.value || "{}")
    const background = bg || autoFrame(source.bitmap).background
    await this.#adjust(source, { ...WHOLE_IMAGE, ...frame }, background)
  }

  refuseOutside(event) {
    if (event.defaultPrevented || !event.dataTransfer?.types.includes("Files")) return

    event.preventDefault()
    event.dataTransfer.dropEffect = "none"
  }

  async #handle(file) {
    if (!file) return

    const selection = ++this.selection
    if (!this.#accepts(file)) {
      this.#reject()
      return
    }

    this.#syncFileFields()
    this.#prepare(true)
    try {
      const { bitmap, blob } = await reduceImage(file, this.maxBytesValue)
      if (selection !== this.selection) return

      const source = { bitmap, blob, filename: file.name, sent: false }
      const { frame, background, flat, crop } = autoFrame(bitmap)
      if (flat) {
        const square = await renderSquare(bitmap, frame, background, crop)
        if (selection === this.selection) this.#commit(source, square, frame, background)
      } else {
        await this.#adjust(source, WHOLE_IMAGE, background)
      }
    } catch {
      if (selection === this.selection) this.#reject()
    } finally {
      if (selection === this.selection) this.#prepare(false)
    }
  }

  async #adjust(source, frame, background) {
    const cropper = this.application.getControllerForElementAndIdentifier(this.cropperTarget, "logo-crop")
    const url = URL.createObjectURL(source.blob)
    const chosenFrame = await cropper.adjust(source.bitmap, url, frame, background)
    URL.revokeObjectURL(url)
    if (!chosenFrame) return

    this.#commit(source, await renderSquare(source.bitmap, chosenFrame, background), chosenFrame, background)
  }

  async #storedSource() {
    const sourceSignedId = this.hasSourceSignedIdTarget && this.sourceSignedIdTarget.value
    const signedId = sourceSignedId || (this.hasSignedIdTarget && this.signedIdTarget.value)
    const filename = this.element.dataset.logoFilename || "logo.png"
    const response = await fetch(signedId ? this.#blobUrl(signedId, filename) : this.storedUrlValue)
    if (!response.ok) throw new Error(`stored logo answered ${response.status}`)

    const blob = await response.blob()

    return { bitmap: await createImageBitmap(blob), blob, filename, sent: Boolean(sourceSignedId) || this.storedSourceValue }
  }

  #blobUrl(signedId, filename) {
    return this.blobPathValue.replace("SIGNEDID", signedId).replace("FILENAME", encodeURIComponent(filename))
  }

  #commit(source, square, frame, background) {
    this.source = source
    this.element.dataset.logoFilename = source.filename
    this.frameTarget.value = JSON.stringify({ ...frame, bg: background })
    this.frameTarget.disabled = false
    this.#showPreview(square)

    if (this.hasUrlValue) {
      this.#uploadPair(square, source)
    } else {
      this.committedFiles = {
        logo: this.#fileFrom(square, source.filename),
        source: source.sent ? null : this.#fileFrom(source.blob, source.filename)
      }
      this.#syncFileFields()
    }
  }

  #fileFrom(blob, filename) {
    const extension = blob.type.split("/")[1].replace("jpeg", "jpg")

    return new File([ blob ], `${filename.replace(/\.[^.]*$/, "")}.${extension}`, { type: blob.type })
  }

  #syncFileFields() {
    this.element.querySelectorAll("input[type=file]").forEach((input) => { input.value = "" })
    if (!this.committedFiles) return

    this.#place(this.committedFiles.logo, this.element.querySelector('input[name="branding[logo]"]'))
    if (this.committedFiles.source) this.#place(this.committedFiles.source, this.sourceFileTarget)
  }

  #place(file, input) {
    const transfer = new DataTransfer()
    transfer.items.add(file)
    input.files = transfer.files
  }

  #prepare(preparing) {
    this.adjustTarget.disabled = preparing
    if (this.hasUrlValue) return

    this.element.closest("form").querySelectorAll("[type=submit]").forEach((button) => { button.disabled = preparing })
  }

  #accepts(file) {
    return this.contentTypesValue.includes(file.type)
  }

  #reject() {
    this.#returnTo(this.stored)
    this.dispatch("settled")
    this.#state("Essa imagem não foi aceita: use PNG, JPG ou WEBP com até " + this.#megabytes() + " MB.", true)
  }

  #snapshot(square = null) {
    return {
      square,
      source: this.source,
      preview: this.previewTarget.src,
      signedId: this.hasSignedIdTarget ? this.signedIdTarget.value : "",
      sourceSignedId: this.hasSourceSignedIdTarget ? this.sourceSignedIdTarget.value : "",
      frame: this.frameTarget.value,
      filename: this.element.dataset.logoFilename || ""
    }
  }

  #returnTo(snapshot) {
    const { square, source, preview, signedId, sourceSignedId, frame, filename } = snapshot || {}
    this.generation++
    this.source = source
    this.confirmed = snapshot
    this.committedFiles = null
    this.#syncFileFields()
    this.#prepare(false)
    if (this.hasSignedIdTarget) this.signedIdTarget.value = signedId || ""
    if (this.hasSourceSignedIdTarget) this.sourceSignedIdTarget.value = sourceSignedId || ""
    this.frameTarget.value = frame || "{}"
    this.frameTarget.disabled = !this.hasUrlValue
    this.element.dataset.logoFilename = filename || ""
    delete this.element.dataset.uploadState
    this.#releasePreview()
    this.#paintPreview(square ? URL.createObjectURL(square) : preview || "")
  }

  #paintPreview(url) {
    this.previewTarget.src = url
    this.echoTargets.forEach((image) => { image.src = url })
    this.previewTarget.hidden = !url
    if (this.hasPlaceholderTarget) this.placeholderTarget.hidden = Boolean(url)
    if (this.hasNoLogoTarget) this.noLogoTarget.hidden = Boolean(url)
    this.dispatch("changed")
  }

  #releasePreview() {
    if (this.previewTarget.src.startsWith("blob:")) URL.revokeObjectURL(this.previewTarget.src)
  }

  #showPreview(file) {
    this.#releasePreview()
    this.#paintPreview(URL.createObjectURL(file))
    this.#state("")
  }

  async #uploadPair(square, source) {
    const generation = ++this.generation
    this.element.dataset.uploadState = "uploading"
    this.#state("Enviando a sua logo…")
    this.signedIdTarget.value = ""
    if (!source.sent) this.sourceSignedIdTarget.value = ""

    try {
      const [ signedId, sourceSignedId ] = await Promise.all([
        this.#upload(this.#fileFrom(square, source.filename)),
        source.sent ? this.sourceSignedIdTarget.value : this.#upload(this.#fileFrom(source.blob, source.filename))
      ])
      if (generation !== this.generation) return

      source.sent = true
      this.signedIdTarget.value = signedId
      this.sourceSignedIdTarget.value = sourceSignedId
      this.confirmed = this.#snapshot(square)
      this.element.dataset.uploadState = "done"
      this.#state("Logo enviada.")
    } catch {
      if (generation !== this.generation) return

      this.#returnTo(this.confirmed)
      this.element.dataset.uploadState = "failed"
      this.#state("Não deu para enviar a logo. Escolha a imagem de novo.", true)
    }
    this.dispatch("settled")
  }

  #upload(file) {
    return new Promise((resolve, reject) => {
      new DirectUpload(file, this.urlValue).create((error, blob) => error ? reject(error) : resolve(blob.signed_id))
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
    this.#paintPreview(this.#blobUrl(this.signedIdTarget.value, this.element.dataset.logoFilename))
    this.confirmed = this.#snapshot()
    this.element.dataset.uploadState = "done"
    this.#state("Logo enviada.")
    this.dispatch("restored")
  }
}
