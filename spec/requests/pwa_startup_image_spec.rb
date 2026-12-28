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
    it "serves a same-origin png for a known device" do
      create(:branding, :with_logo, tenant: create(:tenant, subdomain: "agenda"))
      host! "agenda.zubio.com.br"

      get "/owner/startup-image", params: { w: 390, h: 844, r: 3 }

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("image/png")
    end

    it "returns 404 for a device outside the supported set" do
      create(:branding, :with_logo, tenant: create(:tenant, subdomain: "agenda"))
      host! "agenda.zubio.com.br"

      get "/owner/startup-image", params: { w: 999, h: 999, r: 9 }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "tenant isolation" do
    it "serves the tenant's own startup image bytes, never another tenant's" do
      other = create(:tenant, subdomain: "other")
      own = create(:tenant, subdomain: "own")
      device = { width: 390, height: 844, ratio: 3 }
      other_image = ActsAsTenant.with_tenant(other) { create(:branding, tenant: other).client_startup_image(**device)[:data] }
      own_image = ActsAsTenant.with_tenant(own) { create(:branding, :with_background, tenant: own).client_startup_image(**device)[:data] }
      host! "own.zubio.com.br"

      get "/startup-image", params: { w: 390, h: 844, r: 3 }

      expect(response.body.b == own_image).to be(true)
      expect(response.body.b == other_image).to be(false)
    end

    it "serves the tenant's own logo on the startup image, never another tenant's" do
      other = create(:tenant, subdomain: "other", name: "Studio")
      own = create(:tenant, subdomain: "own", name: "Studio")
      device = { width: 390, height: 844, ratio: 3 }
      other_image = ActsAsTenant.with_tenant(other) { create(:branding, :with_background, :with_logo, tenant: other).client_startup_image(**device)[:data] }
      own_branding = ActsAsTenant.with_tenant(own) { create(:branding, :with_background, tenant: own) }
      ActsAsTenant.with_tenant(own) { own_branding.update!(logo: { io: file_fixture("logo-blue.png").open, filename: "logo-blue.png", content_type: "image/png" }) }
      own_image = ActsAsTenant.with_tenant(own) { own_branding.client_startup_image(**device)[:data] }
      host! "own.zubio.com.br"

      get "/startup-image", params: { w: 390, h: 844, r: 3 }

      expect(response.body.b == own_image).to be(true)
      expect(response.body.b == other_image).to be(false)
    end

    it "serves the owner's own startup image bytes, never another tenant's" do
      other = create(:tenant, subdomain: "other")
      own = create(:tenant, subdomain: "own")
      device = { width: 390, height: 844, ratio: 3 }
      other_image = ActsAsTenant.with_tenant(other) { create(:branding, :with_logo, tenant: other, panel_color: "#B42318").owner_startup_image(**device)[:data] }
      own_image = ActsAsTenant.with_tenant(own) { create(:branding, :with_logo, tenant: own, panel_color: "#2F6FEB").owner_startup_image(**device)[:data] }
      host! "own.zubio.com.br"

      get "/owner/startup-image", params: { w: 390, h: 844, r: 3 }

      expect(response.body.b == own_image).to be(true)
      expect(response.body.b == other_image).to be(false)
    end
  end
end
