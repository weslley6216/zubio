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
end
