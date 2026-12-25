require "rails_helper"

RSpec.describe Components::Owner::BrandQuestion::PanelColor, type: :component do
  let(:tenant) { build(:tenant, name: "Barbearia do Zé") }

  it "asks about the panel color, with its own title and help text" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant, accent_hex: "#F0617A")))

    expect(html).to include(described_class::TITLE)
    expect(html).to include(described_class::HELP)
    expect(html).to include("A página dos seus clientes continua")
    expect(html).not_to include("suas clientes")
  end

  it "offers a row that follows the brand accent, marked when no panel color is stored" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant, accent_hex: "#F0617A"))))

    radio = document.at_css(%(input[name="branding[panel_color]"][value="brand"]))
    expect(radio.key?("checked")).to be(true)
    expect(radio["data-hex"]).to eq("#F0617A")
  end

  it "marks no follow-the-brand row when a panel color is stored" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_panel_color, tenant: tenant, accent_hex: "#F0617A"))))

    radio = document.at_css(%(input[name="branding[panel_color]"][value="brand"]))
    expect(radio.key?("checked")).to be(false)
  end

  it "offers the five curated panel swatches in canvas order" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant, accent_hex: "#F0617A")))

    document = Nokogiri::HTML5.fragment(html)
    values = document.css(%([data-swatch-row] [data-row-option] input[type=radio])).map { |radio| radio["value"] }
    expect(values).to eq(Branding::Palette::PANEL)
  end

  it "marks the stored panel swatch among the five" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_panel_color, tenant: tenant, accent_hex: "#F0617A"))))

    expect(document.at_css(%(input[name="branding[panel_color]"][value="#1D4ED8"])).key?("checked")).to be(true)
  end

  it "surfaces a panel_color error on the screen" do
    branding = build(:branding, tenant: tenant, accent_hex: "#F0617A")
    branding.errors.add(:panel_color, Branding::CONTRAST_MESSAGE)

    html = render_phlex(described_class.new(tenant: tenant, branding: branding))

    expect(html).to include(Branding::CONTRAST_MESSAGE)
  end

  it "shows the preview caption" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant, accent_hex: "#F0617A")))

    expect(html).to include(described_class::PREVIEW_CAPTION)
  end
end
