class Branding
  class PrecomputeVariantsJob < ApplicationJob
    def perform(tenant_id)
      tenant = Tenant.find(tenant_id)

      ActsAsTenant.with_tenant(tenant) do
        branding = tenant.branding
        branding&.icon_variants&.each { |entry| entry[:variant].processed }
        branding&.header_logo&.processed
        branding&.apple_touch_icon&.processed
        warm_owner_icons(tenant, branding) if branding&.has_owner_badge?
        warm_startup_images(tenant, branding) if branding
      end
    end

    private

    def warm_owner_icons(tenant, branding)
      Branding::OWNER_ICON_VARIANTS.each do |size, purpose|
        Rails.cache.fetch("#{tenant.cache_key_prefix}/owner-icon/#{size}/#{purpose}") { branding.owner_app_icon(size: size, purpose: purpose) }
      end
    end

    def warm_startup_images(tenant, branding)
      Branding::STARTUP_IMAGE_DEVICES.each do |device|
        suffix = "#{device[:width]}x#{device[:height]}@#{device[:ratio]}"
        Rails.cache.fetch("#{tenant.cache_key_prefix}/startup/#{suffix}") { branding.client_startup_image(**device) }
        %i[light dark].each do |scheme|
          Rails.cache.fetch("#{tenant.cache_key_prefix}/owner-startup/#{scheme}/#{suffix}") { branding.owner_startup_image(scheme:, **device) }
        end
      end
    end
  end
end
