class Components::Owner::ShareLink < Components::Base
  LABEL = "Seu link".freeze
  HELPER = "Mande esse endereço para os seus clientes. É por ele que eles marcam horário.".freeze
  COPY_LABEL = "Copiar".freeze
  COPIED_LABEL = "Copiado!".freeze
  WHATSAPP_LABEL = "Enviar no WhatsApp".freeze
  OPEN_LABEL = "Abrir minha página".freeze
  OPEN_SHORT_LABEL = "Abrir".freeze

  CARD_CLASS = "grid gap-3 rounded-2xl border border-line bg-surface p-4".freeze
  LABEL_ROW_CLASS = "flex items-center gap-1.5 text-[11px] leading-[normal] font-bold uppercase tracking-[0.08em] text-ink-subtle".freeze
  LABEL_ICON_CLASS = "h-3.5 w-3.5".freeze
  ADDRESS_CLASS = "flex min-h-12 items-center break-all rounded-[10px] border border-line-strong bg-surface-2 px-3.5 text-sm leading-[normal] font-bold text-ink".freeze
  HELPER_CLASS = "text-sm leading-relaxed text-ink-muted".freeze
  ACTIONS_CLASS = "flex gap-2.5".freeze
  ICON_CLASS = "h-4.5 w-4.5".freeze
  COPY_ICON_CLASS = "h-[17px] w-[17px]".freeze

  OPEN_CLASS = "flex min-h-[50px] w-full items-center justify-center gap-2 rounded-xl bg-brand-600 px-4 text-base leading-[normal] font-extrabold text-on-brand".freeze
  ACTION_CLASS = "flex min-h-[46px] items-center justify-center gap-2 rounded-xl whitespace-nowrap leading-[normal] font-extrabold".freeze
  OUTLINE_CLASS = "border-[1.5px] border-line-strong text-ink".freeze
  FINAL_TEXT_CLASS = "text-sm max-[374px]:text-[13px]".freeze
  PANEL_TEXT_CLASS = "text-[13px]".freeze
  OPEN_SHORT_CLASS = "#{ACTION_CLASS} #{OUTLINE_CLASS} #{PANEL_TEXT_CLASS} px-3 max-[374px]:px-2".freeze
  WHATSAPP_OUTLINE_CLASS = "#{ACTION_CLASS} #{OUTLINE_CLASS} #{FINAL_TEXT_CLASS} flex-1 px-2".freeze
  WHATSAPP_FILLED_CLASS = "#{ACTION_CLASS} #{PANEL_TEXT_CLASS} flex-1 bg-brand-600 px-1.5 text-on-brand".freeze
  COPY_FINAL_CLASS = "#{ACTION_CLASS} #{OUTLINE_CLASS} #{FINAL_TEXT_CLASS} px-4 max-[374px]:px-2".freeze
  COPY_PANEL_CLASS = "#{ACTION_CLASS} #{OUTLINE_CLASS} #{PANEL_TEXT_CLASS} px-3 max-[374px]:px-2".freeze

  def initialize(host:, name:, label: nil, helper: nil)
    @host = host
    @name = name
    @label = label
    @helper = helper
  end

  def view_template
    div(class: CARD_CLASS, data: {
      controller: "clipboard",
      clipboard_text_value: address,
      clipboard_copied_value: COPIED_LABEL
    }) do
      render_label if @label
      span(class: ADDRESS_CLASS, data: { share_address: true }) { @host }
      render_helper if @helper
      render_open_button unless @label
      div(class: ACTIONS_CLASS, data: { share_actions: true }) do
        render_whatsapp_action
        render_open_action if @label
        render_copy_action
      end
    end
  end

  private

  def render_open_button
    a(href: address, class: OPEN_CLASS, target: "_blank", rel: "noopener", data: { share_open: true }) do
      render_open_icon
      plain OPEN_LABEL
    end
  end

  def render_open_action
    a(href: address, class: OPEN_SHORT_CLASS, target: "_blank", rel: "noopener", data: { share_open: true }) { OPEN_SHORT_LABEL }
  end

  def render_whatsapp_action
    a(href: whatsapp_url, class: @label ? WHATSAPP_FILLED_CLASS : WHATSAPP_OUTLINE_CLASS, target: "_blank", rel: "noopener") do
      render_whatsapp_icon unless @label
      plain WHATSAPP_LABEL
    end
  end

  def render_copy_action
    button(type: "button", class: @label ? COPY_PANEL_CLASS : COPY_FINAL_CLASS, data: { action: "clipboard#copy" }) do
      render_copy_icon unless @label
      span(data: { clipboard_target: "label" }) { COPY_LABEL }
    end
  end

  def render_label
    div(class: LABEL_ROW_CLASS) do
      render_link_icon
      span { @label }
    end
  end

  def render_helper
    p(class: HELPER_CLASS) { @helper }
  end

  def render_link_icon
    render Components::Icon.new(:link, class: LABEL_ICON_CLASS)
  end

  def render_open_icon
    render Components::Icon.new(:square_arrow_out_up_right, class: ICON_CLASS)
  end

  def render_whatsapp_icon
    render Components::Icon.new(:message_circle, class: ICON_CLASS)
  end

  def render_copy_icon
    render Components::Icon.new(:copy, class: COPY_ICON_CLASS)
  end

  def address = "https://#{@host}"

  def message = "Oi! Agende seu horário: #{@name}, #{address}"

  def whatsapp_url = "https://wa.me/?text=#{CGI.escape(message)}"
end
