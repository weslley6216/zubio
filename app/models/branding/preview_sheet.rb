class Branding::PreviewSheet
  def self.accent_rule(hex)
    %([data-preview-accent="#{hex}"]{#{Branding::Theme.accent_variables(hex)}#{Branding.ramp_variables("brand", Branding::ColorScale.new(hex))}})
  end

  def self.panel_rule(hex)
    scale = Branding::ColorScale.new(hex)
    soft = scale.tokens.fetch(Branding::SOFT_STEP.fetch(:light))
    ink = scale.tokens.fetch(Branding.ink_step(scale, :light))

    %([data-preview-panel="#{hex}"]{--panel:#{scale.hex};--on-panel:#{scale.foreground};) +
      "#{Branding.action_variables(scale)}--brand-soft:#{soft};--brand-ink:#{ink};}"
  end

  def initialize(bg:, accent:, panel: nil)
    @bg = bg
    @accent = accent
    @panel = panel
  end

  def stylesheet
    bg_rule + accent_rule + panel_rule
  end

  private

  def bg_rule
    return "" if @bg.blank?

    %([data-preview-bg="#{@bg}"]{#{Branding::Theme.background_variables(@bg)}})
  end

  def accent_rule
    return "" if @accent.blank?

    self.class.accent_rule(@accent)
  end

  def panel_rule
    return "" if @panel.blank?

    self.class.panel_rule(@panel)
  end
end
