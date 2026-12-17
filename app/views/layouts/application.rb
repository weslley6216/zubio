class Views::Layouts::Application < Views::Base
  include Phlex::Rails::Layout
  include Phlex::Rails::Helpers::ContentSecurityPolicyNonce
  include Phlex::Rails::Helpers::TurboRefreshMethodTag
  include Phlex::Rails::Helpers::TurboRefreshScrollTag

  THEME_BOOTSTRAP = <<~JS.freeze
    try {
      var theme = localStorage.getItem("theme");
      if (theme === "dark" || theme === "light") document.documentElement.dataset.theme = theme;
    } catch (error) {}
  JS

  SURFACE_CLASS = "bg-canvas text-ink [color-scheme:light_dark]".freeze
  FLASH_CLASS = "mx-auto grid w-full max-w-6xl gap-2 px-6 pt-4".freeze
  BODY_CLASS = "min-h-dvh font-sans max-lg:[&:has([data-owner-menu][open])>:not(header)]:pointer-events-none max-lg:[&:has([data-owner-menu][open])>:not(header)]:opacity-45".freeze

  def initialize(title:, branding:, page_stylesheet: nil, view_transition: false, social: nil, flash_in_content: false, page_refresh: nil, panel: false)
    @title = title
    @branding = branding
    @page_stylesheet = page_stylesheet
    @view_transition = view_transition
    @social = social
    @flash_in_content = flash_in_content
    @page_refresh = page_refresh
    @panel = panel
  end

  def view_template(&block)
    doctype
    html(lang: "pt-BR", class: SURFACE_CLASS) do
      head { render_head }
      body(class: BODY_CLASS, data: (@panel ? { panel: true } : {})) do
        render Components::FlashBanner.new(container_class: FLASH_CLASS) unless @flash_in_content
        yield if block
      end
    end
  end

  private

  def render_head
    meta(charset: "utf-8")
    meta(name: "viewport", content: "width=device-width, initial-scale=1")
    meta(name: "view-transition", content: "same-origin") if @view_transition
    render_page_refresh if @page_refresh
    render_theme_bootstrap
    title { @title }
    render @social if @social
    csrf_meta_tags
    csp_meta_tag
    render_theme_color_meta
    meta(name: "apple-mobile-web-app-capable", content: "yes")
    meta(name: "mobile-web-app-capable", content: "yes")
    render_icon_links
    render_startup_images
    meta(name: "apple-mobile-web-app-title", content: "Agenda") if @panel
    link(rel: "manifest", href: @panel ? owner_pwa_manifest_path : pwa_manifest_path)
    stylesheet_link_tag(:app, "data-turbo-track": "reload")
    link(rel: "stylesheet", href: branding_stylesheet_path(v: @branding.stylesheet_digest), data: { turbo_track: "dynamic" })
    link(rel: "stylesheet", href: @page_stylesheet, data: { turbo_track: "dynamic" }) if @page_stylesheet
    javascript_importmap_tags
  end

  def render_icon_links
    return render_owner_icon_links if @panel

    icon = @branding.apple_touch_icon
    return render_platform_icon_links unless icon

    href = rails_storage_proxy_path(icon)
    link(rel: "icon", href: href, type: "image/jpeg")
    link(rel: "apple-touch-icon", href: href)
  end

  def render_owner_icon_links
    return render_platform_icon_links unless @branding.has_owner_badge?

    digest = @branding.owner_icon_digest
    link(rel: "icon", href: owner_app_icon_path(size: 192, purpose: "any", v: digest), type: "image/png")
    link(rel: "apple-touch-icon", href: owner_app_icon_path(size: Branding::OWNER_APPLE_TOUCH_SIZE, purpose: "apple", v: digest))
  end

  def render_platform_icon_links
    link(rel: "icon", href: "/icon.png", type: "image/png")
    link(rel: "icon", href: "/icon.svg", type: "image/svg+xml")
    link(rel: "apple-touch-icon", href: "/icon.png")
  end

  def render_startup_images
    @panel ? render_owner_startup_image_links : render_startup_image_links
  end

  def render_startup_image_links
    Branding::STARTUP_IMAGE_DEVICES.each do |device|
      link(rel: "apple-touch-startup-image", media: startup_media(device),
           href: startup_image_path(w: device[:width], h: device[:height], r: device[:ratio], v: @branding.startup_image_digest))
    end
  end

  def render_owner_startup_image_links
    Branding::STARTUP_IMAGE_DEVICES.each do |device|
      %w[light dark].each do |scheme|
        link(rel: "apple-touch-startup-image", media: startup_media(device, scheme: scheme),
             href: owner_startup_image_path(w: device[:width], h: device[:height], r: device[:ratio], scheme: scheme, v: @branding.startup_image_digest))
      end
    end
  end

  def startup_media(device, scheme: nil)
    parts = [ "screen", "(device-width: #{device[:width]}px)", "(device-height: #{device[:height]}px)",
              "(-webkit-device-pixel-ratio: #{device[:ratio]})", "(orientation: portrait)" ]
    parts << "(prefers-color-scheme: #{scheme})" if scheme
    parts.join(" and ")
  end

  def render_theme_color_meta
    return meta(name: "theme-color", content: @branding.brand_600) unless @panel

    colors = @branding.panel_theme_colors
    meta(name: "theme-color", content: colors.fetch(:light), media: "(prefers-color-scheme: light)")
    meta(name: "theme-color", content: colors.fetch(:dark), media: "(prefers-color-scheme: dark)")
  end

  def render_theme_bootstrap
    script(nonce: content_security_policy_nonce) { raw safe(THEME_BOOTSTRAP) }
  end

  def render_page_refresh
    turbo_refresh_method_tag(@page_refresh)
    turbo_refresh_scroll_tag(:preserve)
  end
end
