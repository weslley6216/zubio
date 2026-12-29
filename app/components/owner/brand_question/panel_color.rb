class Components::Owner::BrandQuestion::PanelColor < Components::Base
  HEADING_ID = "form-heading".freeze
  TITLE = "A cor do seu painel".freeze
  HELP = "Só você vê. A página dos seus clientes continua com as cores da sua marca.".freeze
  FOLLOW_LABEL = "Igual ao destaque da marca".freeze
  FOLLOW_HINT = "Segue a cor do botão da sua página".freeze
  GROUP_LABEL = "Ou uma cor só do painel".freeze
  PREVIEW_TODAY_LABEL = "HOJE".freeze
  PREVIEW_DAY_NUMBER = "08".freeze
  PREVIEW_APPOINTMENT = "09:45 · Ana Paula".freeze
  PREVIEW_STATUS = "Confirmado".freeze
  PREVIEW_CAPTION = "Prévia: o topo e a agenda do seu painel".freeze

  ROOT_CLASS = "flex flex-col gap-5 leading-[normal]".freeze
  HEADING_BLOCK_CLASS = "flex flex-col gap-1.5".freeze
  TITLE_CLASS = "text-[24px] font-extrabold tracking-[-0.02em] text-ink".freeze
  HELP_CLASS = "text-[14px] leading-[1.5] text-ink-muted".freeze
  FOLLOW_ROW_CLASS = "flex min-h-[78px] items-center gap-3 rounded-[14px] border border-line px-3.5 py-2.5".freeze
  FOLLOW_TEXT_CLASS = "flex flex-grow flex-col gap-0.5".freeze
  FOLLOW_LABEL_CLASS = "text-[14px] font-bold text-ink".freeze
  FOLLOW_HINT_CLASS = "text-[12px] text-ink-muted".freeze
  FOLLOW_DOT_CLASS = "h-5 w-5 flex-none rounded-full border-2 border-line-strong peer-checked:border-[6px] peer-checked:border-ink".freeze
  GROUP_CLASS = "flex flex-col gap-2.5".freeze
  GROUP_LABEL_CLASS = "text-[15px] font-extrabold text-ink".freeze
  PREVIEW_CLASS = "flex flex-col gap-2".freeze
  PREVIEW_FRAME_CLASS = "overflow-hidden rounded-[14px] border border-line bg-canvas".freeze
  PREVIEW_HEADER_CLASS = "flex items-center gap-2.5 border-b border-line bg-surface px-3.5 py-2.5 text-ink".freeze
  PREVIEW_EMBLEM_CLASS = "grid h-7 w-7 flex-none place-items-center rounded-lg bg-(--panel-emblem) text-[12px] font-extrabold text-(--on-panel-emblem)".freeze
  PREVIEW_NAME_CLASS = "flex-grow text-[13px] font-extrabold".freeze
  PREVIEW_AGENDA_CLASS = "flex items-center gap-2.5 px-3.5 py-3".freeze
  PREVIEW_DAY_CLASS = "flex flex-col items-center gap-0 rounded-[10px] bg-(--theme-accent) px-3 py-1.5 text-(--theme-on-accent)".freeze
  PREVIEW_DAY_LABEL_CLASS = "text-[9px] font-bold".freeze
  PREVIEW_DAY_NUMBER_CLASS = "text-[15px] font-extrabold leading-[1.15] tabular-nums".freeze
  PREVIEW_CARD_CLASS = "flex flex-grow flex-col gap-0.5 rounded-[10px] border border-line bg-surface px-3 py-2".freeze
  PREVIEW_APPOINTMENT_CLASS = "text-[12px] font-bold text-ink".freeze
  PREVIEW_STATUS_CLASS = "self-start rounded-full bg-(--theme-accent-soft) px-1.5 py-0.5 text-[9px] font-extrabold uppercase text-(--theme-accent-ink)".freeze
  PREVIEW_CAPTION_CLASS = "text-center text-[12px] text-ink-muted".freeze

  def initialize(tenant:, branding:)
    @tenant = tenant
    @branding = branding
  end

  def view_template
    div(class: ROOT_CLASS, data: { controller: "color-swatch", action: "turbo:frame-load->color-swatch#arrive turbo:before-frame-render->color-swatch#preloadSwatches change->color-swatch#choose" }) do
      div(class: HEADING_BLOCK_CLASS) do
        h1(id: HEADING_ID, class: TITLE_CLASS) { TITLE }
        p(class: HELP_CLASS) { HELP }
      end
      render_follow_row
      render_group
      render Components::Form::Errors.new(messages: @branding.errors[:panel_color])
      render_preview
    end
  end

  private

  def render_follow_row
    label(class: FOLLOW_ROW_CLASS, data: { row_option: true }) do
      input(type: "radio", name: "branding[panel_color]", value: Branding::FOLLOW_BRAND_CHOICE, checked: @branding.panel_color.nil?,
        class: "peer sr-only", aria_label: "#{FOLLOW_LABEL}: #{FOLLOW_HINT}", data: { hex: @branding.color_scale.hex.upcase })
      render Components::ColorChip.new(attribute: :accent_hex, size: :row)
      div(class: FOLLOW_TEXT_CLASS) do
        span(class: FOLLOW_LABEL_CLASS) { FOLLOW_LABEL }
        span(class: FOLLOW_HINT_CLASS) { FOLLOW_HINT }
      end
      span(class: FOLLOW_DOT_CLASS)
    end
  end

  def render_group
    div(class: GROUP_CLASS) do
      render Components::Form::ColorSwatches.new(label: GROUP_LABEL, hint: "", attribute: :panel_color, role: :panel, selected: @branding.panel_color, label_class: GROUP_LABEL_CLASS)
    end
  end

  def render_preview
    div(class: PREVIEW_CLASS, data: { "color-swatch-target": "preview", preview_panel: @branding.panel_scale.hex.upcase }) do
      div(class: PREVIEW_FRAME_CLASS) do
        div(class: PREVIEW_HEADER_CLASS, data: { preview_role: "panel-top" }) do
          div(class: PREVIEW_EMBLEM_CLASS, data: { preview_role: "panel-emblem" }) { @tenant.initial }
          span(class: PREVIEW_NAME_CLASS) { @tenant.name }
        end
        div(class: PREVIEW_AGENDA_CLASS) do
          div(class: PREVIEW_DAY_CLASS, data: { preview_role: "panel-day" }) do
            span(class: PREVIEW_DAY_LABEL_CLASS) { PREVIEW_TODAY_LABEL }
            span(class: PREVIEW_DAY_NUMBER_CLASS) { PREVIEW_DAY_NUMBER }
          end
          div(class: PREVIEW_CARD_CLASS) do
            span(class: PREVIEW_APPOINTMENT_CLASS) { PREVIEW_APPOINTMENT }
            span(class: PREVIEW_STATUS_CLASS, data: { preview_role: "panel-status" }) { PREVIEW_STATUS }
          end
        end
      end
      p(class: PREVIEW_CAPTION_CLASS) { PREVIEW_CAPTION }
    end
  end
end
