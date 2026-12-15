module ZoomSafeFields
  FIELD_SELECTOR = "input:not([type=hidden]):not([type=checkbox]):not([type=radio]):not([type=submit]):not([type=button]):not([type=file]):not([type=range]):not([type=color]), select, textarea".freeze
end

RSpec::Matchers.define :keep_fields_zoom_safe do
  match do |session|
    @undersized = session.evaluate_script(<<~JS)
      Array.from(document.querySelectorAll(#{ZoomSafeFields::FIELD_SELECTOR.to_json}))
        .map(function(field) { return [field.name || field.id || field.type, parseFloat(getComputedStyle(field).fontSize)]; })
        .filter(function(measured) { return measured[1] < 16; });
    JS
    @undersized.empty?
  end

  failure_message do
    "expected every field to compute at least 16px, but these zoom on iOS: " +
      @undersized.map { |name, size| "#{name} (#{size}px)" }.join(", ")
  end

  failure_message_when_negated do
    "expected a field below 16px, but every field computes 16px or more"
  end
end

RSpec.configure do |config|
  config.include ZoomSafeFields, type: :system
end
