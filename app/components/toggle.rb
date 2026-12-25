class Components::Toggle < Components::Base
  TRACK_CLASS = "relative inline-flex flex-none cursor-pointer rounded-full p-[3px] has-checked:bg-(--theme-accent) before:absolute before:-inset-[9px] before:content-['']".freeze
  THUMB_CLASS = "rounded-full bg-white transition-transform".freeze
  SIZES = {
    regular: { track: "h-8 w-[52px] items-start bg-line", thumb: "h-5 w-5 shadow-[0_1px_2px_rgba(14,26,36,0.2)] peer-checked:translate-x-[26px]" },
    large: { track: "h-[30px] w-[50px] items-center bg-line-strong", thumb: "h-6 w-6 peer-checked:translate-x-5" }
  }.freeze

  def initialize(name: nil, value: "1", checked: false, id: nil, size: :regular, data: {})
    @name = name
    @value = value
    @checked = checked
    @id = id
    @size = SIZES.fetch(size)
    @data = data
  end

  def view_template
    label(class: "#{TRACK_CLASS} #{@size.fetch(:track)}") do
      input(type: "checkbox", class: "peer sr-only", name: @name, value: @value, checked: @checked, id: @id, data: @data)
      span(class: "#{THUMB_CLASS} #{@size.fetch(:thumb)}")
    end
  end
end
