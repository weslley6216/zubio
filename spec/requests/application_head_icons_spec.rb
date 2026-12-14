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
end
