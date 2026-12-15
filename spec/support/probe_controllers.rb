class LayoutProbeController < ApplicationController
  def show
    render Views::Layouts::Application.new(
      title: "Zubio",
      branding: ActsAsTenant.current_tenant.branding_or_default,
      panel: params[:panel] == "true"
    )
  end
end

class CacheKeyPrefixProbeController < ApplicationController
  def show
    render plain: cache_key_prefix
  end
end

class TenantResolutionProbeController < ApplicationController
  def show
    render plain: ActsAsTenant.current_tenant.subdomain
  end
end

class FieldZoomProbeView < Views::Base
  include Phlex::Rails::Helpers::ContentSecurityPolicyNonce

  RISKY_FIELD_STYLE = '[data-probe="risky"] { font-size: 15px; }'.freeze

  def initialize(branding:, risky:)
    @branding = branding
    @risky = risky
  end

  def view_template
    render Views::Layouts::Application.new(title: "Zubio", branding: @branding) do
      style(nonce: content_security_policy_nonce) { raw safe(RISKY_FIELD_STYLE) } if @risky
      input(type: "text", class: "text-base", data: { probe: "safe" })
      input(type: "text", data: { probe: "risky" }) if @risky
    end
  end
end

class FieldZoomProbeController < ApplicationController
  def show
    render FieldZoomProbeView.new(
      branding: ActsAsTenant.current_tenant.branding_or_default,
      risky: params[:risky] == "1"
    )
  end
end
