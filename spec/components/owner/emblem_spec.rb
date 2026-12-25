require "rails_helper"

RSpec.describe Components::Owner::Emblem, type: :component do
  let(:tenant) { build(:tenant, name: "Barbearia do Zé") }
  let(:branding) { build(:branding, tenant: tenant) }

  it "shows the initial of the establishment on the brand accent when there is no logo" do
    html = described_class.new(tenant: tenant, branding: branding, size: :medium).call

    expect(html).to include(">B</span>")
    expect(html).to include("data-brand-initial")
    expect(html).to include("bg-(--theme-accent-vivid)")
    expect(html).not_to include("<img")
  end

  it "takes the size its caller asks for" do
    small = described_class.new(tenant: tenant, branding: branding, size: :small).call
    large = described_class.new(tenant: tenant, branding: branding, size: :large).call

    expect(small).to include(described_class::SIZES.fetch(:small))
    expect(large).to include(described_class::SIZES.fetch(:large))
    expect(small).not_to include(described_class::SIZES.fetch(:large))
  end

  it "refuses a size it does not draw" do
    expect { described_class.new(tenant: tenant, branding: branding, size: :huge).call }.to raise_error(KeyError)
  end

  it "gives the large size the canvas radius and initial" do
    large = described_class.new(tenant: tenant, branding: branding, size: :large).call

    expect(large).to include("rounded-[14px]")
    expect(large).to include("text-[21px]")
  end

  it "gives the showcase size the public page's square and initial" do
    showcase = described_class.new(tenant: tenant, branding: branding, size: :showcase).call

    expect(showcase).to include("h-13 w-13")
    expect(showcase).to include("rounded-[14px]")
    expect(showcase).to include("text-[24px]")
  end

  it "sets the showcase initial's line height to normal and leaves the panel sizes alone" do
    showcase = described_class.new(tenant: tenant, branding: branding, size: :showcase).call
    medium = described_class.new(tenant: tenant, branding: branding, size: :medium).call

    expect(showcase).to include("leading-[normal]")
    expect(medium).not_to include("leading-[normal]")
  end

  it "gives the preview size the onboarding colors mockup's square and initial" do
    preview = described_class.new(tenant: tenant, branding: branding, size: :preview).call

    expect(preview).to include("h-11 w-11")
    expect(preview).to include("rounded-[10px]")
    expect(preview).to include("text-[20px]")
  end

  it "gives the login size the entry screen's square, initial, and normal line height" do
    login = described_class.new(tenant: tenant, branding: branding, size: :login).call

    expect(login).to include("h-16 w-16")
    expect(login).to include("rounded-[18px]")
    expect(login).to include("text-[28px]")
    expect(login).to include("leading-[normal]")
  end

  it "paints the initial with the brand accent tone by default" do
    html = described_class.new(tenant: tenant, branding: branding, size: :medium).call

    expect(html).to include("bg-(--theme-accent-vivid)")
    expect(html).to include("text-(--theme-on-accent-vivid)")
  end

  it "paints the initial on the theme card when asked for the card tone" do
    html = described_class.new(tenant: tenant, branding: branding, size: :login, tone: :card).call

    expect(html).to include("bg-(--theme-card)")
    expect(html).to include("text-(--theme-on-card)")
    expect(html).not_to include("bg-(--theme-accent-vivid)")
  end

  it "paints the initial with the panel tone when asked for it" do
    html = described_class.new(tenant: tenant, branding: branding, size: :header, tone: :panel).call

    expect(html).to include("bg-(--panel-emblem)")
    expect(html).to include("text-(--on-panel-emblem)")
    expect(html).not_to include("bg-(--theme-accent-vivid)")
  end

  it "still shows the logo image in the panel tone when there is one" do
    logo_branding = create(:branding, :with_logo, tenant: tenant)

    html = render_phlex(described_class.new(tenant: tenant, branding: logo_branding, size: :header, tone: :panel))

    expect(html).to include("<img")
  end

  it "still shows the logo image in the card tone when there is one" do
    logo_branding = create(:branding, :with_logo, tenant: tenant)

    html = render_phlex(described_class.new(tenant: tenant, branding: logo_branding, size: :showcase, tone: :card))

    expect(html).to include("<img")
  end

  it "fills the emblem box with the logo cover-cropped when there is one" do
    logo_branding = create(:branding, :with_logo, tenant: tenant)

    html = render_phlex(described_class.new(tenant: tenant, branding: logo_branding, size: :showcase))

    expect(html).to include("object-cover")
    expect(html).to include("data-brand-logo")
    expect(html).not_to include("object-contain")
  end
end
