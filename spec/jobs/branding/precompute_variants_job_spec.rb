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

    expect(Rails.cache.read("#{tenant.cache_key_prefix}/owner-icon/192/any")).to be_present
  end

  it "skips owner icons when the tenant has no logo" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant)

    expect { described_class.perform_now(tenant.id) }.not_to raise_error
    expect(Rails.cache.read("#{tenant.cache_key_prefix}/owner-icon/192/any")).to be_nil
  end

  it "warms the client startup image for each supported device" do
    tenant = create(:tenant)
    create(:branding, :with_logo, tenant: tenant)

    described_class.perform_now(tenant.id)

    expect(Rails.cache.read(tenant.startup_image_cache_key(width: 390, height: 844, ratio: 3))).to be_present
  end

  it "warms the owner light and dark startup images" do
    tenant = create(:tenant)
    create(:branding, :with_logo, tenant: tenant)

    described_class.perform_now(tenant.id)

    expect(Rails.cache.read(tenant.startup_image_cache_key(width: 390, height: 844, ratio: 3, scheme: :dark))).to be_present
    expect(Rails.cache.read(tenant.startup_image_cache_key(width: 390, height: 844, ratio: 3, scheme: :light))).to be_present
  end

  it "warms startup images even when the tenant has no logo" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant)

    described_class.perform_now(tenant.id)

    expect(Rails.cache.read(tenant.startup_image_cache_key(width: 390, height: 844, ratio: 3))).to be_present
  end
end
