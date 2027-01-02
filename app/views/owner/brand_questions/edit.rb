class Views::Owner::BrandQuestions::Edit < Views::Base
  include Components::Form::Styles

  SUBMIT_LABEL = "Salvar".freeze

  def initialize(tenant:, branding:, current_section:, subtitle:, body:, url:, page_stylesheet:)
    @tenant = tenant
    @branding = branding
    @current_section = current_section
    @subtitle = subtitle
    @body = body
    @url = url
    @page_stylesheet = page_stylesheet
  end

  def view_template
    render Views::Layouts::Application.new(title: "Marca · #{@tenant.name}", branding: @branding, page_stylesheet: @page_stylesheet, flash_in_content: true, panel: true) do
      render Components::Owner::Header.new(tenant: @tenant, branding: @branding, current_section: @current_section, subtitle: @subtitle)
      render Components::FlashBanner.new(container_class: "#{Components::Owner::Panel::CONTENT} grid gap-2 pt-4")
      main(class: page_class) do
        render Components::Owner::SettingsBackLink.new
        section(aria_labelledby: @body::HEADING_ID, data: preview_data, class: card_class) do
          form_with(url: @url, method: :patch, multipart: true, class: form_class, data: { controller: "field-errors" }) do |form|
            render @body.new(tenant: @tenant, branding: @branding)
            form.submit(submit_label, class: submit_class, data: { turbo_submits_with: "Enviando…" })
            render_secondary_action
          end
        end
      end
    end
  end

  private

  def submit_label = SUBMIT_LABEL

  def render_secondary_action = nil

  def page_class = Components::Owner::FormCard::PAGE_CLASS

  def card_class = Components::Owner::FormCard::CARD_CLASS

  def form_class = Components::Owner::FormCard::FORM_CLASS

  def submit_class = PLATFORM_SUBMIT

  def preview_data
    { panel: true, preview_bg: @branding.background_hex.presence || "none", preview_accent: @branding.accent_hex }
  end
end
