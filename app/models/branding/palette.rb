class Branding::Palette
  extend StylesheetProducer

  BACKGROUNDS = %w[#16324A #1F4D3A #14181F #F6EEF2 #F4F6F8].freeze
  ACCENTS = %w[#F0617A #F2B33D #4FB3A9 #5B9BFF #FFFFFF].freeze
  PANEL = %w[#1D4ED8 #0F766E #6D28D9 #334155 #F9C5D9].freeze

  SUGGESTIONS = { background_hex: BACKGROUNDS, accent_hex: ACCENTS, panel_color: PANEL }.freeze
  STARTING = { background_hex: "#16324A", accent_hex: "#F0617A" }.freeze

  COR_SATURATION = 0.75
  COR_LIGHTNESS = 0.55
  NEUTRAL_SWATCH = "NEUTRAL".freeze
  NEUTRAL_GRADIENT = "linear-gradient(135deg,#FFFFFF,#999999 55%,#222222)".freeze

  def self.swatches
    @swatches ||= (BACKGROUNDS + ACCENTS).uniq.freeze
  end

  def self.extras(_attribute) = []

  def self.accent_suggestions(background:)
    tones = Branding::Tones.new(role: :accent_hex, background: background)
    ACCENTS.map { |hex| tones.nearest_valid(hex) }
  end

  def self.cor_hues
    Branding::Tones::HUES.map { |hue| Branding::ColorScale.from_hsl(hue, COR_SATURATION, COR_LIGHTNESS) }
  end

  def self.stylesheet
    @stylesheet ||= (swatches + PANEL).uniq.map { |hex| %([data-swatch="#{hex}"]{background:#{hex};color:#{hex}}) }.join + preview_rules + cor_row_rules
  end

  def self.cor_row_rules
    cor_hues.map { |hex| %([data-swatch="#{hex}"]{background:#{hex};color:#{hex}}) }.join +
      %([data-swatch="#{NEUTRAL_SWATCH}"]{background:#{NEUTRAL_GRADIENT}})
  end

  def self.preview_rules
    BACKGROUNDS.map { |hex| %([data-preview-bg="#{hex}"]{#{Branding::Theme.background_variables(hex)}}) }.join +
      ACCENTS.map { |hex| Branding::PreviewSheet.accent_rule(hex) }.join +
      PANEL.map { |hex| Branding::PreviewSheet.panel_rule(hex) }.join +
      %([data-preview-bg="none"]{#{Branding::Theme.background_variables(nil)}})
  end
end
