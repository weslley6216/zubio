require "rails_helper"

RSpec.describe Branding::PrecomputeVariantsJob, type: :job do
  it "processes each icon variant for the given tenant's branding" do
    tenant = create(:tenant)
    branding = create(:branding, :with_logo, tenant: tenant)

    described_class.perform_now(tenant.id)

    expect(branding.icon_variants.map { |entry| entry[:variant].image }).to all(be_present)
  end

  it "reopens the tenant scope from the tenant_id argument, not from the caller's current tenant" do
    tenant_a = create(:tenant)
    tenant_b = create(:tenant)
    branding_b = create(:branding, :with_logo, tenant: tenant_b)

    ActsAsTenant.with_tenant(tenant_a) { described_class.perform_now(tenant_b.id) }

    expect(branding_b.icon_variants.map { |entry| entry[:variant].image }).to all(be_present)
  end

  it "processes the header logo variant for the given tenant's branding" do
    tenant = create(:tenant)
    branding = create(:branding, :with_logo, tenant: tenant)

    described_class.perform_now(tenant.id)

    expect(branding.header_logo.image).to be_present
  end

  it "processes the apple touch icon variant for the given tenant's branding" do
    tenant = create(:tenant)
    branding = create(:branding, :with_logo, tenant: tenant)

    described_class.perform_now(tenant.id)

    expect(branding.apple_touch_icon.image).to be_present
  end

  it "warms the owner badged icons for the tenant's branding" do
    tenant = create(:tenant)
    create(:branding, :with_logo, tenant: tenant)

    described_class.perform_now(tenant.id)

    expect(Rails.cache.read(ActsAsTenant.with_tenant(tenant) { tenant.owner_icon_cache_key(size: 192, purpose: "any") })).to be_present
  end

  it "skips owner icons when the tenant has no logo" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant)

    expect { described_class.perform_now(tenant.id) }.not_to raise_error
    expect(Rails.cache.read(ActsAsTenant.with_tenant(tenant) { tenant.owner_icon_cache_key(size: 192, purpose: "any") })).to be_nil
  end

  it "warms the client startup image for each supported device" do
    tenant = create(:tenant)
    create(:branding, :with_logo, tenant: tenant)

    described_class.perform_now(tenant.id)

    expect(Rails.cache.read(tenant.startup_image_cache_key(width: 390, height: 844, ratio: 3))).to be_present
  end

  it "warms the owner startup image" do
    tenant = create(:tenant)
    create(:branding, :with_logo, tenant: tenant)

    described_class.perform_now(tenant.id)

    expect(Rails.cache.read(tenant.startup_image_cache_key(width: 390, height: 844, ratio: 3, audience: :owner))).to be_present
  end

  it "downloads the logo once for every composed image" do
    tenant = create(:tenant)
    create(:branding, :with_logo, tenant: tenant)
    downloads = 0

    ActiveSupport::Notifications.subscribed(->(*) { downloads += 1 }, "service_download.active_storage") do
      described_class.perform_now(tenant.id)
    end

    expect(downloads).to eq(1)
  end

  it "warms the current iPhones first, because the owner installs the app right after publishing" do
    tenant = create(:tenant)
    create(:branding, :with_logo, tenant: tenant)
    warmed = []

    ActiveSupport::Notifications.subscribed(->(*, payload) { warmed << payload[:key] }, "cache_write.active_support") do
      described_class.perform_now(tenant.id)
    end

    startup_keys = warmed.grep(/startup/)
    expect(startup_keys.first(4).map { |key| key[/\d+x\d+@\d/] }).to eq(%w[440x956@3 440x956@3 402x874@3 402x874@3])
  end

  it "warms startup images even when the tenant has no logo" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant)

    described_class.perform_now(tenant.id)

    expect(Rails.cache.read(tenant.startup_image_cache_key(width: 390, height: 844, ratio: 3))).to be_present
  end
end
