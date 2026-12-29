class Components::Owner::Onboarding::TopBar < Components::Base
  BRAND_LABEL = "Zubio".freeze
  LOGOUT_LABEL = "Salvar e continuar depois".freeze

  ROOT_CLASS = "hidden lg:flex lg:h-18 lg:flex-none lg:items-center lg:gap-2.5 lg:border-b lg:border-line lg:bg-surface lg:px-10".freeze
  BRAND_CLASS = "flex w-75 items-center gap-2.5".freeze
  BRAND_LABEL_CLASS = "text-[17px] leading-[normal] font-extrabold text-ink".freeze
  CENTER_CLASS = "flex flex-grow justify-center".freeze
  LOGOUT_WRAP_CLASS = "flex w-75 justify-end".freeze
  LOGOUT_CLASS = "flex min-h-11 items-center text-[14px] leading-[normal] font-bold text-ink-muted".freeze

  def initialize(logout: true)
    @logout = logout
  end

  def view_template(&center)
    div(class: ROOT_CLASS, data: { desktop_top_bar: true }) do
      div(class: BRAND_CLASS) do
        render Components::Platform::Emblem.new(size: :top_bar)
        span(class: BRAND_LABEL_CLASS) { BRAND_LABEL }
      end
      div(class: CENTER_CLASS, &center)
      render_logout if @logout
    end
  end

  private

  def render_logout
    div(class: LOGOUT_WRAP_CLASS) do
      a(href: owner_session_path, class: LOGOUT_CLASS, data: { turbo: true, turbo_method: :delete }) { LOGOUT_LABEL }
    end
  end
end
