class Owner::PanelColorsController < Owner::BrandQuestionsController
  self.panel_subtitle = "Configurações"
  self.notice_message = "Painel atualizado.".freeze
  self.question_body = Components::Owner::BrandQuestion::PanelColor
  self.question_view = Views::Owner::PanelColors::Edit

  private

  def edit_path = edit_owner_panel_colors_path

  def submit_path = owner_panel_colors_path

  def page_stylesheet = palette_stylesheet_path(v: Branding::Palette.stylesheet_digest)

  def branding_attrs
    return {} unless submitted_panel_color.key?(:panel_color)

    choice = submitted_panel_color[:panel_color]
    value = choice == Branding::FOLLOW_BRAND_CHOICE ? nil : Branding.resolve_color(choice, submitted_panel_color[:panel_color_custom]) || ""
    { panel_color: value }
  end

  def submitted_panel_color
    @submitted_panel_color ||= params.require(:branding).permit(:panel_color, :panel_color_custom)
  end
end
