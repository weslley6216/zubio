class Branding::StartupPalette
  LIGHT_FROM = 0.6
  LIGHT_SHIFTS = [ [ 0, 1 ], [ 0.03, 1 ], [ -0.07, 1.1 ] ].freeze
  DARK_SHIFTS = [ [ -0.05, 1.1 ], [ 0, 1 ], [ 0.12, 1.05 ] ].freeze
  SOFTENING = [ 1, 0.8, 0.6, 0.4, 0.2 ].freeze
  MUTED_SHARES = [ 78, 83, 88, 93, 98 ].freeze

  def initialize(background)
    @background = background
  end

  def gradient
    @gradient ||= (@background.lightness > LIGHT_FROM ? LIGHT_SHIFTS : DARK_SHIFTS).map { |lightness, saturation| stop(lightness, saturation) }
  end

  def ink = @background.foreground

  def muted
    @muted ||= MUTED_SHARES.map { |share| Branding::ColorScale.new(ink).mix(@background.hex, share) }
      .find { |candidate| gradient.all? { |color| legible?(candidate, color) } } || ink
  end

  def colors = { gradient: gradient, ink: ink, muted: muted }

  private

  def stop(lightness, saturation)
    return @background.hex if lightness.zero?

    SOFTENING.map { |share| @background.shift(lightness: lightness * share, saturation: saturation) }
      .find { |candidate| legible?(ink, candidate) } || @background.hex
  end

  def legible?(text, color)
    Branding::ColorScale.new(text).contrast_against(Branding::ColorScale.new(color)) >= Branding::ColorScale::MIN_CONTRAST
  end
end
