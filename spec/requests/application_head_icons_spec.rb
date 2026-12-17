require "rails_helper"

RSpec.describe "Application head icons", type: :request do
  it "points the tab icon and apple-touch-icon at the tenant's logo variant and drops the svg link" do
    tenant = create(:tenant, subdomain: "with-logo")
    create(:branding, :with_logo, tenant: tenant, brand_600: "#4F46E5")
    create(:service, tenant: tenant, name: "Corte")
    host! "with-logo.zubio.com.br"

    get root_path

    head = Nokogiri::HTML5(response.body).at_css("head")
    apple = head.at_css('link[rel="apple-touch-icon"]')["href"]
    expect(apple).to start_with("/rails/active_storage/")
    expect(head.at_css('link[rel="icon"]')["href"]).to eq(apple)
    expect(head.css('link[rel="icon"][type="image/svg+xml"]')).to be_empty
  end

  describe "tenant isolation" do
    it "resolves the apple-touch-icon to the tenant's own logo blob" do
      earlier_tenant = create(:tenant, subdomain: "earlier")
      own_tenant = create(:tenant, subdomain: "own")
      create(:branding, :with_logo, tenant: earlier_tenant)
      own_branding = create(:branding, :with_logo, tenant: own_tenant)
      create(:service, tenant: own_tenant, name: "Corte")
      host! "own.zubio.com.br"

      get root_path

      href = Nokogiri::HTML5(response.body).at_css('link[rel="apple-touch-icon"]')["href"]
      expect(ActiveStorage::Blob.find_signed!(href[%r{/representations/proxy/([^/]+)/}, 1])).to eq(own_branding.logo.blob)
    end

    it "never resolves the apple-touch-icon to another tenant's logo blob" do
      tenant_a = create(:tenant, subdomain: "tenant-a")
      tenant_b = create(:tenant, subdomain: "tenant-b")
      create(:branding, :with_logo, tenant: tenant_a)
      other_branding = create(:branding, :with_logo, tenant: tenant_b)
      create(:service, tenant: tenant_a, name: "Corte")
      host! "tenant-a.zubio.com.br"

      get root_path

      href = Nokogiri::HTML5(response.body).at_css('link[rel="apple-touch-icon"]')["href"]
      expect(ActiveStorage::Blob.find_signed!(href[%r{/representations/proxy/([^/]+)/}, 1])).not_to eq(other_branding.logo.blob)
    end
  end

  describe "startup images" do
    it "links one apple-touch-startup-image per supported device with a portrait media query and the tenant digest" do
      tenant = create(:tenant, subdomain: "with-logo")
      branding = create(:branding, :with_background, :with_logo, tenant: tenant)
      create(:service, tenant: tenant, name: "Corte")
      host! "with-logo.zubio.com.br"

      get root_path

      head = Nokogiri::HTML5(response.body).at_css("head")
      links = head.css('link[rel="apple-touch-startup-image"]')
      expect(links.size).to eq(Branding::STARTUP_IMAGE_DEVICES.size)
      expect(links).to all(satisfy { |link| link["media"].include?("orientation: portrait") })
      expect(links.map { |link| link["href"] }).to all(include("v=#{branding.startup_image_digest}"))
      expect(links.map { |link| link["href"] }).to all(start_with("/startup-image"))
    end

    it "gives the owner head a light and a dark startup image per device" do
      tenant = create(:tenant, subdomain: "agenda")
      owner = create(:user, :with_professional, tenant: tenant, password: "s3cr3t123")
      create(:branding, :with_logo, tenant: tenant)
      sign_in_owner(owner)

      get owner_appointments_path

      links = Nokogiri::HTML5(response.body).at_css("head").css('link[rel="apple-touch-startup-image"]')
      expect(links.size).to eq(Branding::STARTUP_IMAGE_DEVICES.size * 2)
      expect(links.map { |link| link["media"] }).to include(a_string_matching(/prefers-color-scheme: dark/), a_string_matching(/prefers-color-scheme: light/))
      expect(links.map { |link| link["href"] }).to all(start_with("/owner/startup-image"))
    end

    describe "tenant isolation" do
      it "stamps the startup href with the tenant's own digest, never another tenant's" do
        own = create(:tenant, subdomain: "own")
        other = create(:tenant, subdomain: "other")
        create(:branding, :with_background, :with_logo, tenant: other)
        own_branding = create(:branding, :with_background, :with_logo, tenant: own)
        create(:service, tenant: own, name: "Corte")
        other_digest = ActsAsTenant.with_tenant(other) { other.branding.startup_image_digest }
        host! "own.zubio.com.br"

        get root_path

        hrefs = Nokogiri::HTML5(response.body).at_css("head").css('link[rel="apple-touch-startup-image"]').map { |link| link["href"] }
        expect(hrefs).to all(include("v=#{own_branding.startup_image_digest}"))
        expect(hrefs).not_to include(a_string_matching(/v=#{other_digest}/))
      end
    end
  end
end
