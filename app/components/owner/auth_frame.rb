class Components::Owner::AuthFrame < Components::Base
  FRAME_CLASS = "flex min-h-dvh w-full flex-col bg-canvas".freeze
  COLUMN_CLASS = "mx-auto flex w-full max-w-md grow flex-col".freeze
  CONTENT_CLASS = "flex grow flex-col gap-[22px] px-6 pt-14 pb-6".freeze
  CONTENT_PLAIN_CLASS = "flex grow flex-col gap-[22px] px-6 pt-10 pb-6".freeze
  TOPBAR_CLASS = "border-b border-line bg-surface".freeze
  BACK_LINK_CLASS = "mx-auto flex w-full max-w-6xl items-center gap-3 px-5 py-3.5 sm:px-6".freeze
  PLATFORM_BAR_CLASS = "mx-auto flex w-full max-w-6xl px-6 py-2.5".freeze
  PLATFORM_LOCKUP_CLASS = "flex min-h-11 items-center gap-2.5".freeze
  PLATFORM_WORDMARK_CLASS = "text-[16px] leading-[normal] font-extrabold tracking-[-0.01em] text-ink".freeze
  BACK_BUTTON_CLASS = "grid h-11 w-11 flex-none place-items-center rounded-full border border-line bg-surface text-ink".freeze
  BACK_LABEL_CLASS = "text-[16px] leading-[normal] font-extrabold tracking-[-0.01em] text-ink".freeze
  BACK_LABEL = "Voltar para entrar".freeze
  FLASH_CLASS = "grid gap-2".freeze
  BRAND_COLUMN_CLASS = "flex flex-col items-center gap-[14px] text-center".freeze
  COLUMN_PLAIN_CLASS = "flex flex-col".freeze
  MAIL_EMBLEM_CLASS = "grid h-16 w-16 flex-none place-items-center rounded-full bg-surface-3".freeze
  MAIL_ICON_CLASS = "h-[30px] w-[30px] text-(--theme-accent-ink)".freeze
  HEADING_BLOCK_CLASS = "flex flex-col".freeze
  HEADING_GAPS = { brand: "gap-1", platform: "gap-1", mail: "gap-1.5", none: "gap-1.5" }.freeze
  HEADING_CLASS = "text-[24px] leading-[normal] font-extrabold tracking-[-0.02em] text-ink".freeze
  HEADING_PLAIN_CLASS = "text-[26px] leading-[normal] font-extrabold tracking-[-0.02em] text-ink".freeze
  SUBTITLE_CLASS = "text-[14px] leading-[1.5] text-pretty text-ink-muted".freeze
  FOOTER_CLASS = "px-6 pb-7 text-center text-[13px] leading-[1.55] text-ink-muted".freeze
  FOOTER_LINK_CLASS = "font-bold text-ink".freeze
  FOOTER_LEAD = "Não é este estabelecimento? Entre por ".freeze
  FOOTER_LINK = "zubio.com.br".freeze
  FOOTER_TAIL = " e receba no e-mail o link de cada um.".freeze

  def initialize(tenant:, branding:, title:, subtitle: nil, emblem: :brand, back: false, footer: false, platform: false)
    @tenant = tenant
    @branding = branding
    @title = title
    @subtitle = subtitle
    @emblem = emblem
    @back = back
    @footer = footer
    @platform = platform
  end

  def view_template(&block)
    div(class: FRAME_CLASS) do
      render_topbar if @back
      render_platform_topbar if @platform
      div(class: COLUMN_CLASS) do
        div(class: content_class) do
          render Components::FlashBanner.new(container_class: FLASH_CLASS, variant: :card)
          render_brand_column
          yield if block
        end
        render_footer if @footer
      end
    end
  end

  private

  def content_class = @emblem == :none ? CONTENT_PLAIN_CLASS : CONTENT_CLASS

  def brand_column_class = @emblem == :none ? COLUMN_PLAIN_CLASS : BRAND_COLUMN_CLASS

  def heading_class = @emblem == :none ? HEADING_PLAIN_CLASS : HEADING_CLASS

  def render_topbar
    header(class: TOPBAR_CLASS) do
      a(href: new_owner_session_path, class: BACK_LINK_CLASS) do
        span(class: BACK_BUTTON_CLASS) { render Components::Icon.new(:chevron_left, stroke_width: "2.2", class: "h-5 w-5") }
        span(class: BACK_LABEL_CLASS) { BACK_LABEL }
      end
    end
  end

  def render_brand_column
    div(class: brand_column_class) do
      render_emblem
      div(class: "#{HEADING_BLOCK_CLASS} #{HEADING_GAPS.fetch(@emblem)}") do
        h1(class: heading_class) { @title }
        span(class: SUBTITLE_CLASS) { @subtitle } if @subtitle
      end
    end
  end

  def render_emblem
    return if @emblem == :none

    case @emblem
    when :mail
      span(class: MAIL_EMBLEM_CLASS) { render Components::Icon.new(:mail, stroke_width: "2.2", class: MAIL_ICON_CLASS) }
    when :platform
      render Components::Platform::Emblem.new(size: :login)
    else
      render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :login)
    end
  end

  def render_platform_topbar
    header(class: TOPBAR_CLASS) do
      div(class: PLATFORM_BAR_CLASS) do
        a(href: root_path, class: PLATFORM_LOCKUP_CLASS) do
          render Components::Platform::Emblem.new(size: :header)
          span(class: PLATFORM_WORDMARK_CLASS) { "Zubio" }
        end
      end
    end
  end

  def render_footer
    div(class: FOOTER_CLASS) do
      plain FOOTER_LEAD
      a(href: new_login_link_url(host: Tenant::PLATFORM_HOST), class: FOOTER_LINK_CLASS) { FOOTER_LINK }
      plain FOOTER_TAIL
    end
  end
end
