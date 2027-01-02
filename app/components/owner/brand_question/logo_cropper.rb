class Components::Owner::BrandQuestion::LogoCropper < Components::Base
  TITLE_ID = "logo-cropper-title".freeze
  PHONE_ONLY_CLASS = "lg:hidden".freeze
  DESKTOP_ONLY_CLASS = "hidden lg:inline".freeze

  DIALOG_CLASS = "m-0 h-dvh max-h-none w-full max-w-none flex-col overflow-y-auto bg-[#0b1117] text-white open:flex " \
    "lg:m-auto lg:h-fit lg:max-h-[calc(100dvh-32px)] lg:w-[400px] lg:rounded-2xl lg:bg-white lg:text-[#0e1a24] lg:shadow-[0_20px_60px_rgba(0,0,0,0.33)] lg:backdrop:bg-[#0e1a24]/50".freeze
  HEADER_CLASS = "flex items-center justify-center px-6 pt-[26px] text-center lg:justify-between lg:pt-5 lg:pb-4 lg:text-left".freeze
  TITLE_CLASS = "text-[18px] leading-[normal] font-extrabold tracking-[-0.01em] lg:text-[16px] lg:tracking-normal".freeze
  SUBTITLE_CLASS = "mt-1.5 text-[14px] leading-[normal] text-[#9baebc] lg:mt-[3px] lg:text-[12px] lg:text-[#5d6e7f]".freeze
  CLOSE_CLASS = "-m-[13px] hidden h-11 w-11 flex-none cursor-pointer place-items-center text-[#5d6e7f] lg:grid".freeze
  CLOSE_ICON_CLASS = "h-[18px] w-[18px]".freeze
  STAGE_AREA_CLASS = "grid flex-1 place-items-center".freeze
  STAGE_CLASS = "relative aspect-square w-full max-w-[max(240px,calc(100dvh-236px))] cursor-grab touch-none overflow-hidden bg-[#18242e] select-none".freeze
  OUTSIDE_CLASS = "pointer-events-none absolute inset-[11%] opacity-[0.28]".freeze
  WINDOW_CLASS = "pointer-events-none absolute inset-[11%] overflow-hidden rounded-[23.4%] shadow-[0_0_0_2px_#fff]".freeze
  IMAGE_CLASS = "absolute max-w-none -translate-x-1/2 -translate-y-1/2".freeze
  ZOOM_ROW_CLASS = "flex items-center gap-1 px-4 pt-4 text-[#9baebc] lg:text-[#5d6e7f]".freeze
  ZOOM_BUTTON_CLASS = "grid h-11 w-11 flex-none cursor-pointer place-items-center".freeze
  ZOOM_ICON_CLASS = "h-5 w-5".freeze
  RANGE_CLASS = "logo-zoom h-11 min-w-0 flex-1 cursor-pointer".freeze
  FOOTER_CLASS = "grid grid-cols-2 gap-2.5 px-6 pt-5 pb-7 lg:flex lg:justify-end lg:py-4".freeze
  ACTION_CLASS = "min-h-[50px] cursor-pointer rounded-xl text-[16px] leading-[normal] font-extrabold lg:min-h-11 lg:px-5 lg:text-[14px]".freeze
  CANCEL_CLASS = "#{ACTION_CLASS} border-[1.5px] border-[#3a4c5a] lg:border-[#cfd9e1]".freeze
  USE_CLASS = "#{ACTION_CLASS} bg-zubio text-on-zubio".freeze

  def view_template
    dialog(class: DIALOG_CLASS, aria_labelledby: TITLE_ID, data: { controller: "logo-crop", "logo-target": "cropper", action: "close->logo-crop#closed turbo:before-cache@document->logo-crop#cancel" }) do
      render_header
      div(class: STAGE_AREA_CLASS) { render_stage }
      render_zoom_bar
      render_footer
    end
  end

  private

  def render_header
    div(class: HEADER_CLASS) do
      div do
        h2(id: TITLE_ID, class: TITLE_CLASS) { copy(:title) }
        p(class: SUBTITLE_CLASS) do
          span(class: PHONE_ONLY_CLASS) { copy(:phone_hint) }
          span(class: DESKTOP_ONLY_CLASS) { copy(:desktop_hint) }
        end
      end
      render_icon_button(:x, :close, "cancel", button_class: CLOSE_CLASS, icon_class: CLOSE_ICON_CLASS)
    end
  end

  def render_stage
    div(class: STAGE_CLASS, tabindex: "0", role: "group", aria_label: copy(:position), data: { "logo-crop-target": "stage", action: stage_actions }) do
      div(class: OUTSIDE_CLASS) { render_image }
      div(class: WINDOW_CLASS, data: { "logo-crop-target": "window" }) { render_image }
    end
  end

  def render_image
    img(alt: "", class: IMAGE_CLASS, data: { "logo-crop-target": "image" })
  end

  def stage_actions
    "keydown->logo-crop#nudge pointerdown->logo-crop#grab pointermove->logo-crop#move pointerup->logo-crop#release pointercancel->logo-crop#release"
  end

  def render_zoom_bar
    div(class: ZOOM_ROW_CLASS) do
      render_icon_button(:minus, :zoom_out, "zoomOut", button_class: ZOOM_BUTTON_CLASS, icon_class: ZOOM_ICON_CLASS)
      input(type: "range", min: "0", max: "100", step: "any", value: "0", class: RANGE_CLASS, aria_label: copy(:zoom),
        data: { "logo-crop-target": "range", action: "input->logo-crop#slide:stop" })
      render_icon_button(:plus, :zoom_in, "zoomIn", button_class: ZOOM_BUTTON_CLASS, icon_class: ZOOM_ICON_CLASS)
    end
  end

  def render_icon_button(icon, label, action, button_class:, icon_class:)
    button(type: "button", class: button_class, aria_label: copy(label), data: { action: "logo-crop##{action}" }) do
      render Components::Icon.new(icon, stroke_width: "2.2", class: icon_class)
    end
  end

  def render_footer
    div(class: FOOTER_CLASS) do
      button(type: "button", class: CANCEL_CLASS, data: { action: "logo-crop#cancel" }) { copy(:cancel) }
      button(type: "button", class: USE_CLASS, data: { action: "logo-crop#use" }) { copy(:use) }
    end
  end

  def copy(key) = I18n.t("owner.brand_question.logo_cropper.#{key}")
end
