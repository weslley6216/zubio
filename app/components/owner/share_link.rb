class Components::Owner::ShareLink < Components::Base
  LABEL = "Seu link".freeze
  HELPER = "Mande esse endereço para os seus clientes. É por ele que eles marcam horário.".freeze
  COPY_LABEL = "Copiar".freeze
  COPIED_LABEL = "Copiado!".freeze
  WHATSAPP_LABEL = "Enviar no WhatsApp".freeze
  OPEN_LABEL = "Abrir minha página".freeze
  OPEN_SHORT_LABEL = "Abrir".freeze

  CARD_CLASS = "grid gap-3 rounded-2xl border border-line bg-surface p-4 journey:gap-3.5 journey:p-6.5 journey:shadow-[0_14px_40px_rgba(14,26,36,0.12)]".freeze
  DESKTOP_LABEL_CLASS = "hidden text-[11px] leading-[normal] font-bold uppercase tracking-[0.08em] text-ink-subtle journey:block".freeze
  LABEL_CLASS = "text-[11px] leading-[normal] font-bold uppercase tracking-[0.08em] text-ink-muted".freeze
  ADDRESS_CLASS = "flex min-h-12 items-center break-all rounded-[10px] border border-line-strong bg-surface-2 px-3.5 text-sm leading-[normal] font-bold text-ink journey:text-[16px]".freeze
  HELPER_CLASS = "text-sm leading-relaxed text-ink-muted".freeze
  ACTIONS_CLASS = "flex gap-2.5".freeze
  ICON_CLASS = "h-4.5 w-4.5".freeze
  COPY_ICON_CLASS = "h-[17px] w-[17px]".freeze

  OPEN_CLASS = "flex min-h-[50px] w-full items-center justify-center gap-2 rounded-xl bg-(--theme-accent) px-4 text-base leading-[normal] font-extrabold text-(--theme-on-accent)".freeze
  ACTION_CLASS = "flex min-h-[46px] items-center justify-center gap-2 rounded-xl whitespace-nowrap leading-[normal] font-extrabold".freeze
  OUTLINE_CLASS = "border-[1.5px] border-line-strong text-ink".freeze
  FINAL_TEXT_CLASS = "text-sm max-[374px]:text-[13px] journey:min-h-12 journey:text-[15px]".freeze
  PANEL_TEXT_CLASS = "text-[13px]".freeze
  OPEN_SHORT_CLASS = "#{ACTION_CLASS} #{OUTLINE_CLASS} #{PANEL_TEXT_CLASS} px-3 max-[374px]:px-2".freeze
  WHATSAPP_OUTLINE_CLASS = "#{ACTION_CLASS} #{OUTLINE_CLASS} #{FINAL_TEXT_CLASS} flex-1 px-2".freeze
  WHATSAPP_FILLED_CLASS = "#{ACTION_CLASS} #{PANEL_TEXT_CLASS} flex-1 bg-(--theme-accent) px-1.5 text-(--theme-on-accent)".freeze
  COPY_FINAL_CLASS = "#{ACTION_CLASS} #{OUTLINE_CLASS} #{FINAL_TEXT_CLASS} px-4 max-[374px]:px-2".freeze
  COPY_PANEL_CLASS = "#{ACTION_CLASS} #{OUTLINE_CLASS} #{PANEL_TEXT_CLASS} px-3 max-[374px]:px-2".freeze

  PANEL_CARD_CLASS = "flex flex-col gap-3 rounded-[14px] border border-line bg-surface p-4 shadow-[0_1px_2px_rgba(14,26,36,0.04)] lg:gap-4 lg:rounded-2xl lg:p-6".freeze
  PANEL_HEADER_CLASS = "flex items-center gap-2".freeze
  PANEL_ICON_CLASS = "h-4 w-4 flex-none text-(--theme-accent-ink)".freeze
  PANEL_ADDRESS_CLASS = "break-all rounded-[10px] border border-line bg-surface-2 px-3.5 py-3 text-sm leading-[normal] font-bold text-ink lg:min-w-0 lg:flex-1 lg:break-normal lg:wrap-anywhere lg:text-[15px]".freeze
  PANEL_HELPER_CLASS = "text-[13px] leading-[1.5] text-ink-muted".freeze
  PANEL_MOBILE_CLASS = "flex flex-col gap-3 lg:hidden".freeze
  PANEL_MOBILE_ACTIONS_CLASS = "flex gap-2".freeze
  PANEL_DESKTOP_CLASS = "hidden lg:flex lg:flex-col lg:gap-4".freeze
  PANEL_DESKTOP_ROW_CLASS = "flex items-center gap-2.5".freeze
  PANEL_BUTTON_CLASS = "flex min-h-11 items-center justify-center rounded-[10px] text-sm leading-[normal] font-bold whitespace-nowrap max-[374px]:px-2".freeze
  PANEL_WHATSAPP_CLASS = "#{PANEL_BUTTON_CLASS} flex-1 gap-2 bg-(--theme-accent) px-3.5 text-(--theme-on-accent) lg:flex-none lg:px-[18px]".freeze
  PANEL_COPY_CLASS = "#{PANEL_BUTTON_CLASS} flex-none gap-1.5 border border-line-strong px-3.5 text-ink lg:gap-2 lg:px-4".freeze
  PANEL_BUTTON_ICON_CLASS = ICON_CLASS

  def initialize(host:, name:, label: nil, desktop_label: nil, helper: nil, variant: :standard)
    @host = host
    @name = name
    @label = label
    @desktop_label = desktop_label
    @helper = helper
    @variant = variant
  end

  def view_template
    @variant == :panel ? render_panel : render_standard
  end

  private

  def render_standard
    div(class: CARD_CLASS, data: {
      controller: "clipboard",
      clipboard_text_value: address,
      clipboard_copied_value: COPIED_LABEL
    }) do
      render_label if @label
      render_desktop_label if @desktop_label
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

  def render_panel
    div(class: PANEL_CARD_CLASS, data: {
      controller: "clipboard",
      clipboard_text_value: address,
      clipboard_copied_value: COPIED_LABEL
    }) do
      render_panel_header
      render_panel_mobile
      render_panel_desktop
    end
  end

  def render_panel_header
    div(class: PANEL_HEADER_CLASS) do
      render Components::Icon.new(:link, class: PANEL_ICON_CLASS)
      render_label
    end
  end

  def render_panel_mobile
    div(class: PANEL_MOBILE_CLASS, data: { share_panel_mobile: true }) do
      render_panel_address
      render_panel_helper
      div(class: PANEL_MOBILE_ACTIONS_CLASS) do
        render_panel_whatsapp_button
        render_panel_copy_button
      end
    end
  end

  def render_panel_desktop
    div(class: PANEL_DESKTOP_CLASS, data: { share_panel_desktop: true }) do
      div(class: PANEL_DESKTOP_ROW_CLASS) do
        render_panel_address
        render_panel_copy_button
        render_panel_whatsapp_button
      end
      render_panel_helper
    end
  end

  def render_panel_address
    span(class: PANEL_ADDRESS_CLASS, data: { share_address: true }) { @host }
  end

  def render_panel_helper
    p(class: PANEL_HELPER_CLASS) { @helper }
  end

  def render_panel_whatsapp_button
    a(href: whatsapp_url, class: PANEL_WHATSAPP_CLASS, target: "_blank", rel: "noopener") do
      render Components::Icon.new(:message_circle, class: PANEL_BUTTON_ICON_CLASS)
      plain WHATSAPP_LABEL
    end
  end

  def render_panel_copy_button
    button(type: "button", class: PANEL_COPY_CLASS, data: { action: "clipboard#copy" }) do
      render Components::Icon.new(:copy, class: PANEL_BUTTON_ICON_CLASS)
      span(data: { clipboard_target: "label" }) { COPY_LABEL }
    end
  end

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
    span(class: LABEL_CLASS) { @label }
  end

  def render_desktop_label
    span(class: DESKTOP_LABEL_CLASS) { @desktop_label }
  end

  def render_helper
    p(class: HELPER_CLASS) { @helper }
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
