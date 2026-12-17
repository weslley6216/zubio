class Branding::StartupImage
  FONT_PATH = Rails.root.join("app/assets/fonts/plus-jakarta-sans.ttf").freeze
  BOARD_WIDTH = 292.0
  LOGO_SIDE = 132
  BADGE_SIDE = 56
  BADGE_OVERHANG = 8
  TEXT_WIDTH = 248
  TITLE_SIZE = 30
  OWNER_TITLE_SIZE = 38
  WRAPPED_TITLE_SIZE = 24
  LONG_TITLE_SIZE = 20
  TWO_LINES = 2.7
  BALANCED_WIDTHS = (50..100).step(5).map { |percent| TEXT_WIDTH * percent / 100.0 }.freeze
  TITLE_GAP = 38
  SUBTITLE_SIZE = 17
  SUBTITLE_GAP = 11
  LINE_TIGHTENING = 0.11
  TITLE_TRACKING = -0.02
  INITIAL_SHARE = 0.46
  GRADIENT_ANGLE = 160 * Math::PI / 180
  GRADIENT_STEPS = 1025
  PNG_COMPRESSION = 3

  def self.logo_size(width:, ratio:) = (LOGO_SIDE * width * ratio / BOARD_WIDTH).round

  def self.badge_size(width:, ratio:) = (BADGE_SIDE * width * ratio / BOARD_WIDTH).round

  def self.initial_mask(letter, side:)
    Vips::Image.text(CGI.escapeHTML(letter), font: "Plus Jakarta Sans ExtraBold #{(side * INITIAL_SHARE).round}", fontfile: FONT_PATH.to_s, dpi: 72)
  end

  def initialize(width:, height:, ratio:, gradient:, ink:, muted:, logo:, title:, subtitle: nil, badge: nil, title_size: TITLE_SIZE)
    @pixel_width = width * ratio
    @pixel_height = height * ratio
    @gradient = gradient
    @ink = ink
    @muted = muted
    @logo = logo
    @badge = badge
    @title = title
    @title_size = title_size
    @subtitle = subtitle
  end

  def to_png
    layers.reduce(background) { |canvas, (image, left, top)| place(canvas, image, left, top) }.pngsave_buffer(compression: PNG_COMPRESSION)
  end

  private

  def layers
    rows = stacked_rows.map { |image, top| [ image, ((@pixel_width - image.width) / 2.0).round, top ] }
    return rows unless @badge

    logo, left, top = rows.first
    reach = logo.width + scaled(BADGE_OVERHANG) - @badge.width
    rows + [ [ @badge, left + reach, top + reach ] ]
  end

  def place(canvas, image, left, top)
    behind = canvas.crop(left, top, image.width, image.height)
    blended = behind.composite2(image.colourspace(:srgb), "over").extract_band(0, n: 3).cast(:uchar)

    canvas.insert(blended, left, top)
  end

  def stacked_rows
    rows = [
      [ @logo, 0 ],
      [ title_image, scaled(TITLE_GAP) ],
      [ subtitle_image, scaled(SUBTITLE_GAP) ]
    ].select(&:first)
    top = (@pixel_height - rows.sum { |image, _gap| image.height } - rows.drop(1).sum(&:last)) / 2

    rows.each_with_index.map do |(image, gap), index|
      top += gap if index.positive?
      placed = [ image, top ]
      top += image.height
      placed
    end
  end

  def title_image
    fitted_text(@title, size: @title_size, wrapped_size: WRAPPED_TITLE_SIZE, long_size: LONG_TITLE_SIZE,
                        weight: "ExtraBold", color: @ink, tracking: TITLE_TRACKING)
  end

  def subtitle_image
    fitted_text(@subtitle, size: SUBTITLE_SIZE, wrapped_size: SUBTITLE_SIZE, long_size: SUBTITLE_SIZE, weight: "Semi-Bold", color: @muted)
  end

  def fitted_text(content, size:, wrapped_size:, long_size:, **style)
    return if content.blank?

    single_line = text(content, size: size, **style)
    return single_line if single_line.width <= scaled(TEXT_WIDTH)

    balanced_text(content, size: wrapped_size, **style) || text(content, size: long_size, wrap_width: TEXT_WIDTH, wrap: :word_char, **style)
  end

  def balanced_text(content, size:, **style)
    BALANCED_WIDTHS.lazy.map { |wrap_width| [ text(content, size: size, wrap_width: wrap_width, **style), wrap_width ] }
      .find { |image, wrap_width| image.width <= scaled(wrap_width) && image.height <= scaled(size * TWO_LINES) }&.first
  end

  def text(content, weight:, size:, color:, tracking: 0, wrap_width: nil, wrap: :word)
    markup = %(<span letter_spacing="#{(tracking * scaled(size) * 1024).round}">#{CGI.escapeHTML(content)}</span>)
    wrapping = wrap_width ? { width: scaled(wrap_width), wrap: wrap } : {}
    mask = Vips::Image.text(markup, font: "Plus Jakarta Sans #{weight} #{scaled(size)}", fontfile: FONT_PATH.to_s, dpi: 72,
                                    align: :centre, spacing: -scaled(size * LINE_TIGHTENING), **wrapping)
    solid(mask.width, mask.height, color).bandjoin(mask)
  end

  def background
    across, down = Math.sin(GRADIENT_ANGLE), -Math.cos(GRADIENT_ANGLE)
    step = (GRADIENT_STEPS - 1) / ((@pixel_width * across) + (@pixel_height * down))
    position = Vips::Image.xyz(@pixel_width, @pixel_height).recomb(Vips::Image.new_from_array([ [ across * step, down * step ] ]))

    position.cast(:ushort).maplut(gradient_table)
  end

  def gradient_table
    colors = Array.new(GRADIENT_STEPS) { |step| color_at(step / (GRADIENT_STEPS - 1.0)) }

    Vips::Image.new_from_memory(colors.flatten.pack("C*"), GRADIENT_STEPS, 1, 3, :uchar).copy(interpretation: :srgb)
  end

  def color_at(position)
    half = position < 0.5 ? 0 : 1
    from, to = @gradient.map { |hex| rgb(hex) }.slice(half, 2)

    from.zip(to).map { |origin, target| (origin + ((target - origin) * ((position * 2) - half))).round }
  end

  def solid(width, height, hex)
    (Vips::Image.black(width, height, bands: 3) + rgb(hex)).cast(:uchar).copy(interpretation: :srgb)
  end

  def rgb(hex) = hex.delete("#").scan(/../).map { |channel| channel.to_i(16) }

  def scaled(points) = (points * @pixel_width / BOARD_WIDTH).round
end
