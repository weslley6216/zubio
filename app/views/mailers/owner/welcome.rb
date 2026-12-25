class Views::Mailers::Owner::Welcome < Views::Mailers::Owner::Layout
  TITLE = "Sua conta está pronta".freeze
  GREETING = "Olá, %<name>s! Sua conta no Zubio está criada. Quando quiser voltar e continuar de onde parou, é por este link:".freeze
  BUTTON_LABEL = "Continuar de onde parei".freeze
  NOTE = "Ainda não terminou de montar sua página? Ela só aparece para as clientes depois do último passo.".freeze
  PREHEADER = "Quando quiser voltar e continuar de onde parou, é por este link".freeze
  HOST_LINE_STYLE = "margin-top:14px;font-size:13px;color:#68798a;text-align:center;word-break:break-all;".freeze

  def initialize(owner:)
    @owner = owner
  end

  private

  def preheader_text = PREHEADER

  def band_theme = @band_theme ||= Branding.platform_default.theme

  def band_letter = "Z"

  def band_logo = nil

  def band_title = TITLE

  def band_subtitle = @owner.name

  def note_text = NOTE

  def render_card_area
    render_card do
      render_paragraph(greeting)
      render_primary_button(label: BUTTON_LABEL, href: button_href)
      div(style: HOST_LINE_STYLE, data: { platform_host: true }) { Tenant::PLATFORM_HOST }
    end
  end

  def greeting = Kernel.format(GREETING, name: @owner.name)

  def button_href = new_login_link_url(host: Tenant::PLATFORM_HOST, email: @owner.email)
end
