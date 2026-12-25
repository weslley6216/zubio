require "rails_helper"

RSpec.describe "Branding color columns" do
  it "names the columns after their roles" do
    expect(Branding.column_names).to include("accent_hex", "background_hex")
    expect(Branding.column_names).not_to include("brand_600", "brand_background", "brand_secondary_600")
  end

  it "keeps each tenant's own accent and background after the rename" do
    other = create(:tenant, subdomain: "casa-verde", name: "Casa Verde")
    ActsAsTenant.with_tenant(other) { create(:branding, tenant: other, accent_hex: "#0B7658", background_hex: "#F4F6F8") }
    mine = create(:tenant, subdomain: "studio-aurora", name: "Studio Aurora")
    branding = ActsAsTenant.with_tenant(mine) { create(:branding, tenant: mine, accent_hex: "#F0617A", background_hex: "#16324A") }

    expect(branding.reload.accent_hex).to eq("#F0617A")
    expect(branding.background_hex).to eq("#16324A")
  end
end
