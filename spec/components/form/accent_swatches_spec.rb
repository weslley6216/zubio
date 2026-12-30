require "rails_helper"

RSpec.describe Components::Form::AccentSwatches, type: :component do
  it "shows the tone advice when told the accents were adjusted" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tones: Branding::Palette::ACCENTS, selected: "#F0617A", advise: true)))

    advice = document.at_css(%([data-accent-advice]))
    expect(advice).to be_present
    expect(advice.text).to eq(described_class::ADVICE_MESSAGE)
  end

  it "says nothing about an adjustment by default" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tones: Branding::Palette::ACCENTS, selected: "#F0617A")))

    expect(document.at_css(%([data-accent-advice]))).to be_nil
  end

  describe "the color in use, gated by in_use (DE01-74)" do
    it "prepends the color in use as the first swatch when it is off the given tones" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tones: Branding::Palette::ACCENTS, selected: "#123456", in_use: "#123456")))

      swatches = document.css("[data-row-option] [data-swatch]")
      expect(swatches.first["data-swatch"]).to eq("#123456")
      expect(swatches.size).to eq(Branding::Palette::ACCENTS.size + 1)
      expect(swatches.first.parent.at_css("input[type=radio]").key?("checked")).to be(true)
    end

    it "keeps each original tone paired to its own palette token, even reordered to the front" do
      in_use = Branding::Palette::ACCENTS.last
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tones: Branding::Palette::ACCENTS, selected: in_use, in_use: in_use)))

      swatches = document.css("[data-row-option] [data-swatch]")
      expect(swatches.size).to eq(Branding::Palette::ACCENTS.size)
      expect(swatches.first["data-swatch"]).to eq(in_use)
      expect(swatches.first.parent.at_css("input[type=radio]")["data-accent"]).to eq(in_use)
    end

    it "ignores a blank in_use" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tones: Branding::Palette::ACCENTS, selected: "#F0617A", in_use: nil)))

      expect(document.css("[data-row-option] [data-swatch]").size).to eq(Branding::Palette::ACCENTS.size)
    end

    it "covers the color in use in the swatch stylesheet" do
      html = render_phlex(described_class.new(tones: Branding::Palette::ACCENTS, selected: "#123456", in_use: "#123456"))

      sheet = Nokogiri::HTML5.fragment(html).at_css("link[rel=stylesheet]")["href"]
      expect(sheet).to eq("/swatches.css?colors=#{Branding::SwatchSheet.param([ "#123456" ] + Branding::Palette::ACCENTS)}")
    end
  end
end
