class Components::Owner::PasswordField < Components::Base
  include Components::Owner::AuthStyles

  BOX_CLASS = "flex min-h-[52px] items-center gap-2 rounded-[10px] border-2 border-(--theme-accent) has-[[aria-invalid='true']]:border-danger bg-surface pl-3.5 pr-1.5".freeze
  CONTROL_CLASS = "w-full self-stretch border-0 bg-transparent p-0 text-[18px] leading-[normal] tracking-[0.2em] text-ink focus:outline-none".freeze
  TOGGLE_CLASS = "flex min-h-11 flex-none cursor-pointer border-0 bg-transparent text-[13px] leading-[normal] font-bold text-(--theme-accent-ink)".freeze
  TOGGLE_LABEL_CLASS = "flex items-center px-2.5".freeze
  HINT_CLASS = "text-[12px] leading-[normal] text-ink-muted".freeze

  def initialize(label:, name: "password", minlength: nil, hint: nil, errors: [])
    @label = label
    @name = name
    @minlength = minlength
    @hint = hint
    @errors = errors
  end

  def view_template
    div(class: FIELD_CLASS) do
      label(for: "password", class: LABEL_CLASS) { @label }
      div(class: BOX_CLASS, data: { controller: "password-visibility" }) do
        input(type: "password", name: @name, id: "password", required: true, minlength: @minlength,
          aria_invalid: ("true" if @errors.any?), aria_describedby: ("password_error" if @errors.any?),
          class: CONTROL_CLASS, data: { "password-visibility-target": "input" })
        button(type: "button", class: TOGGLE_CLASS, hidden: true,
          data: { "password-visibility-target": "toggle", action: "password-visibility#toggle" }) do
          span(class: TOGGLE_LABEL_CLASS, data: { "password-visibility-target": "hidden" }) { "Mostrar" }
          span(class: TOGGLE_LABEL_CLASS, data: { "password-visibility-target": "shown" }, hidden: true) { "Ocultar" }
        end
      end
      p(class: HINT_CLASS) { @hint } if @hint
      render Components::Form::Errors.new(messages: @errors, id: "password_error", stacked: true) if @errors.any?
    end
  end
end
