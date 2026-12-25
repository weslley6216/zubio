class Views::Mailers::Owner::NewAppointment < Views::Mailers::Owner::Layout
  TITLE = "Novo agendamento".freeze
  SUBTITLE = "%<client>s marcou pela sua página, %<owner>s.".freeze
  WHEN_LABEL = "Quando".freeze
  SERVICE_LABEL = "Serviço".freeze
  CLIENT_LABEL = "Cliente".freeze
  WHATSAPP_LABEL = "WhatsApp".freeze
  PRIMARY_BUTTON_LABEL = "Abrir na agenda".freeze
  SECONDARY_BUTTON_LABEL = "Chamar no WhatsApp".freeze
  NOTE_TEXT = "O horário já está bloqueado na sua agenda. Para desmarcar, use o painel.".freeze
  FOOTER_NOTE_TEXT = "Você recebe este aviso a cada horário marcado na sua página.".freeze

  LABEL_STYLE =
    "width:92px;padding:0;font-size:12px;font-weight:700;letter-spacing:0.04em;text-transform:uppercase;color:#68798a;vertical-align:baseline;".freeze
  VALUE_STYLE = "padding:0;font-size:15px;font-weight:700;color:#0e1a24;vertical-align:baseline;font-variant-numeric:tabular-nums;".freeze
  PRIMARY_BUTTON_TABLE_STYLE = "margin-top:16px;".freeze
  FOOTER_DIVIDER_STYLE = "height:1px;background:#e4eaef;margin-top:24px;".freeze
  ROW_DIVIDER_STYLE = "height:1px;background:#e4eaef;margin:14px 0;".freeze

  def initialize(tenant:, branding:, owner:, appointment:)
    @tenant = tenant
    @branding = branding
    @owner = owner
    @appointment = appointment
  end

  private

  def labels = @labels ||= Appointment::Labels.new(@appointment)

  def preheader_text = "#{@appointment.service.name} · #{@appointment.client.phone_display}"

  def band_theme = @band_theme ||= @branding.theme

  def band_letter = @tenant.initial

  def band_logo
    return unless @branding.invite_icon

    rails_storage_proxy_url(@branding.invite_icon, host: @tenant.canonical_host, protocol: "https")
  end

  def band_title = TITLE

  def band_subtitle = Kernel.format(SUBTITLE, client: @appointment.client.first_name, owner: @owner.name.split.first)

  def note_text = NOTE_TEXT

  def footer_note = FOOTER_NOTE_TEXT

  def divider_style = FOOTER_DIVIDER_STYLE

  def render_card_area
    render_card { render_definition_rows(definition_pairs, label_style: LABEL_STYLE, value_style: VALUE_STYLE, divider_style: ROW_DIVIDER_STYLE) }
    render_primary_button(label: PRIMARY_BUTTON_LABEL, href: owner_appointment_url(@appointment, host: @tenant.canonical_host),
      weight: 700, border: true, table_style: PRIMARY_BUTTON_TABLE_STYLE)
    render_secondary_button(label: SECONDARY_BUTTON_LABEL, href: @appointment.client.whatsapp_url)
  end

  def definition_pairs
    [
      [ WHEN_LABEL, labels.when_label ],
      [ SERVICE_LABEL, @appointment.service.name ],
      [ CLIENT_LABEL, @appointment.client.name ],
      [ WHATSAPP_LABEL, @appointment.client.phone_display ]
    ]
  end
end
