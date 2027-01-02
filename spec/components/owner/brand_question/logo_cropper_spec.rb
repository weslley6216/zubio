require "rails_helper"

RSpec.describe Components::Owner::BrandQuestion::LogoCropper, type: :component do
  it "renders the neutral dark cropper with stage, zoom bar and the two actions" do
    html = described_class.new(hint: "Logo da Barbearia do Zé").call

    expect(html).to include(%(data-controller="logo-crop"))
    expect(html).to include("#0b1117")
    expect(html).to include(%(data-logo-crop-target="window"))
    expect(html).to include(%(data-logo-crop-target="image"))
    expect(html).to include(%(data-logo-crop-target="range"))
    expect(html).to include(%(data-logo-crop-target="knob"))
    expect(html).to include(described_class::TITLE)
    expect(html).to include(%(data-action="logo-crop#cancel"))
    expect(html).to include(described_class::CANCEL_LABEL)
    expect(html).to include(%(data-action="logo-crop#use"))
    expect(html).to include(described_class::USE_LABEL)
  end

  it "labels the drag hint for the given surface" do
    html = described_class.new(hint: "Logo da Barbearia do Zé").call

    document = Nokogiri::HTML5.fragment(html)
    expect(document.at_css("[data-logo-crop-target='image']")["alt"]).to eq("Logo da Barbearia do Zé")
  end

  it "shows a mobile hint and a separate desktop hint for the drag gesture" do
    html = described_class.new(hint: "Logo").call

    expect(html).to include(described_class::MOBILE_HINT)
    expect(html).to include(described_class::DESKTOP_HINT)
  end
end
