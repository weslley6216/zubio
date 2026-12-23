class Branding::Combos
  Combo = Data.define(:background, :accent, :card)

  DESIRED_LIGHTNESSES = [ 0.12, 0.22, 0.92 ].freeze
  DESIRED_SATURATION = 0.82
  DEFAULT_PAIRS = [
    Branding::Palette::STARTING.values_at(:brand_background, :brand_600),
    %w[#2B1620 #F0617A],
    %w[#F4F6F8 #16324A]
  ].freeze

  def initialize(brand:)
    @brand = brand
  end

  def to_a
    return DEFAULT_PAIRS.map { |background, accent| combo(background, accent) } unless brand

    DESIRED_LIGHTNESSES.map { |lightness| build_combo(lightness) }
      .uniq { |combo| [ combo.background, combo.accent ] }
      .sort_by { |combo| Branding::ColorScale.new(combo.background).luminance }
  end

  private

  def brand
    return unless @brand.to_s.match?(Branding::ColorScale::HEX)
    return if Branding::ColorScale.new(@brand).saturation.zero?

    @brand.upcase
  end

  def build_combo(lightness)
    background = background_tones.nearest_valid(desired_background(lightness))
    combo(background, Branding::Tones.new(role: :brand_600, background: background).nearest_valid(brand))
  end

  def combo(background, accent)
    Combo.new(background: background, accent: accent, card: Branding::Theme.new(background: background, accent: nil).card.upcase)
  end

  def desired_background(lightness) = Branding::ColorScale.from_hsl(brand_hue, DESIRED_SATURATION, lightness)

  def brand_hue = Branding::Tones.hue_of(brand)

  def background_tones = @background_tones ||= Branding::Tones.new(role: :brand_background)
end
