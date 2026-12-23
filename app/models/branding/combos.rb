class Branding::Combos
  Combo = Data.define(:background, :accent, :card)

  DESIRED_LIGHTNESSES = [ 0.12, 0.22, 0.92 ].freeze
  DESIRED_SATURATION = 0.82

  def initialize(brand:)
    @brand = brand
  end

  def to_a
    DESIRED_LIGHTNESSES.map { |lightness| build_combo(lightness) }
      .uniq { |combo| [ combo.background, combo.accent ] }
      .sort_by { |combo| Branding::ColorScale.new(combo.background).luminance }
  end

  private

  def brand = @brand_resolved ||= resolve_brand

  def resolve_brand
    return default_anchor unless @brand.is_a?(String) && @brand.match?(Branding::ColorScale::HEX)
    return default_anchor if Branding::ColorScale.new(@brand).saturation.zero?

    @brand.upcase
  end

  def default_anchor = Branding::Palette::STARTING.fetch(:brand_600)

  def build_combo(lightness)
    background = background_tones.nearest_valid(desired_background(lightness))
    accent = Branding::Tones.new(role: :brand_600, background: background).nearest_valid(brand)
    card = Branding::Theme.new(background: background, accent: nil).card

    Combo.new(background: background, accent: accent, card: card)
  end

  def desired_background(lightness) = Branding::ColorScale.from_hsl(brand_hue, DESIRED_SATURATION, lightness)

  def brand_hue = Branding::Tones.hue_of(brand)

  def background_tones = @background_tones ||= Branding::Tones.new(role: :brand_background)
end
