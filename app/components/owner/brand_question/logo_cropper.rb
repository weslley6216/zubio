class Components::Owner::BrandQuestion::LogoCropper < Components::Base
  TITLE = "Enquadrar logo".freeze
  MOBILE_HINT = "Arraste e use dois dedos para ajustar".freeze
  DESKTOP_HINT = "Arraste para posicionar e use o zoom para ajustar".freeze
  CANCEL_LABEL = "Cancelar".freeze
  USE_LABEL = "Usar logo".freeze

  MOBILE_ONLY_CLASS = Components::Owner::BrandQuestion::Logo::MOBILE_ONLY_CLASS
  DESKTOP_ONLY_CLASS = Components::Owner::BrandQuestion::Logo::DESKTOP_ONLY_CLASS

  ROOT_CLASS = "fixed inset-0 z-40 journey:grid journey:place-items-center journey:bg-black/60 journey:p-6".freeze
  CARD_CLASS = "flex h-full w-full flex-col overflow-hidden bg-[#0b1117] text-white journey:h-[800px] journey:max-h-[90vh] journey:w-[390px] journey:rounded-[20px]".freeze
  HEADER_CLASS = "px-6 pt-[26px]".freeze
  TITLE_CLASS = "text-[18px] font-extrabold tracking-[-0.01em]".freeze
  SUBTITLE_CLASS = "mt-1.5 text-[14px] text-[#9baebc]".freeze
  STAGE_CLASS = "relative mt-4 h-[390px] w-full overflow-hidden bg-[#18242e]".freeze
  WINDOW_CLASS = "pointer-events-none absolute inset-[43px] overflow-hidden rounded-[71px] shadow-[0_0_0_2px_#fff]".freeze
  IMAGE_CLASS = "absolute top-1/2 left-1/2 max-w-none -translate-x-1/2 -translate-y-1/2".freeze
  ZOOM_ROW_CLASS = "flex items-center gap-2 px-4 pt-4 text-[#9baebc]".freeze
  ZOOM_BUTTON_CLASS = "grid h-11 w-11 flex-none place-items-center".freeze
  ZOOM_ICON_CLASS = "h-5 w-5".freeze
  RANGE_CLASS = "relative h-1 flex-1 rounded-[9px] bg-[#2a3a47]".freeze
  KNOB_CLASS = "absolute top-1/2 h-6 w-6 -translate-y-1/2 rounded-full bg-white shadow-[0_1px_5px_rgba(0,0,0,0.4)]".freeze
  FOOTER_CLASS = "mt-auto grid grid-cols-2 gap-2.5 px-6 pt-5 pb-7".freeze
  CANCEL_CLASS = "min-h-[50px] rounded-xl border-[1.5px] border-[#3a4c5a] text-[16px] font-extrabold text-white".freeze
  USE_CLASS = "min-h-[50px] rounded-xl bg-[#4F46E5] text-[16px] font-extrabold text-white".freeze

  def initialize(hint:)
    @hint = hint
  end

  def view_template
    div(hidden: true, data: { controller: "logo-crop" }, class: ROOT_CLASS) do
      div(class: CARD_CLASS) do
        render_header
        render_stage
        render_zoom_bar
        render_footer
      end
    end
  end

  private

  def render_header
    div(class: HEADER_CLASS) do
      h2(class: TITLE_CLASS) { TITLE }
      p(class: SUBTITLE_CLASS) do
        span(class: MOBILE_ONLY_CLASS) { MOBILE_HINT }
        span(class: DESKTOP_ONLY_CLASS) { DESKTOP_HINT }
      end
    end
  end

  def render_stage
    div(class: STAGE_CLASS, data: { action: "pointerdown->logo-crop#pan" }) do
      img(src: "", alt: @hint, class: IMAGE_CLASS, data: { "logo-crop-target": "image" })
      div(class: WINDOW_CLASS, data: { "logo-crop-target": "window" })
    end
  end

  def render_zoom_bar
    div(class: ZOOM_ROW_CLASS) do
      button(type: "button", class: ZOOM_BUTTON_CLASS, data: { action: "logo-crop#zoomOut" }) do
        render Components::Icon.new(:minus, stroke_width: "2.2", class: ZOOM_ICON_CLASS)
      end
      div(class: RANGE_CLASS, data: { "logo-crop-target": "range", action: "pointerdown->logo-crop#scrub" }) do
        div(class: KNOB_CLASS, data: { "logo-crop-target": "knob" })
      end
      button(type: "button", class: ZOOM_BUTTON_CLASS, data: { action: "logo-crop#zoomIn" }) do
        render Components::Icon.new(:plus, stroke_width: "2.2", class: ZOOM_ICON_CLASS)
      end
    end
  end

  def render_footer
    div(class: FOOTER_CLASS) do
      button(type: "button", class: CANCEL_CLASS, data: { action: "logo-crop#cancel" }) { CANCEL_LABEL }
      button(type: "button", class: USE_CLASS, data: { action: "logo-crop#use" }) { USE_LABEL }
    end
  end
end
