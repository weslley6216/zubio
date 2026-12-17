class Components::Platform::Emblem < Components::Base
  BASE_CLASS = "grid place-items-center font-extrabold".freeze

  SIZES = {
    header: "h-8 w-8 rounded-lg bg-brand-accent text-on-brand-accent",
    onboarding: "h-13 w-13 rounded-2xl bg-zubio text-2xl text-on-zubio"
  }.freeze

  def initialize(size:)
    @size = size
  end

  def view_template
    span(class: "#{BASE_CLASS} #{SIZES.fetch(@size)}") { "z" }
  end
end
