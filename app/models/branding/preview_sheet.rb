class Branding::PreviewSheet
  def self.accent_rule(hex)
    scale = Branding::ColorScale.new(hex)
    selector = %([data-preview-accent="#{hex}"])
    dark = Branding::Theme.accent_role_variables(scale, surface_theme: :dark)

    "#{selector}{#{Branding::Theme.accent_variables(hex)}#{Branding::Theme.accent_role_variables(scale, surface_theme: :light)}}" \
      "@media (prefers-color-scheme: dark){:root:not([data-theme=\"light\"]) #{selector}{#{dark}}}" \
      ":root[data-theme=\"dark\"] #{selector}{#{dark}}"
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
    theme_action = Branding::Theme.accent_action(scale, surface_theme: :light)

    "--panel-emblem:var(--theme-accent);--on-panel-emblem:var(--theme-on-accent);" \
      "#{Branding::Theme.accent_role_variables(scale, surface_theme: :light)}" \
      "--theme-accent:#{theme_action.hex};--theme-on-accent:#{theme_action.foreground};"
  end

  def self.panel_dark_variables(scale)
    theme_action = Branding::Theme.accent_action(scale, surface_theme: :dark)

    "--panel-emblem:var(--theme-accent);--on-panel-emblem:var(--theme-on-accent);" \
      "#{Branding::Theme.accent_role_variables(scale, surface_theme: :dark)}" \
      "--theme-accent:#{theme_action.hex};--theme-on-accent:#{theme_action.foreground};"
  end

  private_class_method :panel_light_variables, :panel_dark_variables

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
