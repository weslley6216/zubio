class Components::Owner::ServiceSelect < Components::Base
  WRAPPER_CLASS = "relative".freeze
  SELECT_CLASS = "min-h-[52px] w-full appearance-none rounded-[10px] border border-line-strong bg-surface px-3.5 pr-10 text-base font-bold text-ink".freeze
  CHEVRON_CLASS = "pointer-events-none absolute right-3.5 top-1/2 h-[18px] w-[18px] -translate-y-1/2 text-ink-subtle".freeze

  def initialize(services:, selected:)
    @services = services
    @selected = selected
  end

  def view_template
    div(class: WRAPPER_CLASS) do
      select(name: "service_id", class: SELECT_CLASS, data: { service_selector_target: "select", action: "change->service-selector#reload" }) do
        @services.each { |service| option(value: service.id, selected: service == @selected) { option_label(service) } }
      end
      render Components::Icon.new(:chevron_down, class: CHEVRON_CLASS)
    end
  end

  private

  def option_label(service) = "#{service.name} · #{::Service::Duration.minutes_label(service.duration_minutes)}"
end
