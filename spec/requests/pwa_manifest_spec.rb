require "rails_helper"

RSpec.describe "PWA manifest", type: :request do
  describe "GET /manifest.webmanifest" do
    it "returns the tenant's brand as name and theme_color with the manifest content-type" do
      tenant = create(:tenant, subdomain: "joes-barbershop", name: "Joe's Barbershop")
      create(:branding, tenant: tenant, brand_600: "#4F46E5")
      host! "joes-barbershop.zubio.com.br"

      get "/manifest.webmanifest"

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/manifest+json")
      expect(JSON.parse(response.body)["name"]).to eq("Joe's Barbershop")
      expect(JSON.parse(response.body)["theme_color"]).to eq("#4F46E5")
    end

    it "produces a distinct id for each tenant so installs don't collide" do
      create(:branding, tenant: create(:tenant, subdomain: "salon-a"))
      create(:branding, tenant: create(:tenant, subdomain: "salon-b"))
      host! "salon-a.zubio.com.br"
      get "/manifest.webmanifest"
      salon_a_id = JSON.parse(response.body)["id"]
      host! "salon-b.zubio.com.br"

      get "/manifest.webmanifest"

      expect(JSON.parse(response.body)["id"]).to be_present
      expect(JSON.parse(response.body)["id"]).not_to eq(salon_a_id)
    end

    it "lists 192x192 and 512x512 icons plus a maskable icon, all from active storage, when the tenant has a logo" do
      create(:branding, :with_logo, tenant: create(:tenant, subdomain: "with-logo"))
      host! "with-logo.zubio.com.br"

      get "/manifest.webmanifest"

      icons = JSON.parse(response.body)["icons"]
      expect(icons.map { |icon| [ icon["sizes"], icon["purpose"] ] }).to contain_exactly(
        [ "192x192", "any" ],
        [ "512x512", "any" ],
        [ "512x512", "maskable" ]
      )
      expect(icons.map { |icon| icon["src"] }).to all(start_with("/rails/active_storage/"))
    end

    it "serves every listed icon same-origin" do
      create(:branding, :with_logo, tenant: create(:tenant, subdomain: "with-logo"))
      host! "with-logo.zubio.com.br"
      get "/manifest.webmanifest"
      icon_sources = JSON.parse(response.body)["icons"].map { |icon| icon["src"] }

      statuses = icon_sources.map do |icon_source|
        get icon_source
        response.status
      end

      expect(statuses).to all(eq(200))
    end

    it "falls back to the platform icon when the tenant has no logo, and stays installable" do
      tenant = create(:tenant, subdomain: "no-logo")
      create(:branding, tenant: tenant)
      host! "no-logo.zubio.com.br"

      get "/manifest.webmanifest"

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["icons"]).to all(include("src" => "/icon.png"))
    end

    it "returns 404 for a subdomain with no tenant" do
      host! "does-not-exist.zubio.com.br"

      get "/manifest.webmanifest"

      expect(response).to have_http_status(:not_found)
    end

    it "paints the install background with the tenant's theme background, not white" do
      create(:branding, :with_background, tenant: create(:tenant, subdomain: "themed"))
      host! "themed.zubio.com.br"

      get "/manifest.webmanifest"

      expect(JSON.parse(response.body)["background_color"]).to eq("#16324A")
    end

    describe "tenant isolation" do
      it "resolves the manifest icons to the tenant's own logo blob" do
        earlier_tenant = create(:tenant, subdomain: "earlier-tenant")
        own_tenant = create(:tenant, subdomain: "own-tenant")
        create(:branding, :with_logo, tenant: earlier_tenant)
        own_branding = create(:branding, :with_logo, tenant: own_tenant)
        host! "own-tenant.zubio.com.br"

        get "/manifest.webmanifest"

        icon_source = JSON.parse(response.body)["icons"].first["src"]
        expect(ActiveStorage::Blob.find_signed!(icon_source[%r{/representations/proxy/([^/]+)/}, 1])).to eq(own_branding.logo.blob)
      end

      it "never resolves the manifest icons to another tenant's logo blob" do
        tenant_a = create(:tenant, subdomain: "tenant-a")
        tenant_b = create(:tenant, subdomain: "tenant-b")
        create(:branding, :with_logo, tenant: tenant_a)
        other_branding = create(:branding, :with_logo, tenant: tenant_b)
        host! "tenant-a.zubio.com.br"

        get "/manifest.webmanifest"

        icon_source = JSON.parse(response.body)["icons"].first["src"]
        expect(ActiveStorage::Blob.find_signed!(icon_source[%r{/representations/proxy/([^/]+)/}, 1])).not_to eq(other_branding.logo.blob)
      end
    end
  end

  describe "GET /owner/manifest.webmanifest" do
    it "serves the owner manifest on the agenda, scoped to the panel" do
      tenant = create(:tenant, subdomain: "joes-barbershop")
      create(:branding, tenant: tenant)
      host! "joes-barbershop.zubio.com.br"

      get "/owner/manifest.webmanifest"

      body = JSON.parse(response.body)
      expect(body["start_url"]).to eq("/owner/appointments")
      expect(body["scope"]).to eq("/owner")
      expect(body["id"]).to eq("/owner?tenant=joes-barbershop")
      expect(body["name"]).to start_with("Agenda · ")
    end

    it "names the owner app Agenda and themes it with the panel colour" do
      tenant = create(:tenant)
      create(:branding, tenant: tenant, panel_color: "#2F6FEB")
      host! "#{tenant.subdomain}.zubio.com.br"

      get "/owner/manifest.webmanifest"

      body = JSON.parse(response.body)
      expect(body["short_name"]).to eq("Agenda")
      expect(body["theme_color"]).to eq("#2F6FEB")
    end

    it "lists the badged owner icons from the app when the tenant has a logo" do
      create(:branding, :with_logo, tenant: create(:tenant, subdomain: "with-logo"))
      host! "with-logo.zubio.com.br"

      get "/owner/manifest.webmanifest"

      icons = JSON.parse(response.body)["icons"]
      expect(icons.map { |icon| [ icon["sizes"], icon["purpose"] ] }).to contain_exactly(
        [ "192x192", "any" ],
        [ "512x512", "any" ],
        [ "512x512", "maskable" ]
      )
      expect(icons.map { |icon| icon["src"] }).to all(start_with("/owner/app-icon"))
    end

    it "paints the owner install background with the light panel canvas, not white" do
      tenant = create(:tenant, subdomain: "agenda")
      branding = create(:branding, tenant: tenant, panel_color: "#2F6FEB")
      host! "agenda.zubio.com.br"

      get "/owner/manifest.webmanifest"

      expect(JSON.parse(response.body)["background_color"]).to eq(branding.panel_background(:light))
      expect(JSON.parse(response.body)["background_color"]).not_to eq("#ffffff")
    end

    it "serves each owner icon same-origin with 200" do
      create(:branding, :with_logo, tenant: create(:tenant, subdomain: "with-logo"))
      host! "with-logo.zubio.com.br"
      get "/owner/manifest.webmanifest"
      icon_sources = JSON.parse(response.body)["icons"].map { |icon| icon["src"] }

      statuses = icon_sources.map do |icon_source|
        get icon_source
        [ response.status, response.media_type ]
      end

      expect(statuses).to all(eq([ 200, "image/png" ]))
    end

    it "falls back to the platform icon when the tenant has no logo" do
      tenant = create(:tenant, subdomain: "no-logo")
      create(:branding, tenant: tenant)
      host! "no-logo.zubio.com.br"

      get "/owner/manifest.webmanifest"

      expect(JSON.parse(response.body)["icons"]).to all(include("src" => "/icon.png"))
    end

    it "gives the owner manifest an id distinct from the client manifest" do
      tenant = create(:tenant, subdomain: "joes-barbershop")
      create(:branding, tenant: tenant)
      host! "joes-barbershop.zubio.com.br"

      get "/manifest.webmanifest"
      client_id = JSON.parse(response.body)["id"]
      get "/owner/manifest.webmanifest"

      expect(JSON.parse(response.body)["id"]).not_to eq(client_id)
    end

    it "leaves the client manifest unchanged" do
      tenant = create(:tenant, subdomain: "joes-barbershop", name: "Joe's Barbershop")
      create(:branding, tenant: tenant)
      host! "joes-barbershop.zubio.com.br"

      get "/manifest.webmanifest"

      body = JSON.parse(response.body)
      expect(body["id"]).to eq("/?tenant=joes-barbershop")
      expect(body["start_url"]).to eq("/")
      expect(body["name"]).to eq("Joe's Barbershop")
    end

    describe "tenant isolation" do
      it "resolves owner icons to the tenant's own logo" do
        earlier_tenant = create(:tenant, subdomain: "earlier-tenant")
        own_tenant = create(:tenant, subdomain: "own-tenant")
        create(:branding, :with_logo, tenant: earlier_tenant)
        own_branding = create(:branding, :with_logo, tenant: own_tenant)
        host! "own-tenant.zubio.com.br"

        get "/owner/manifest.webmanifest"

        icon_source = JSON.parse(response.body)["icons"].first["src"]
        get icon_source

        expect(response.body.bytesize).to eq(own_branding.owner_app_icon(size: 192, purpose: "any")[:data].bytesize)
      end

      it "never serves another tenant's owner icon, name or id" do
        tenant_a = create(:tenant, subdomain: "tenant-a", name: "Salão A")
        tenant_b = create(:tenant, subdomain: "tenant-b", name: "Salão B")
        create(:branding, :with_logo, tenant: tenant_a)
        create(:branding, :with_logo, tenant: tenant_b)
        host! "tenant-a.zubio.com.br"
        get "/owner/manifest.webmanifest"
        tenant_a_manifest = JSON.parse(response.body)
        host! "tenant-b.zubio.com.br"

        get "/owner/manifest.webmanifest"

        tenant_b_manifest = JSON.parse(response.body)
        expect(tenant_b_manifest["id"]).not_to eq(tenant_a_manifest["id"])
        expect(tenant_b_manifest["name"]).not_to eq(tenant_a_manifest["name"])
        expect(tenant_b_manifest["icons"].first["src"]).not_to eq(tenant_a_manifest["icons"].first["src"])
      end
    end
  end
end
