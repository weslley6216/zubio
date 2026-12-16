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
      end
    end

    private

    def warm_owner_icons(tenant, branding)
      Branding::OWNER_ICON_VARIANTS.each do |size, purpose|
        Rails.cache.fetch("#{tenant.cache_key_prefix}/owner-icon/#{size}/#{purpose}") { branding.owner_app_icon(size: size, purpose: purpose) }
      end
    end
  end
end
