class PwaController < ApplicationController
  skip_forgery_protection only: :service_worker

  BACKGROUND_COLOR = "#ffffff".freeze
  CACHE_WINDOW = 365.days
  DEFAULT_ICONS = [
    { src: "/icon.png", sizes: "512x512", type: "image/png", purpose: "any" },
    { src: "/icon.png", sizes: "512x512", type: "image/png", purpose: "maskable" }
  ].freeze
  OWNER_ICON_VARIANTS = (Branding::OWNER_ICON_SIZES + [ [ Branding::OWNER_APPLE_TOUCH_SIZE, "apple" ] ]).freeze

  def manifest
    tenant = ActsAsTenant.current_tenant
    branding = tenant.branding_or_default

    render json: tenant.manifest_identity.merge(
      theme_color: branding.brand_600,
      background_color: BACKGROUND_COLOR,
      icons: icons_for(branding)
    ), content_type: "application/manifest+json"
  end

  def owner_manifest
    tenant = ActsAsTenant.current_tenant
    branding = tenant.branding_or_default

    render json: tenant.manifest_identity(audience: :owner).merge(
      theme_color: branding.panel_scale.hex,
      background_color: BACKGROUND_COLOR,
      icons: owner_icons_for(branding)
    ), content_type: "application/manifest+json"
  end

  def owner_icon
    size = params[:size].to_i
    purpose = params[:purpose].to_s
    return head :not_found unless OWNER_ICON_VARIANTS.include?([ size, purpose ])

    branding = ActsAsTenant.current_tenant.branding_or_default
    icon = Rails.cache.fetch("#{cache_key_prefix}/owner-icon/#{size}/#{purpose}") { branding.owner_app_icon(size: size, purpose: purpose) }
    return head :not_found if icon.nil?

    apply_cache_policy(branding.owner_icon_digest)
    send_data icon[:data], type: icon[:content_type], disposition: "inline"
  end

  def service_worker
    render template: "pwa/service-worker", layout: false
  end

  private

  def icons_for(branding)
    variants = branding.icon_variants
    return DEFAULT_ICONS if variants.empty?

    variants.map do |icon|
      {
        src: rails_storage_proxy_path(icon[:variant]),
        sizes: icon[:sizes],
        type: "image/png",
        purpose: icon[:purpose]
      }
    end
  end

  def owner_icons_for(branding)
    return DEFAULT_ICONS unless branding.has_owner_badge?

    Branding::OWNER_ICON_SIZES.map do |size, purpose|
      {
        src: owner_app_icon_path(size: size, purpose: purpose, v: branding.owner_icon_digest),
        sizes: "#{size}x#{size}",
        type: "image/png",
        purpose: purpose
      }
    end
  end

  def apply_cache_policy(digest)
    return expires_now unless params[:v] == digest

    expires_in(CACHE_WINDOW, public: true)
  end
end
