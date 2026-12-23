class Views::Mailers::Client::BookingReceipt < Views::Base
  SUCCESS_TITLE = "Horário confirmado".freeze
  SUBTITLE = "%<professional>s já está sabendo, %<client>s.".freeze
  WHEN_LABEL = "Quando".freeze
  SERVICE_LABEL = "Serviço".freeze
  DURATION_LABEL = "Duração".freeze
  PRICE_LABEL = "Valor".freeze
  BUTTON_LABEL = "Ver ou desmarcar".freeze
  BUTTON_NOTE = "O botão abre este horário em qualquer aparelho, sem precisar entrar. Ele também fica em Meus agendamentos.".freeze
  SIGNATURE_NOTE = "Agendado pelo Zubio".freeze
  FONT_URL = "https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap".freeze

  TABLE_ATTRS = { role: "presentation", cellpadding: 0, cellspacing: 0 }.freeze
  BODY_STYLE = "margin:0;background:#eef2f5;font-family:'Plus Jakarta Sans','Segoe UI',system-ui,sans-serif;-webkit-font-smoothing:antialiased;".freeze
  PREHEADER_STYLE = "display:none;max-height:0;overflow:hidden;".freeze
  OUTER_CELL_STYLE = "padding:24px 16px;".freeze
  CARD_CELL_STYLE = "padding:20px;".freeze
  BUTTON_TABLE_STYLE = "margin-top:16px;".freeze
  SIGNATURE_TABLE_STYLE = "margin-top:28px;".freeze
  SIGNATURE_CELL_STYLE = "text-align:center;".freeze
  SIGNATURE_LINK_WRAP_STYLE = "margin-top:2px;".freeze
  TITLE_STYLE = "font-size:22px;font-weight:800;letter-spacing:-0.02em;".freeze

  def initialize(tenant:, branding:, appointment:)
    @tenant = tenant
    @branding = branding
    @appointment = appointment
  end

  def view_template
    doctype
    html(lang: "pt-BR") do
      head do
        meta(charset: "utf-8")
        meta(name: "viewport", content: "width=device-width,initial-scale=1")
        link(rel: "stylesheet", href: FONT_URL)
      end
      body(style: BODY_STYLE) do
        render_preheader
        render_outer_table
      end
    end
  end

  private

  def labels = @labels ||= Appointment::Labels.new(@appointment)

  def theme = @theme ||= @branding.theme

  def tok(name) = theme.tokens.fetch(name)

  def render_preheader
    div(style: PREHEADER_STYLE, data: { preheader: true }) { preheader_text }
  end

  def preheader_text = "#{labels.when_label} · #{@appointment.service.name}"

  def render_outer_table
    table(**TABLE_ATTRS, width: "100%") do
      tr { td(align: "center", style: OUTER_CELL_STYLE) { render_content_table } }
    end
  end

  def render_content_table
    table(**TABLE_ATTRS, width: "600", style: content_table_style) do
      tr { render_band }
      tr { td(style: content_cell_style) { render_content } }
    end
  end

  def content_table_style
    "max-width:600px;width:100%;background:#{tok('bg')};border-radius:16px;overflow:hidden;color:#{tok('on-bg')};"
  end

  def content_cell_style = "padding:0 20px 24px;"

  def render_band
    td(style: band_style, data: { band: true }) do
      render_band_chip
      div(style: TITLE_STYLE) { SUCCESS_TITLE }
      div(style: subtitle_style) { subtitle }
    end
  end

  def band_style = "background:#{tok('bg')};color:#{tok('on-bg')};padding:34px 20px 44px;text-align:center;"

  def subtitle_style = "font-size:14px;color:#{tok('on-bg-muted')};margin-top:5px;"

  def subtitle
    Kernel.format(SUBTITLE, professional: @appointment.professional.display_name.split.first, client: @appointment.client.name.split.first)
  end

  def render_band_chip
    logo = @branding.invite_icon

    div(style: chip_style(logo)) do
      if logo
        img(src: rails_storage_proxy_url(logo, host: @tenant.canonical_host, protocol: "https"), alt: @tenant.name,
          width: 44, height: 44, style: "display:block;width:44px;height:44px;border-radius:9px;", data: { brand_logo: true })
      else
        span(style: initial_style, data: { brand_initial: true }) { @tenant.initial }
      end
    end
  end

  def chip_style(logo)
    style = "width:56px;height:56px;border-radius:14px;background:#{tok('card')};margin:0 auto 14px;text-align:center;"
    style += "padding:6px;box-sizing:border-box;" if logo
    style
  end

  def initial_style = "color:#{tok('focus')};font-size:26px;font-weight:800;line-height:56px;text-align:center;"

  def render_content
    render_detail_card
    render_button
    render_button_note
    render_signature
  end

  def render_detail_card
    table(**TABLE_ATTRS, width: "100%", style: card_table_style) do
      tr { td(style: CARD_CELL_STYLE) { render_detail_rows } }
    end
  end

  def card_table_style = "background:#{tok('card')};border-radius:16px;"

  def render_detail_rows
    render_detail_row(WHEN_LABEL, labels.when_label)
    render_divider
    render_detail_row(SERVICE_LABEL, @appointment.service.name)
    render_divider
    render_detail_row(DURATION_LABEL, labels.compact_duration_label)
    render_divider
    render_detail_row(PRICE_LABEL, labels.price_label)
  end

  def render_detail_row(caption, text)
    table(**TABLE_ATTRS, width: "100%") do
      tr do
        td(style: row_label_style) { caption }
        td(style: row_value_style) { text }
      end
    end
  end

  def row_label_style
    "font-size:12px;font-weight:700;letter-spacing:0.04em;text-transform:uppercase;color:#{tok('on-card-muted')};width:78px;vertical-align:baseline;"
  end

  def row_value_style
    "font-size:15px;font-weight:700;color:#{tok('on-card')};vertical-align:baseline;font-variant-numeric:tabular-nums;"
  end

  def render_divider = div(style: row_divider_style)

  def row_divider_style = "height:1px;background:#{tok('card-line')};margin:14px 0;"

  def render_button
    table(**TABLE_ATTRS, width: "100%", style: BUTTON_TABLE_STYLE) do
      tr do
        td(align: "center", style: button_cell_style) do
          a(href: client_appointment_url(host: @tenant.canonical_host, token: @appointment.cancel_token),
            style: button_link_style, data: { receipt_link: true }) { BUTTON_LABEL }
        end
      end
    end
  end

  def button_cell_style = "background:#{tok('accent')};border-radius:12px;"

  def button_link_style
    "display:block;padding:13px 16px;color:#{tok('on-accent')};font-size:15px;font-weight:800;text-decoration:none;"
  end

  def render_button_note = p(style: button_note_style) { BUTTON_NOTE }

  def button_note_style = "font-size:12px;color:#{tok('on-bg-muted')};margin-top:10px;text-align:center;"

  def render_signature
    table(**TABLE_ATTRS, width: "100%", style: SIGNATURE_TABLE_STYLE) do
      tr { td(align: "center", style: SIGNATURE_CELL_STYLE) { render_signature_content } }
    end
  end

  def render_signature_content
    render_signature_separator
    div(style: signature_name_style) { @tenant.name }
    div(style: SIGNATURE_LINK_WRAP_STYLE) do
      a(href: root_url(host: @tenant.canonical_host), style: signature_link_style, data: { signature_link: true }) { @tenant.canonical_host }
    end
    div(style: signature_note_style) { SIGNATURE_NOTE }
  end

  def render_signature_separator = div(style: signature_separator_style)

  def signature_separator_style = "border-top:1px solid #{tok('bg-tint')};width:60px;margin:0 auto 16px;"

  def signature_name_style = "font-size:14px;font-weight:800;color:#{tok('on-bg')};"

  def signature_link_style = "font-size:13px;color:#{tok('on-bg-muted')};text-decoration:none;"

  def signature_note_style = "font-size:11px;color:#{tok('on-bg-muted')};margin-top:12px;"
end
