class Components::ColorChip < Components::Base
  FILLS = {
    accent_hex: "bg-(--theme-page-accent) text-(--theme-page-accent)",
    background_hex: "bg-(--theme-bg) text-(--theme-bg)",
    panel_color: "bg-(--panel) text-(--panel)"
  }.freeze
  SIZES = {
    small: "h-4 w-4 rounded",
    large: "h-7 w-7 rounded-lg shadow-[inset_0_0_0_1px_rgba(14,26,36,0.12)]",
    row: "h-8 w-8 rounded-[10px]"
  }.freeze

  def initialize(attribute:, size:, data: nil, hidden: false)
    @attribute = attribute
    @size = size
    @data = data
    @hidden = hidden
  end

  def view_template
    span(class: "flex-none #{SIZES.fetch(@size)} #{FILLS.fetch(@attribute)}", data: @data, hidden: @hidden)
  end
end
