class Components::Form::Errors < Components::Base
  CLASS = "mt-1 text-sm text-danger".freeze

  def initialize(messages:, class_name: CLASS)
    @messages = messages
    @class_name = class_name
  end

  def view_template
    return if @messages.empty?

    p(class: @class_name) { @messages.join(", ") }
  end
end
