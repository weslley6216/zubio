module DragAndDrop
  DROP_SCRIPT = <<~JS.freeze
    (function (selector, base64, filename, mimeType) {
      const binary = atob(base64)
      const bytes = new Uint8Array(binary.length)
      for (let index = 0; index < binary.length; index++) bytes[index] = binary.charCodeAt(index)
      const file = new File([ bytes ], filename, { type: mimeType })
      const dataTransfer = new DataTransfer()
      dataTransfer.items.add(file)
      const element = document.querySelector(selector)
      element.dispatchEvent(new DragEvent("drop", { bubbles: true, cancelable: true, dataTransfer }))
    })(arguments[0], arguments[1], arguments[2], arguments[3])
  JS

  def drop_file(selector, path, content_type:)
    base64 = Base64.strict_encode64(File.binread(path))
    page.execute_script(DROP_SCRIPT, selector, base64, File.basename(path), content_type)
  end
end

RSpec.configure do |config|
  config.include DragAndDrop, type: :system
end
