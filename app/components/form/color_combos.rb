class Components::Form::ColorCombos < Components::Base
  include Phlex::Rails::Helpers::TurboFrameTag
  include Components::Form::Styles

  FRAME_ID = "color-combos".freeze
  FIELD_NAME = "combo".freeze
  ROW_CLASS = "flex items-center gap-1.5 -mx-[5px] journey:mx-0 journey:gap-3".freeze
  LABEL_CLASS = "flex flex-1".freeze
  WRAPPER_CLASS = "flex-1 rounded-[14px] border-[2.5px] border-transparent p-[3px] peer-checked:border-ink".freeze
  CARD_CLASS = "flex h-26 flex-col gap-2 rounded-[10px] border border-[#0e1a2420] p-2.5 journey:h-33".freeze
  CHIP_CLASS = "flex-1 rounded-[7px]".freeze
  ACCENT_CLASS = "h-6 rounded-[7px] journey:h-7.5".freeze

  def initialize(combos:)
    @combos = combos
  end

  def view_template
    turbo_frame_tag(FRAME_ID, class: "contents") do
      link(rel: "stylesheet", href: swatch_stylesheet_path(colors: Branding::SwatchSheet.param(colors)))
      div(class: ROW_CLASS) { @combos.each_with_index { |combo, index| render_combo(combo, checked: index.zero?) } }
    end
  end

  private

  def colors = @combos.flat_map { |combo| [ combo.background, combo.accent, combo.card ] }

  def render_combo(combo, checked:)
    label(class: LABEL_CLASS, data: { row_option: true }) do
      input(type: "radio", name: FIELD_NAME, checked: checked, class: "peer sr-only", aria_label: combo.background,
        data: { background: combo.background, accent: combo.accent })
      div(class: WRAPPER_CLASS) do
        div(class: CARD_CLASS, data: { swatch: combo.background }) do
          div(class: CHIP_CLASS, data: { swatch: combo.card })
          div(class: ACCENT_CLASS, data: { swatch: combo.accent })
        end
      end
    end
  end
end
