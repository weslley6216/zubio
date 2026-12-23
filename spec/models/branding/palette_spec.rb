require "rails_helper"

RSpec.describe Branding::Palette do
  describe ".swatches" do
    it "unions the backgrounds and the accents, with no repeats" do
      expect(described_class.swatches).to eq((described_class::BACKGROUNDS + described_class::ACCENTS).uniq)
      expect(described_class.swatches.size).to eq(10)
    end
  end

  describe "SUGGESTIONS" do
    it "offers the five backgrounds of the R5 artboard, in canvas order" do
      expect(described_class::SUGGESTIONS.fetch(:brand_background)).to eq(%w[#16324A #1F4D3A #14181F #F6EEF2 #F4F6F8])
    end

    it "offers the five accents of the R5 artboard, in canvas order" do
      expect(described_class::SUGGESTIONS.fetch(:brand_600)).to eq(%w[#F0617A #F2B33D #4FB3A9 #5B9BFF #FFFFFF])
    end

    it "opens the panel suggestions with the curated five, in canvas order" do
      expect(described_class::SUGGESTIONS.fetch(:panel_color)).to eq(described_class::PANEL)
    end
  end

  describe "PANEL" do
    it "lists the five panel-only colors the canvas shows" do
      expect(described_class::PANEL).to eq(%w[#1D4ED8 #0F766E #6D28D9 #334155 #F9C5D9])
    end

    it "stays out of the swatches union, which keeps its own ten" do
      expect(described_class.swatches & described_class::PANEL).to be_empty
    end
  end

  describe "STARTING" do
    it "is a background and accent pair drawn from the suggestions" do
      expect(described_class::STARTING.fetch(:brand_background)).to be_in(described_class::BACKGROUNDS)
      expect(described_class::STARTING.fetch(:brand_600)).to be_in(described_class::ACCENTS)
    end

    it "passes the full branding validation, including the stands-out rule" do
      branding = build(:branding, brand_background: described_class::STARTING.fetch(:brand_background), brand_600: described_class::STARTING.fetch(:brand_600))

      expect(branding).to be_valid
    end
  end

  describe "canvas pairs" do
    it "accepts the Zé pair" do
      branding = build(:branding, brand_background: "#16324A", brand_600: "#F0617A")

      expect(branding).to be_valid
    end

    it "accepts the Mary pair" do
      branding = build(:branding, brand_background: "#F6EEF2", brand_600: "#8E4B6B")

      expect(branding).to be_valid
    end

    it "accepts the Pet pair" do
      branding = build(:branding, brand_background: "#1F4D3A", brand_600: "#F2B33D")

      expect(branding).to be_valid
    end
  end

  describe ".extras" do
    it "offers nothing beyond the curated suggestions" do
      expect(described_class.extras(:brand_background)).to eq([])
      expect(described_class.extras(:brand_600)).to eq([])
    end
  end

  describe ".stylesheet" do
    it "carries one background rule per swatch, addressable by the swatch value" do
      expect(described_class.stylesheet).to include(%([data-swatch="#{described_class::BACKGROUNDS.first}"]))
      expect(described_class.stylesheet.scan("background:").size).to eq(described_class.swatches.size + described_class::PANEL.size)
    end

    it "carries a swatch rule for each panel color too, even though panel stays out of .swatches" do
      expect(described_class.stylesheet).to include(%([data-swatch="#{described_class::PANEL.first}"]))
    end

    it "pre-bakes the preview-panel rule for each curated panel color, so it paints without a round trip" do
      hex = described_class::PANEL.first

      expect(described_class.stylesheet).to include(Branding::PreviewSheet.panel_rule(hex))
    end

    it "carries a background preview rule for each literal background" do
      hex = described_class::BACKGROUNDS.first

      expect(described_class.stylesheet).to include(%([data-preview-bg="#{hex}"]{))
      expect(described_class.stylesheet).to include("--theme-bg:#{hex};")
    end

    it "carries an accent preview rule for each literal accent" do
      hex = described_class::ACCENTS.first

      expect(described_class.stylesheet).to include(%([data-preview-accent="#{hex}"]{))
      expect(described_class.stylesheet).to include("--theme-accent:#{hex};")
    end

    it "carries a none rule for the background, falling back to the neutral surface" do
      expect(described_class.stylesheet).to include(%([data-preview-bg="none"]{))
    end

    it "never carries an accent none rule, because the accent has no empty state" do
      expect(described_class.stylesheet).not_to include(%([data-preview-accent="none"]))
    end

    it "pre-bakes the shared accent rule for each literal accent" do
      described_class::ACCENTS.each do |hex|
        expect(described_class.stylesheet).to include(Branding::PreviewSheet.accent_rule(hex))
      end
    end
  end

  describe ".stylesheet_digest" do
    it "is short enough to travel in a URL" do
      expect(described_class.stylesheet_digest.length).to eq(StylesheetProducer::DIGEST_LENGTH)
    end
  end
end
