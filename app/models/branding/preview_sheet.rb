class Branding::PreviewSheet
  def self.accent_rule(hex)
    %([data-preview-accent="#{hex}"]{#{Branding::Theme.accent_variables(hex)}#{Branding.ramp_variables("brand", Branding::ColorScale.new(hex))}})
  end

  def self.panel_rule(hex)
    scale = Branding::ColorScale.new(hex)
    selector = %([data-preview-panel="#{hex}"])
    dark = panel_dark_variables(scale)

    "#{selector}{--panel:#{scale.hex};--on-panel:#{scale.foreground};#{panel_light_variables(scale)}}" \
      "@media (prefers-color-scheme: dark){:root:not([data-theme=\"light\"]) #{selector}{#{dark}}}" \
      ":root[data-theme=\"dark\"] #{selector}{#{dark}}"
  end

  def self.panel_light_variables(scale)
    action = Branding.action_scale(scale, :light)
    theme_action = Branding::Theme.accent_action(scale, surface_theme: :light)

    "#{Branding.action_variables(scale)}#{panel_tones(scale, :light)}#{panel_emblem(action)}" \
      "#{Branding::Theme.accent_role_variables(scale, surface_theme: :light)}" \
      "--theme-accent:#{theme_action.hex};--theme-on-accent:#{theme_action.foreground};"
  end

  def self.panel_dark_variables(scale)
    accent = Branding::ColorScale.new(scale.tokens.fetch(Branding::DARK_ACCENT_STEP))
    theme_action = Branding::Theme.accent_action(scale, surface_theme: :dark)

    "--brand-600:#{scale.hex};--on-brand:#{scale.foreground};#{panel_tones(scale, :dark)}#{panel_emblem(accent)}" \
      "#{Branding::Theme.accent_role_variables(scale, surface_theme: :dark)}" \
      "--theme-accent:#{theme_action.hex};--theme-on-accent:#{theme_action.foreground};"
  end

  def self.panel_tones(scale, theme)
    soft = scale.tokens.fetch(Branding::SOFT_STEP.fetch(theme))
    ink = scale.tokens.fetch(Branding.ink_step(scale, theme))

    "--brand-soft:#{soft};--brand-ink:#{ink};"
  end

  def self.panel_emblem(scale)
    "--panel-emblem:#{scale.hex};--on-panel-emblem:#{scale.foreground};"
  end

  private_class_method :panel_light_variables, :panel_dark_variables, :panel_tones, :panel_emblem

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
