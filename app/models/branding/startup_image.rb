class Branding::StartupImage
  FONT_PATH = Rails.root.join("app/assets/fonts/plus-jakarta-sans.ttf").freeze
  BOARD_WIDTH = 292.0
  LOGO_SIDE = 90
  TEXT_WIDTH = 240
  TITLE_SIZE = 17
  TITLE_GAP = 19
  SUBTITLE_SIZE = 10.5
  SUBTITLE_GAP = 17.5

  def self.logo_size(width:, ratio:) = (LOGO_SIDE * width * ratio / BOARD_WIDTH).round

  def initialize(width:, height:, ratio:, background:, ink:, muted:, logo:, title:, subtitle: nil)
    @pixel_width = width * ratio
    @pixel_height = height * ratio
    @background = background
    @ink = ink
    @muted = muted
    @logo = logo
    @title = title
    @subtitle = subtitle
  end

  def to_png
    canvas = solid(@pixel_width, @pixel_height, @background)
    stacked_rows.each do |image, top|
      canvas = canvas.composite2(image, "over", x: ((@pixel_width - image.width) / 2.0).round, y: top)
    end

    canvas = canvas.flatten(background: @background) if canvas.has_alpha?
    canvas.pngsave_buffer
  end

  private

  def stacked_rows
    rows = [
      [ @logo, 0 ],
      [ text(@title, weight: "Bold", size: TITLE_SIZE, rgb: @ink), scaled(TITLE_GAP) ],
      [ text(@subtitle, weight: "Semi-Bold", size: SUBTITLE_SIZE, rgb: @muted), scaled(SUBTITLE_GAP) ]
    ].select(&:first)
    top = (@pixel_height - rows.sum { |image, _gap| image.height } - rows.drop(1).sum(&:last)) / 2

    rows.each_with_index.map do |(image, gap), index|
      top += gap if index.positive?
      placed = [ image, top ]
      top += image.height
      placed
    end
  end

  def text(content, weight:, size:, rgb:)
    return if content.blank?

    mask = Vips::Image.text(CGI.escapeHTML(content), font: "Plus Jakarta Sans #{weight} #{scaled(size)}", fontfile: FONT_PATH.to_s,
                            dpi: 72, width: scaled(TEXT_WIDTH), wrap: :word_char, align: :centre)
    solid(mask.width, mask.height, rgb).bandjoin(mask)
  end

  def solid(width, height, rgb)
    (Vips::Image.black(width, height, bands: 3) + rgb).cast(:uchar).copy(interpretation: :srgb)
  end

  def scaled(points) = (points * @pixel_width / BOARD_WIDTH).round
end
