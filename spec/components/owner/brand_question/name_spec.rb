require "rails_helper"

RSpec.describe Components::Owner::BrandQuestion::Name, type: :component do
  let(:tenant) { build(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }

  it "asks only for the name, with its own title and subtitle" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(html).to include(described_class::TITLE)
    expect(html).to include(described_class::SUBTITLE)
  end

  it "reads the stored name into a single field capped at the model limit" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(html).to include(%(name="tenant[name]"))
    expect(html).to include(%(value="Barbearia do Zé"))
    expect(html).to include(%(maxlength="#{Tenant::NAME_MAX_LENGTH}"))
  end

  it "counts the current length against the limit on the server" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(html).to include("15 de #{Tenant::NAME_MAX_LENGTH} caracteres")
  end

  it "shows the establishment address from the canonical host, not remounted from the name" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(html).to include(described_class::ADDRESS_LABEL)
    expect(html).to include("barbearia-do-ze.zubio.com.br")
  end

  it "shows the emblem, the brand name and the address in the derived card" do
    tenant = Tenant.new(name: "Barbearia do Zé")
    branding = ActsAsTenant.with_tenant(tenant) { Branding.new(tenant: tenant, accent_hex: "#2C6CB0") }

    html = described_class.new(tenant: tenant, branding: branding, deriving: true).call

    expect(html).to include("Barbearia do Zé")
    expect(html).to include(%(data-brand-address-target="name"))
    expect(html).to include(%(data-brand-address-target="address"))
    expect(html).to include(%(data-brand-address-target="namePreview"))
    expect(html).to include(">B</span>")
  end

  it "sizes the title to 26px and the name field to the canvas" do
    document = Nokogiri::HTML5.fragment(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call)

    field = document.at_css("#tenant_name")
    expect(document.at_css("h1")["class"]).to include("text-[26px]")
    expect(field["class"]).to include("h-[58px]")
    expect(field["class"]).to include("border-2")
    expect(field["class"]).to include("border-(--theme-accent)")
    expect(field["class"]).to include("rounded-[14px]")
    expect(field["class"]).to include("text-[20px]")
  end

  it "drops the counter 16px below the field in the subtle ink" do
    document = Nokogiri::HTML5.fragment(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call)

    counter = document.at_css("[data-name-counter-target='readout']")
    expect(counter["class"]).to include("mt-4")
    expect(counter["class"]).to include("text-ink-subtle")
  end

  it "keeps the platform border and drops the outer focus ring on the name field" do
    tenant = Tenant.new(name: "Barbearia do Zé")
    branding = ActsAsTenant.with_tenant(tenant) { Branding.new(tenant: tenant, accent_hex: "#2C6CB0") }

    html = described_class.new(tenant: tenant, branding: branding, deriving: true).call

    field = Nokogiri::HTML5.fragment(html).at_css("#tenant_name")
    expect(field["class"].split).to include("border-zubio")
    expect(field["class"].split).to include("focus-visible:outline-none")
  end

  it "marks the name field autocomplete off and drops the HTML required in the deriving variant" do
    tenant = Tenant.new(name: "Barbearia do Zé")
    branding = ActsAsTenant.with_tenant(tenant) { Branding.new(tenant: tenant, accent_hex: "#2C6CB0") }

    html = described_class.new(tenant: tenant, branding: branding, deriving: true).call

    field = Nokogiri::HTML5.fragment(html).at_css("#tenant_name")
    expect(field["autocomplete"]).to eq("off")
    expect(field["required"]).to be_nil
  end

  it "keeps the HTML required on the settings form" do
    tenant = Tenant.new(name: "Barbearia do Zé")
    branding = ActsAsTenant.with_tenant(tenant) { Branding.new(tenant: tenant, accent_hex: "#2C6CB0") }

    html = described_class.new(tenant: tenant, branding: branding).call

    expect(Nokogiri::HTML5.fragment(html).at_css("#tenant_name")["required"]).not_to be_nil
  end

  it "renders a hidden brand-name error carrying the required message" do
    tenant = Tenant.new(name: "Barbearia do Zé")
    branding = ActsAsTenant.with_tenant(tenant) { Branding.new(tenant: tenant, accent_hex: "#2C6CB0") }

    html = described_class.new(tenant: tenant, branding: branding, deriving: true).call

    error = Nokogiri::HTML5.fragment(html).at_css(%([data-onboarding-target="brandNameError"]))
    expect(error["hidden"]).not_to be_nil
    expect(error.text).to eq(Tenant::NAME_REQUIRED_MESSAGE)
  end

  it "gives the address card a white background and the section-label eyebrow" do
    document = Nokogiri::HTML5.fragment(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call)

    label = document.css("span").find { |node| node.text == described_class::ADDRESS_LABEL }
    expect(label["class"]).to include(Components::Form::Styles::SECTION_LABEL)
    expect(label.parent["class"]).to include("bg-surface")
    expect(label.parent["class"]).not_to include("bg-surface-2")
  end
end
