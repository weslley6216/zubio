module LogoFraming
  CROPPER = "dialog[data-controller='logo-crop']".freeze
  MEASURE_SCRIPT = <<~JS.freeze
    (() => {
      const canvas = document.createElement("canvas")
      canvas.width = this.naturalWidth
      canvas.height = this.naturalHeight
      const context = canvas.getContext("2d")
      context.drawImage(this, 0, 0)
      const { data } = context.getImageData(0, 0, canvas.width, canvas.height)
      const background = [ ...data.slice(0, 3) ]
      let left = canvas.width, top = canvas.height, right = 0, bottom = 0
      for (let y = 0; y < canvas.height; y++) {
        for (let x = 0; x < canvas.width; x++) {
          const index = ((y * canvas.width) + x) * 4
          const distance = [ 0, 1, 2 ].reduce((sum, channel) => sum + Math.abs(data[index + channel] - background[channel]), 0)
          if (distance <= 24) continue
          left = Math.min(left, x); right = Math.max(right, x + 1)
          top = Math.min(top, y); bottom = Math.max(bottom, y + 1)
        }
      }
      return {
        side: [ canvas.width, canvas.height ], background,
        centerX: (left + right) / 2 / canvas.width, centerY: (top + bottom) / 2 / canvas.height,
        width: (right - left) / canvas.width, height: (bottom - top) / canvas.height
      }
    })()
  JS

  def framed_logo(selector = "img[data-logo-target='preview']")
    image = find(selector) { |candidate| candidate.evaluate_script("this.complete && this.naturalWidth > 0") }
    image.evaluate_script(MEASURE_SCRIPT).symbolize_keys
  end

  def touch(type, *points)
    touch_points = points.each_with_index.map { |(x, y), id| { x: x, y: y, id: id } }
    page.driver.browser.page.command("Input.dispatchTouchEvent", type: type, touchPoints: touch_points)
  end

  def crop_window_center
    page.evaluate_script(<<~JS)
      (() => {
        const box = document.querySelector("[data-logo-crop-target='window']").getBoundingClientRect()
        return [ box.left + box.width / 2, box.top + box.height / 2 ]
      })()
    JS
  end
end

RSpec.configure do |config|
  config.include LogoFraming, type: :system
end
