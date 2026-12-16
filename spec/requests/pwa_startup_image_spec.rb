require "rails_helper"

RSpec.describe "PWA startup image", type: :request do
  describe "GET /startup-image" do
    it "serves a same-origin png for a known device" do
      create(:branding, :with_background, :with_logo, tenant: create(:tenant, subdomain: "with-logo"))
      host! "with-logo.zubio.com.br"

      get "/startup-image", params: { w: 390, h: 844, r: 3 }

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("image/png")
    end

    it "serves a themed png even when the tenant has no logo" do
      create(:branding, :with_background, tenant: create(:tenant, subdomain: "no-logo"))
      host! "no-logo.zubio.com.br"

      get "/startup-image", params: { w: 390, h: 844, r: 3 }

      expect(response).to have_http_status(:ok)
    end

    it "returns 404 for a device outside the supported set" do
      create(:branding, tenant: create(:tenant, subdomain: "with-logo"))
      host! "with-logo.zubio.com.br"

      get "/startup-image", params: { w: 999, h: 999, r: 9 }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /owner/startup-image" do
    it "serves the dark variant as a same-origin png" do
      create(:branding, :with_logo, tenant: create(:tenant, subdomain: "agenda"))
      host! "agenda.zubio.com.br"

      get "/owner/startup-image", params: { w: 390, h: 844, r: 3, scheme: "dark" }

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("image/png")
    end

    it "returns 404 for an unknown scheme" do
      create(:branding, :with_logo, tenant: create(:tenant, subdomain: "agenda"))
      host! "agenda.zubio.com.br"

      get "/owner/startup-image", params: { w: 390, h: 844, r: 3, scheme: "sepia" }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "tenant isolation" do
    it "serves the tenant's own startup image bytes, never another tenant's" do
      own = create(:tenant, subdomain: "own")
      other = create(:tenant, subdomain: "other")
      other_bytes = ActsAsTenant.with_tenant(other) do
        create(:branding, tenant: other).client_startup_image(width: 390, height: 844, ratio: 3)[:data].bytesize
      end
      ActsAsTenant.with_tenant(own) { create(:branding, :with_background, tenant: own) }
      host! "own.zubio.com.br"

      get "/startup-image", params: { w: 390, h: 844, r: 3 }

      expect(response.body.bytesize).not_to eq(other_bytes)
    end
  end
end
