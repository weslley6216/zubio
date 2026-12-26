class Components::Owner::AuthFrame < Components::Base
  FRAME_CLASS = "mx-auto flex min-h-dvh w-full max-w-md flex-col bg-canvas".freeze
  CONTENT_CLASS = "flex grow flex-col gap-[22px] px-6 pt-14 pb-6".freeze
  TOPBAR_CLASS = "flex items-center gap-3 border-b border-line bg-surface px-5 py-3.5".freeze
  PLATFORM_TOPBAR_CLASS = "flex items-center gap-2.5 border-b border-line bg-surface px-6 py-4".freeze
  PLATFORM_WORDMARK_CLASS = "text-[16px] leading-[normal] font-extrabold tracking-[-0.01em] text-ink".freeze
  BACK_BUTTON_CLASS = "grid h-11 w-11 flex-none place-items-center rounded-full border border-line bg-surface text-ink".freeze
  BACK_LABEL_CLASS = "text-[16px] leading-[normal] font-extrabold tracking-[-0.01em] text-ink".freeze
  BACK_LABEL = "Voltar para entrar".freeze
  FLASH_CLASS = "grid gap-2".freeze
  BRAND_COLUMN_CLASS = "flex flex-col items-center gap-[14px] text-center".freeze
  MAIL_EMBLEM_CLASS = "grid h-16 w-16 flex-none place-items-center rounded-full bg-surface-3".freeze
  MAIL_ICON_CLASS = "h-[30px] w-[30px] text-(--theme-accent-ink)".freeze
  HEADING_BLOCK_CLASS = "flex flex-col".freeze
  HEADING_GAPS = { brand: "gap-1", platform: "gap-1", mail: "gap-1.5" }.freeze
  HEADING_CLASS = "text-[24px] leading-[normal] font-extrabold tracking-[-0.02em] text-ink".freeze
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
      div(class: CONTENT_CLASS) do
        render Components::FlashBanner.new(container_class: FLASH_CLASS, variant: :card)
        render_brand_column
        yield if block
      end
      render_footer if @footer
    end
  end

  private

  def render_topbar
    a(href: new_owner_session_path, class: TOPBAR_CLASS) do
      span(class: BACK_BUTTON_CLASS) { render Components::Icon.new(:chevron_left, stroke_width: "2.2", class: "h-5 w-5") }
      span(class: BACK_LABEL_CLASS) { BACK_LABEL }
    end
  end

  def render_brand_column
    div(class: BRAND_COLUMN_CLASS) do
      render_emblem
      div(class: "#{HEADING_BLOCK_CLASS} #{HEADING_GAPS.fetch(@emblem)}") do
        h1(class: HEADING_CLASS) { @title }
        span(class: SUBTITLE_CLASS) { @subtitle } if @subtitle
      end
    end
  end

  def render_emblem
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
    div(class: PLATFORM_TOPBAR_CLASS) do
      render Components::Platform::Emblem.new(size: :header)
      span(class: PLATFORM_WORDMARK_CLASS) { "Zubio" }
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
