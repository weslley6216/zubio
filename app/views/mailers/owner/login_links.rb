class Views::Mailers::Owner::LoginLinks < Views::Mailers::Owner::Layout
  TITLE = "Seus acessos".freeze
  GREETING = "Encontramos estas contas para o seu e-mail. Entre pelo link do seu estabelecimento:".freeze
  NOTE = "Cada botão entra direto no painel, sem pedir senha. Os links valem por 30 minutos. Não encaminhe este e-mail.".freeze
  PREHEADER = "Encontramos estas contas para o seu e-mail".freeze
  BUTTON_LABEL = "Entrar".freeze
  ROW_TABLE_STYLE = "margin-top:14px;".freeze
  ROW_CELL_STYLE = "padding:12px 14px;border:1px solid #e4eaef;border-radius:12px;".freeze
  ROW_EMBLEM_CELL_STYLE = "width:40px;".freeze
  ROW_TEXT_CELL_STYLE = "padding-left:12px;".freeze
  ROW_NAME_STYLE = "font-size:15px;font-weight:800;color:#0e1a24;".freeze
  ROW_HOST_STYLE = "margin-top:2px;font-size:12px;color:#68798a;word-break:break-word;".freeze
  ROW_EMBLEM_LOGO_STYLE = "width:40px;height:40px;border-radius:10px;background:#ffffff;padding:4px;box-sizing:border-box;".freeze
  ROW_EMBLEM_LOGO_IMG_STYLE = "display:block;width:32px;height:32px;border-radius:7px;".freeze
  ROW_ACTION_CELL_STYLE = "width:81px;text-align:right;".freeze

  def initialize(targets:, email:)
    @targets = targets
    @email = email
  end

  private

  def preheader_text = PREHEADER

  def band_theme = @band_theme ||= Branding.platform_default.theme

  def band_letter = "Z"

  def band_logo = nil

  def band_title = TITLE

  def band_subtitle = @email

  def note_text = NOTE

  def render_card_area
    render_card do
      render_paragraph(GREETING)
      @targets.each { |target| render_row(target) }
    end
  end

  def render_row(target)
    tenant = target.tenant

    table(**TABLE_ATTRS, width: "100%", style: ROW_TABLE_STYLE) do
      tr { td(style: ROW_CELL_STYLE) { render_row_content(tenant, target) } }
    end
  end

  def render_row_content(tenant, target)
    table(**TABLE_ATTRS, width: "100%") do
      tr do
        td(style: ROW_EMBLEM_CELL_STYLE) { render_row_emblem(tenant) }
        td(style: ROW_TEXT_CELL_STYLE) do
          div(style: ROW_NAME_STYLE) { row_label(tenant) }
          div(style: ROW_HOST_STYLE) { tenant.canonical_host }
        end
        td(style: ROW_ACTION_CELL_STYLE) { render_row_button(tenant, target) }
      end
    end
  end

  def row_label(tenant) = tenant.name.presence || tenant.canonical_host

  def row_theme(tenant)
    row_themes[tenant.id] ||= tenant.name.present? ? tenant.branding_or_default.theme : Branding.platform_default.theme
  end

  def row_themes = @row_themes ||= {}

  def row_logo(tenant)
    return unless tenant.name.present?

    icon = tenant.branding_or_default.invite_icon
    return unless icon

    rails_storage_proxy_url(icon, host: tenant.canonical_host, protocol: "https")
  end

  def render_row_emblem(tenant)
    logo = row_logo(tenant)

    if logo
      div(style: ROW_EMBLEM_LOGO_STYLE) do
        img(src: logo, alt: tenant.name, width: 32, height: 32, style: ROW_EMBLEM_LOGO_IMG_STYLE, data: { row_logo: true })
      end
    else
      div(style: row_emblem_initial_style(tenant), data: { row_initial: true }) { tenant.initial || "Z" }
    end
  end

  def row_emblem_initial_style(tenant)
    theme = row_theme(tenant)

    "width:40px;height:40px;border-radius:10px;background:#{theme.tokens.fetch('accent')};color:#{theme.tokens.fetch('on-accent')};" \
      "font-size:18px;font-weight:800;text-align:center;line-height:40px;"
  end

  def render_row_button(tenant, target)
    a(href: owner_login_url(host: tenant.canonical_host, token: target.login_link_token, email: target.email),
      style: row_button_style(tenant), data: { row_button: true }) { BUTTON_LABEL }
  end

  def row_button_style(tenant)
    theme = row_theme(tenant)

    "display:inline-block;min-height:44px;line-height:44px;padding:0 14px;background:#{theme.tokens.fetch('accent')};" \
      "color:#{theme.tokens.fetch('on-accent')};border-radius:10px;font-size:14px;font-weight:700;text-decoration:none;"
  end
end
