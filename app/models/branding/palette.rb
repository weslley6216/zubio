class Branding::Palette
  extend StylesheetProducer

  BACKGROUNDS = %w[#16324A #F6EEF2 #1F4D3A #2B2B2B #F4F6F8].freeze
  ACCENTS = %w[#F0617A #8E4B6B #F2B33D #4FB3A9 #FFFFFF].freeze
  PANEL = %w[#1D4ED8 #0F766E #6D28D9 #334155 #F9C5D9].freeze

  SUGGESTIONS = { brand_background: BACKGROUNDS, brand_600: ACCENTS, panel_color: PANEL }.freeze
  STARTING = { brand_background: "#16324A", brand_600: "#F0617A" }.freeze

  def self.swatches
    @swatches ||= (BACKGROUNDS + ACCENTS).uniq.freeze
  end

  def self.extras(_attribute) = []

  def self.accent_suggestions(background:)
    tones = Branding::Tones.new(role: :brand_600, background: background)
    ACCENTS.map { |hex| tones.nearest_valid(hex) }
  end

  def self.stylesheet
    @stylesheet ||= (swatches + PANEL).uniq.map { |hex| %([data-swatch="#{hex}"]{background:#{hex};color:#{hex}}) }.join + preview_rules
  end

  def self.preview_rules
    BACKGROUNDS.map { |hex| %([data-preview-bg="#{hex}"]{#{Branding::Theme.background_variables(hex)}}) }.join +
      ACCENTS.map { |hex| %([data-preview-accent="#{hex}"]{#{Branding::Theme.accent_variables(hex)}}) }.join +
      PANEL.map { |hex| Branding::PreviewSheet.panel_rule(hex) }.join +
      %([data-preview-bg="none"]{#{Branding::Theme.background_variables(nil)}})
  end
end
