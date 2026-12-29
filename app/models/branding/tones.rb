class Branding::Tones
  LIGHTNESSES = [ 0.12, 0.22, 0.32, 0.42, 0.52, 0.62, 0.72, 0.82, 0.92 ].freeze
  SATURATIONS = [ 0.82, 0.42 ].freeze
  HUES = [ 0, 25, 45, 90, 145, 175, 200, 220, 260, 290, 325 ].freeze
  NEUTRAL = :neutral
  MIN_CARD_SEPARATION = 1.08

  Board = Struct.new(:sets, :active_hue, :selected, :advise, :current_step) do
    def advise? = advise
  end

  def self.hue_of(hex)
    scale = Branding::ColorScale.new(hex)
    scale.saturation.zero? ? NEUTRAL : scale.hue.round
  end

  def initialize(role:, background: nil)
    @role = role
    @background = background
  end

  def options(hue)
    candidates(hue).uniq.select { |hex| valid?(hex) }
  end

  def options_by_hue
    (HUES + [ NEUTRAL ]).index_with { |hue| options(hue) }
  end

  def step_of(hex)
    lightness = Branding::ColorScale.new(hex).lightness
    LIGHTNESSES.each_index.min_by { |step| (LIGHTNESSES[step] - lightness).abs }
  end

  def board(reference = nil)
    sets = options_by_hue.transform_values { |hexes| hexes.map { |hex| [ hex, step_of(hex) ] } }
    return Board.new(sets, nil, nil, false, nil) unless reference.present? && reference.match?(Branding::ColorScale::HEX)

    active_hue = self.class.hue_of(reference)
    selected = nearest_valid(reference)
    advise = selected != reference.upcase
    sets[active_hue] ||= options(active_hue).map { |hex| [ hex, step_of(hex) ] }
    sets[active_hue] = [ [ selected, step_of(selected) ] ] + sets[active_hue] if !advise && sets[active_hue].none? { |hex, _| hex == selected }

    Board.new(sets, active_hue, selected, advise, step_of(reference))
  end

  def nearest_valid(hex)
    return hex.upcase if valid?(hex)

    target = Branding::ColorScale.new(hex)

    options(self.class.hue_of(hex)).min_by { |candidate| gap(target, Branding::ColorScale.new(candidate)) }
  end

  def valid?(hex)
    text_legible?(hex) &&
      (role != :accent_hex || stands_out?(hex)) &&
      (role != :background_hex || separates_card?(hex))
  end

  def text_legible?(hex)
    Branding::ColorScale.new(hex).contrast_against_foreground >= Branding::ColorScale::MIN_CONTRAST
  end

  def stands_out?(hex)
    Branding::Theme.new(background: background.presence, accent: hex).accent_stands_out?
  end

  def separates_card?(hex)
    theme = Branding::Theme.new(background: hex, accent: nil)
    Branding::ColorScale.new(hex).contrast_against(Branding::ColorScale.new(theme.card)) >= MIN_CARD_SEPARATION
  end

  private

  attr_reader :role, :background

  def gap(target, candidate)
    return target.distance_to(candidate) if role == :background_hex

    (candidate.luminance - target.luminance).abs
  end

  def candidates(hue)
    if hue == NEUTRAL
      LIGHTNESSES.map { |lightness| Branding::ColorScale.from_hsl(0, 0.0, lightness).upcase }
    else
      SATURATIONS.product(LIGHTNESSES).map { |saturation, lightness| Branding::ColorScale.from_hsl(hue, saturation, lightness).upcase }
    end
  end
end
