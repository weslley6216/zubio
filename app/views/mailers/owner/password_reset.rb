class Views::Mailers::Owner::PasswordReset < Views::Mailers::Owner::Layout
  TITLE = "Recuperar senha".freeze
  GREETING = "Olá, %<name>s! Recebemos um pedido para trocar a senha da sua conta. Para escolher uma senha nova, abra este link em até 2 horas.".freeze
  BUTTON_LABEL = "Escolher nova senha".freeze
  NOTE = "Se você pediu mais de uma vez, só o link mais recente funciona. Se não foi você, ignore este e-mail: sua senha continua a mesma.".freeze
  PREHEADER = "Para escolher uma senha nova, abra este link em até 2 horas".freeze

  def initialize(tenant:, branding:, owner:, token:)
    @tenant = tenant
    @branding = branding
    @owner = owner
    @token = token
  end

  private

  def named_tenant? = @tenant.name.present?

  def preheader_text = PREHEADER

  def band_theme = @band_theme ||= named_tenant? ? @branding.theme : Branding.platform_default.theme

  def band_letter = named_tenant? ? @tenant.initial : "Z"

  def band_logo
    return unless named_tenant? && @branding.invite_icon

    rails_storage_proxy_url(@branding.invite_icon, host: @tenant.canonical_host, protocol: "https")
  end

  def band_title = TITLE

  def band_subtitle = named_tenant? ? @tenant.name : @tenant.canonical_host

  def note_text = NOTE

  def render_card_area
    render_card do
      render_paragraph(Kernel.format(GREETING, name: @owner.name))
      render_primary_button(label: BUTTON_LABEL, href: button_href, weight: 700)
    end
  end

  def button_href = edit_owner_password_reset_url(host: @tenant.canonical_host, token: @token)
end
