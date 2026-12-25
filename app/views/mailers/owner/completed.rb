class Views::Mailers::Owner::Completed < Views::Mailers::Owner::Layout
  TITLE = "Sua página está no ar".freeze
  GREETING = "Olá, %<owner>s! A página de %<tenant>s está no ar. O endereço é:".freeze
  BUTTON_LABEL = "Abrir minha página".freeze
  NOTE = "Mande esse link pra quem você quiser: é por ele que seus clientes marcam horário.".freeze
  PREHEADER = "A página de %<tenant>s está no ar".freeze
  ADDRESS_BOX_STYLE = "margin-top:14px;padding:12px 14px;background:#f8fafb;border:1px solid #e4eaef;border-radius:10px;font-size:15px;font-weight:700;text-align:center;".freeze

  def initialize(tenant:, branding:, owner:)
    @tenant = tenant
    @branding = branding
    @owner = owner
  end

  private

  def preheader_text = Kernel.format(PREHEADER, tenant: @tenant.name)

  def band_theme = @band_theme ||= @branding.theme

  def band_letter = @tenant.initial

  def band_logo
    return unless @branding.invite_icon

    rails_storage_proxy_url(@branding.invite_icon, host: @tenant.canonical_host, protocol: "https")
  end

  def band_title = TITLE

  def band_subtitle = @tenant.name

  def note_text = NOTE

  def render_card_area
    render_card do
      render_paragraph(greeting)
      div(style: ADDRESS_BOX_STYLE, data: { address: true }) { @tenant.canonical_host }
      render_primary_button(label: BUTTON_LABEL, href: root_url(host: @tenant.canonical_host))
    end
  end

  def greeting = Kernel.format(GREETING, owner: @owner.name, tenant: @tenant.name)
end
