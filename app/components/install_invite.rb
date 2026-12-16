class Components::InstallInvite < Components::Base
  INSTALL_LABEL = "Instalar agora".freeze
  INSTALLED_LABEL = "Já instalei".freeze
  STEP_ONE = [ [ "No menu do Safari, toque em ", false ], [ "Compartilhar", true ] ].freeze
  STEP_TWO = [ [ "Escolha ", false ], [ "Adicionar à Tela de Início", true ],
               [ ". Se não aparecer, toque antes em ", false ], [ "Ver Mais", true ] ].freeze
  STEP_THREE = [ [ "Confirme em ", false ], [ "Adicionar", true ] ].freeze

  OWNER_TITLE = "Tenha sua agenda na tela inicial".freeze
  OWNER_ACTION_HELPER = "Abre direto nos atendimentos do dia.".freeze
  OWNER_DISMISS = "Depois".freeze
  CLIENT_TITLE = "%s na sua tela inicial".freeze
  CLIENT_ACTION_HELPER = "Marque o próximo horário e veja os seus.".freeze
  CLIENT_DISMISS = "Agora não".freeze
  CLIENT_SNOOZE_DAYS = 7

  IDENTITY_CLASS = "flex items-center gap-3.5".freeze
  ICON_CLASS = "h-13 w-13 flex-none rounded-[14px]".freeze
  TEXT_COLUMN_CLASS = "grid flex-grow gap-[3px]".freeze
  ACTIONS_CLASS = "flex gap-2.5".freeze
  STEPS_CLASS = "grid gap-2.5".freeze
  INSTALL_ICON_CLASS = "h-4.5 w-4.5".freeze

  CARD_CLASS = {
    "owner" => "grid gap-3.5 rounded-2xl border border-line bg-surface p-5",
    "client" => "grid gap-3.5 rounded-2xl bg-(--theme-card) p-5"
  }.freeze
  INITIAL_CLASS = {
    "owner" => "grid place-items-center bg-brand-600 text-[22px] leading-[normal] font-extrabold text-on-brand",
    "client" => "grid place-items-center bg-(--theme-accent) text-[22px] leading-[normal] font-extrabold text-(--theme-on-accent)"
  }.freeze
  TITLE_CLASS = {
    "owner" => "text-base leading-[normal] font-extrabold tracking-[-0.01em] text-ink",
    "client" => "text-base leading-[normal] font-extrabold tracking-[-0.01em] text-(--theme-on-card)"
  }.freeze
  HELPER_CLASS = {
    "owner" => "text-[13px] leading-[normal] text-ink-muted",
    "client" => "text-[13px] leading-[normal] text-(--theme-on-card-muted)"
  }.freeze
  INSTALL_CLASS = {
    "owner" => "flex min-h-11 flex-grow items-center justify-center gap-2 rounded-[10px] bg-brand-600 text-sm leading-[normal] font-bold text-on-brand",
    "client" => "flex min-h-11 flex-grow items-center justify-center gap-2 rounded-[10px] bg-(--theme-accent) text-sm leading-[normal] font-bold text-(--theme-on-accent)"
  }.freeze
  DISMISS_CLASS = {
    "owner" => "inline-flex min-h-11 flex-none items-center rounded-[10px] border border-line bg-surface px-4 text-sm leading-[normal] font-bold text-ink-muted",
    "client" => "inline-flex min-h-11 flex-none items-center rounded-[10px] border border-(--theme-ghost) px-4 text-sm leading-[normal] font-bold text-(--theme-on-card-muted)"
  }.freeze
  STEP_ROW_CLASS = {
    "owner" => "flex items-center gap-3 rounded-[10px] border border-line bg-surface-2 px-3.5 py-3",
    "client" => "flex items-center gap-3 rounded-[10px] bg-(--theme-card-chip) px-3.5 py-3"
  }.freeze
  STEP_NUMBER_CLASS = {
    "owner" => "grid h-6 w-6 flex-none place-items-center rounded-full bg-brand-600 text-xs leading-[normal] font-extrabold text-on-brand",
    "client" => "grid h-6 w-6 flex-none place-items-center rounded-full bg-(--theme-accent) text-xs leading-[normal] font-extrabold text-(--theme-on-accent)"
  }.freeze
  STEP_TEXT_CLASS = {
    "owner" => "flex-grow text-[14px] leading-[normal] text-ink",
    "client" => "flex-grow text-[14px] leading-[normal] text-(--theme-on-card)"
  }.freeze
  STEP_ICON_CLASS = {
    "owner" => "h-5 w-5 flex-none text-ink",
    "client" => "h-5 w-5 flex-none text-(--theme-on-card)"
  }.freeze
  INSTALLED_CLASS = {
    "owner" => "inline-flex min-h-[46px] flex-1 items-center justify-center rounded-xl border border-line px-4 text-sm leading-[normal] font-extrabold text-ink",
    "client" => "inline-flex min-h-[46px] flex-1 items-center justify-center rounded-xl border border-(--theme-ghost) px-4 text-sm leading-[normal] font-extrabold text-(--theme-on-card)"
  }.freeze
  INSTRUCTIONS_DISMISS_CLASS = {
    "owner" => "inline-flex min-h-[46px] flex-1 items-center justify-center rounded-xl px-4 text-sm leading-[normal] font-extrabold text-ink-muted",
    "client" => "inline-flex min-h-[46px] flex-1 items-center justify-center rounded-xl px-4 text-sm leading-[normal] font-extrabold text-(--theme-on-card-muted)"
  }.freeze

  def self.for_owner(name:, icon:, initial:, require_visit: false, mark_visit: false)
    new(name: name, icon: icon, initial: initial,
        title: OWNER_TITLE, action_helper: OWNER_ACTION_HELPER, dismiss_label: OWNER_DISMISS, audience: "owner",
        require_visit: require_visit, mark_visit: mark_visit)
  end

  def self.for_client(name:, icon:, initial:, require_visit: false, mark_visit: false, standalone_path: nil)
    new(name: name, icon: icon, initial: initial,
        title: Kernel.format(CLIENT_TITLE, name), action_helper: CLIENT_ACTION_HELPER, dismiss_label: CLIENT_DISMISS,
        audience: "client", snooze_days: CLIENT_SNOOZE_DAYS,
        require_visit: require_visit, mark_visit: mark_visit, standalone_path: standalone_path)
  end

  def initialize(name:, icon:, initial:, title:, action_helper:, dismiss_label:, audience:, snooze_days: 0, require_visit: false, mark_visit: false, standalone_path: nil)
    @name = name
    @icon = icon
    @initial = initial
    @title = title
    @action_helper = action_helper
    @dismiss_label = dismiss_label
    @audience = audience
    @snooze_days = snooze_days
    @require_visit = require_visit
    @mark_visit = mark_visit
    @standalone_path = standalone_path
  end

  def view_template
    div(data: { controller: "pwa-install",
                 pwa_install_audience_value: @audience,
                 pwa_install_snooze_days_value: @snooze_days,
                 pwa_install_require_visit_value: @require_visit,
                 pwa_install_mark_visit_value: @mark_visit,
                 pwa_install_standalone_path_value: @standalone_path }.compact,
        hidden: true) do
      render_action_card
      render_instructions_card
    end
  end

  private

  def tone(key) = key.fetch(@audience)

  def render_action_card
    div(class: tone(CARD_CLASS), data: { pwa_install_target: "action" }, hidden: true) do
      render_identity(@action_helper)
      div(class: ACTIONS_CLASS) do
        button(type: "button", class: tone(INSTALL_CLASS), data: { action: "pwa-install#install" }) do
          render_download_icon
          plain INSTALL_LABEL
        end
        button(type: "button", class: tone(DISMISS_CLASS), data: { action: "pwa-install#dismiss" }) { @dismiss_label }
      end
    end
  end

  def render_instructions_card
    div(class: tone(CARD_CLASS), data: { pwa_install_target: "instructions" }, hidden: true) do
      render_identity(@action_helper)
      div(class: STEPS_CLASS) do
        render_step(1, STEP_ONE) { render_share_icon }
        render_step(2, STEP_TWO) { render_plus_square_icon }
        render_step(3, STEP_THREE) { render_check_icon }
      end
      div(class: ACTIONS_CLASS) do
        button(type: "button", class: tone(INSTALLED_CLASS), data: { action: "pwa-install#dismiss", pwa_install_forever_param: true }) { INSTALLED_LABEL }
        button(type: "button", class: tone(INSTRUCTIONS_DISMISS_CLASS), data: { action: "pwa-install#dismiss" }) { @dismiss_label }
      end
    end
  end

  def render_identity(helper)
    div(class: IDENTITY_CLASS) do
      render_icon
      div(class: TEXT_COLUMN_CLASS) do
        p(class: tone(TITLE_CLASS)) { @title }
        p(class: tone(HELPER_CLASS)) { helper }
      end
    end
  end

  def render_icon
    if @icon
      src = @icon.is_a?(String) ? @icon : rails_storage_proxy_path(@icon)
      img(src: src, alt: @name, class: "#{ICON_CLASS} object-cover")
    else
      span(class: "#{ICON_CLASS} #{tone(INITIAL_CLASS)}", data: { brand_initial: true }) { @initial }
    end
  end

  def render_step(number, segments)
    div(class: tone(STEP_ROW_CLASS)) do
      span(class: tone(STEP_NUMBER_CLASS)) { number.to_s }
      span(class: tone(STEP_TEXT_CLASS)) do
        segments.each { |text, strong_text| strong_text ? strong { text } : plain(text) }
      end
      yield
    end
  end

  def render_download_icon
    render Components::Icon.new(:arrow_down_to_line, class: INSTALL_ICON_CLASS)
  end

  def render_share_icon
    render Components::Icon.new(:share, class: tone(STEP_ICON_CLASS))
  end

  def render_plus_square_icon
    render Components::Icon.new(:square_plus, class: tone(STEP_ICON_CLASS))
  end

  def render_check_icon
    render Components::Icon.new(:check, class: tone(STEP_ICON_CLASS))
  end
end
