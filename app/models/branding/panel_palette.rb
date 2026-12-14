class Branding::PanelPalette
  BISECTIONS = 40
  MAX_SATURATION = 0.18

  PRODUCT_NEUTRALS = {
    light: {
      "canvas" => "#f4f6f8", "surface" => "#ffffff", "surface-2" => "#f8fafb", "surface-3" => "#eef2f5",
      "line" => "#e4eaef", "line-strong" => "#cfd9e1", "ink" => "#0e1a24", "ink-muted" => "#68798a", "ink-subtle" => "#94a6b4"
    }.freeze,
    dark: {
      "canvas" => "#0b1117", "surface" => "#141e27", "surface-2" => "#18242e", "surface-3" => "#1f2c37",
      "line" => "#25333f", "line-strong" => "#354653", "ink" => "#eaf1f5", "ink-muted" => "#9baebc", "ink-subtle" => "#75899a"
    }.freeze
  }.freeze

  def initialize(scale)
    @scale = scale
  end

  def neutrals(theme)
    set = PRODUCT_NEUTRALS.fetch(theme)
    return set if @scale.saturation.zero?

    set.transform_values { |hex| tint(hex) }
  end

  private

  def tint(hex)
    return hex if hex == Branding::ColorScale::WHITE

    original = Branding::ColorScale.new(hex)
    saturation = [ original.saturation, MAX_SATURATION ].min
    low, high = 0.0, 1.0
    BISECTIONS.times do
      middle = (low + high) / 2
      candidate = Branding::ColorScale.from_hsl(@scale.hue, saturation, middle)
      Branding::ColorScale.luminance_of(candidate) < original.luminance ? low = middle : high = middle
    end

    Branding::ColorScale.from_hsl(@scale.hue, saturation, (low + high) / 2)
  end
end
