require "rails_helper"

RSpec.describe Components::Owner::Onboarding::Preview, type: :component do
  let(:tenant) { build(:tenant, name: "Barbearia do Zé") }

  it "paints the page with its identity, two cards for the phone and four for the computer" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), live: true)))

    expect(document.at_css("[data-brand-name]").text).to eq(tenant.name)
    cards = document.css("[data-preview-card]")
    expect(cards.map { |card| card["class"].split.include?("hidden") }).to eq([ false, false, true, true ])
    expect(cards.map(&:text)).to all(include(described_class::PREVIEW_SERVICE_NAME))
    expect(document.at_css("[data-preview-role='book']").text).to eq(described_class::PREVIEW_BOOK)
    expect(document.at_css("[data-color-swatch-target='preview']")).not_to be_nil
  end

  it "carries no live color target when it is only representative" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant)))

    expect(html).not_to include("data-color-swatch-target")
  end

  it "loads the onboarding-preview renderer with blank cards and a card template in dynamic mode" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant))))

    expect(document.at_css("[data-controller]")["data-controller"]).to include("onboarding-preview")
    cards = document.at_css("[data-preview-cards]")
    expect(cards.css("[data-preview-blank-card]").size).to eq(described_class::DESKTOP_CARDS)
    template = document.at_css("template[data-preview-card-template]")
    expect(template.css("[data-preview-card-name]").size).to eq(1)
    expect(template.css("[data-preview-card-duration]").size).to eq(1)
    expect(template.css("[data-preview-card-price]").size).to eq(1)
    expect(document.text).not_to include(described_class::PREVIEW_SERVICE_NAME)
  end

  it "draws the blank frames in the tone made for the page background in dynamic mode" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant))))

    expect(document.css("[data-preview-blank-card]").map { |card| card["class"].split }).to all(include("border-(--theme-on-bg-muted)/40"))
  end

  it "marks the desktop prompt row for the renderer to update in dynamic mode" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant))))

    expect(document.at_css("[data-preview-prompt]").text).to eq(described_class::DESKTOP_PROMPT)
  end

  it "keeps the fixed service cards and no dynamic hooks when live" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), live: true)))

    expect(document.css("[data-preview-card]").map(&:text)).to all(include(described_class::PREVIEW_SERVICE_NAME))
    expect(document.at_css("template[data-preview-card-template]")).to be_nil
    expect(document.at_css("[data-controller]")).to be_nil
  end
end
