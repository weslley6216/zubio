require "rails_helper"

RSpec.describe Branding::Tones do
  describe "#options" do
    backgrounds = Branding::Palette.swatches + %w[#0000FF #767676]
    hues = (0...360).step(30).to_a + [ described_class::NEUTRAL ]

    backgrounds.each do |background|
      hues.each do |hue|
        it "offers at least one valid accent for hue #{hue} over #{background}" do
          tones = described_class.new(role: :brand_600, background: background)

          expect(tones.options(hue)).not_to be_empty
        end
      end
    end

    it "every option passes 4.5:1 against its own foreground and 3:1 against the background" do
      tones = described_class.new(role: :brand_600, background: "#16324A")

      tones.options(210).each do |hex|
        scale = Branding::ColorScale.new(hex)

        expect(scale.contrast_against_foreground).to be >= Branding::ColorScale::MIN_CONTRAST
        expect(scale.contrast_against(Branding::ColorScale.new("#16324A"))).to be >= Branding::ColorScale::MIN_NON_TEXT_CONTRAST
      end
    end

    it "excludes the red that fails over a blue background, but keeps a valid red" do
      tones = described_class.new(role: :brand_600, background: "#0000FF")

      expect(tones.options(0)).not_to include("#FF0000")
      expect(tones.options(0)).not_to be_empty
    end
  end

  describe "#nearest_valid" do
    it "returns a valid tone of the same hue, different from the invalid hex" do
      tones = described_class.new(role: :brand_600, background: "#0000FF")

      result = tones.nearest_valid("#FF0000")

      expect(tones.valid?(result)).to be true
      expect(Branding::ColorScale.new(result).hue).to be_within(1).of(Branding::ColorScale.new("#FF0000").hue)
      expect(result).not_to eq("#FF0000")
    end

    it "returns the exact hex unchanged when it is already valid" do
      tones = described_class.new(role: :brand_600, background: "#16324A")

      expect(tones.nearest_valid("#F0617A")).to eq("#F0617A")
    end

    it "lands on one of the tones offered for the hex's own hue, even when that hue is fractional" do
      tones = described_class.new(role: :brand_600, background: "#F6EEF2")

      result = tones.nearest_valid("#F0617A")

      expect(result).not_to eq("#F0617A")
      expect(tones.options(described_class.hue_of("#F0617A"))).to include(result)
    end
  end

  describe ".hue_of" do
    it "rounds a fractional hue to the whole degree the hue bar offers" do
      expect(described_class.hue_of("#F0617A")).to eq(Branding::ColorScale.new("#F0617A").hue.round)
    end

    it "answers neutral for a gray" do
      expect(described_class.hue_of("#767676")).to eq(described_class::NEUTRAL)
    end
  end

  describe "role brand_background" do
    it "accepts a light tone that reads with text" do
      tones = described_class.new(role: :brand_background)

      expect(tones.valid?("#F6EEF2")).to be true
    end

    it "rejects a mid-luminance tone that fails the text contrast, with no stands-out rule involved" do
      tones = described_class.new(role: :brand_background)

      expect(tones.valid?("#808080")).to be false
    end

    it "rejects pure white, whose generated card is white too" do
      tones = described_class.new(role: :brand_background)

      expect(tones.valid?("#FFFFFF")).to be false
    end

    it "accepts a pink tint that the card stands out over" do
      tones = described_class.new(role: :brand_background)

      expect(tones.valid?("#F6EEF2")).to be true
    end

    it "keeps every curated background valid" do
      tones = described_class.new(role: :brand_background)

      Branding::Palette::BACKGROUNDS.each do |background|
        expect(tones.valid?(background)).to be true
      end
    end

    it "offers no neutral tone the card would vanish on" do
      tones = described_class.new(role: :brand_background)

      options = tones.options(described_class::NEUTRAL)

      expect(options).not_to be_empty
      options.each { |hex| expect(tones.separates_card?(hex)).to be true }
    end

    it "offers no tinted tone the card would vanish on" do
      tones = described_class.new(role: :brand_background)

      options = tones.options(330)

      expect(options).not_to be_empty
      options.each { |hex| expect(tones.separates_card?(hex)).to be true }
    end

    it "drops the pale yellow the card would vanish on, keeping the next one" do
      tones = described_class.new(role: :brand_background)

      options = tones.options(60)

      expect(options).to include("#F3F3E2")
      expect(options).not_to include("#FBFBDA")
    end

    it "adjusts an ivory to the pale tone beside it, not to a vivid yellow of similar luminance" do
      tones = described_class.new(role: :brand_background)

      result = tones.nearest_valid("#FFFFF0")

      expect(result).to eq("#F3F3E2")
    end

    it "adjusts white to a valid near tone" do
      tones = described_class.new(role: :brand_background)

      result = tones.nearest_valid("#FFFFFF")

      expect(result).not_to eq("#FFFFFF")
      expect(tones.valid?(result)).to be true
    end
  end

  describe "role panel" do
    it "keeps every curated panel color valid" do
      tones = described_class.new(role: :panel)

      Branding::Palette::PANEL.each { |hex| expect(tones.valid?(hex)).to be true }
    end

    it "rejects a mid-luminance gray that fails the text contrast" do
      tones = described_class.new(role: :panel)

      expect(tones.valid?("#808080")).to be false
    end

    it "adjusts the gray to a valid near tone" do
      tones = described_class.new(role: :panel)

      result = tones.nearest_valid("#808080")

      expect(result).not_to eq("#808080")
      expect(tones.valid?(result)).to be true
    end
  end

  describe "a nil background" do
    it "falls back to the neutral surface-2, matching an empty string background" do
      with_nil = described_class.new(role: :brand_600, background: nil)
      with_blank = described_class.new(role: :brand_600, background: "")

      expect(with_nil.valid?("#F0617A")).to eq(with_blank.valid?("#F0617A"))
    end
  end
end
