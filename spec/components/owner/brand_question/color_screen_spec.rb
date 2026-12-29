require "rails_helper"

RSpec.describe Components::Owner::BrandQuestion::ColorScreen, type: :component do
  let(:board) { Branding::Tones.new(role: :background_hex).board("#16324A") }

  it "titles the screen by the role and carries Usar esta cor" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(attribute: :background_hex, label: "Fundo", role: :background_hex, background: nil,
      board: board, resolved: "#16324A")))

    expect(document.to_html).to include("Personalizar o fundo")
    expect(document.to_html).to include(described_class::USE_COLOR_LABEL)
    expect(document.at_css("turbo-frame#tones-background_hex")).to be_present
  end

  it "is hidden until opened and lives inside the color-swatch scope" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(attribute: :background_hex, label: "Fundo", role: :background_hex, background: nil,
      board: board, resolved: "#16324A")))

    root = document.at_css(%([data-color-screen="background_hex"]))
    expect(root).to be_present
    expect(root.key?("hidden")).to be(true)
  end
end
