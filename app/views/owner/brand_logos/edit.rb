class Views::Owner::BrandLogos::Edit < Views::Owner::BrandQuestions::Edit
  REMOVE_CLASS = "min-h-[46px] w-full cursor-pointer rounded-[10px] border border-danger-line bg-surface text-[14px] font-bold text-danger".freeze

  private

  def card_class = nil

  def submit_class = Views::Owner::PanelColors::Edit::SUBMIT_CLASS

  def submit_label = I18n.t("owner.brand_question.logo.save")

  def render_secondary_action
    return unless @branding.logo_stored?

    button(type: "submit", name: "branding[remove_logo]", value: "1", class: REMOVE_CLASS) do
      I18n.t("owner.brand_question.logo.remove")
    end
  end
end
