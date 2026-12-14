class Views::Owner::BrandQuestions::Edit < Views::Base
  SUBMIT_LABEL = "Salvar".freeze

  def initialize(tenant:, branding:, current_section:, subtitle:, body:, url:, page_stylesheet:, submit_class:)
    @tenant = tenant
    @branding = branding
    @current_section = current_section
    @subtitle = subtitle
    @body = body
    @url = url
    @page_stylesheet = page_stylesheet
    @submit_class = submit_class
  end

  def view_template
    render Views::Layouts::Application.new(title: "Marca · #{@tenant.name}", branding: @branding, page_stylesheet: @page_stylesheet, flash_in_content: true, panel: true) do
      render Components::Owner::Header.new(tenant: @tenant, branding: @branding, current_section: @current_section, subtitle: @subtitle)
      render Components::FlashBanner.new(container_class: "#{Components::Owner::Panel::CONTENT} grid gap-2 pt-4")
      main(class: Components::Owner::FormCard::PAGE_CLASS) do
        render Components::Owner::SettingsBackLink.new
        section(aria_labelledby: @body::HEADING_ID, data: preview_data, class: Components::Owner::FormCard::CARD_CLASS) do
          form_with(url: @url, method: :patch, multipart: true, class: Components::Owner::FormCard::FORM_CLASS) do |form|
            render @body.new(tenant: @tenant, branding: @branding)
            form.submit(SUBMIT_LABEL, class: @submit_class, data: { turbo_submits_with: "Enviando…" })
          end
        end
      end
    end
  end

  private

  def preview_data
    { panel: true, preview_bg: @branding.brand_background.presence || "none", preview_accent: @branding.brand_600 }
  end
end
