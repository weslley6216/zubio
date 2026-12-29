class Components::Owner::BrandQuestion::ColorScreen < Components::Base
  include Components::Form::Styles

  TITLE_PREFIX = "Personalizar o ".freeze
  USE_COLOR_LABEL = "Usar esta cor".freeze

  ROOT_CLASS = "flex flex-col gap-3.5".freeze
  TITLE_CLASS = "text-[26px] leading-[1.2] font-extrabold tracking-tight text-balance text-ink journey:hidden".freeze
  CARD_CLASS = "flex flex-col gap-3 rounded-2xl border border-line bg-surface p-4".freeze
  BUTTON_BAR_CLASS = "journey:hidden".freeze
  USE_COLOR_BUTTON_CLASS = "min-h-12.5 w-full rounded-xl bg-zubio text-[16px] leading-[normal] font-extrabold text-on-zubio".freeze

  def initialize(attribute:, label:, role:, background:, board:, resolved:)
    @attribute = attribute
    @label = label
    @role = role
    @background = background
    @board = board
    @resolved = resolved
  end

  def view_template
    div(hidden: true, class: ROOT_CLASS, data: { color_screen: @attribute.to_s }) do
      h1(class: TITLE_CLASS) { "#{TITLE_PREFIX}#{@label.downcase}" }
      div(class: CARD_CLASS) do
        render Components::Form::ColorCustomizer.new(attribute: @attribute, role: @role, background: @background, board: @board, resolved: @resolved)
      end
      div(class: BUTTON_BAR_CLASS) do
        button(type: "button", class: USE_COLOR_BUTTON_CLASS, data: { action: "click->color-swatch#confirmCustomizer" }) { USE_COLOR_LABEL }
      end
    end
  end
end
