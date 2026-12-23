require "rails_helper"

RSpec.describe Branding::Combos do
  describe "#to_a" do
    it "returns three combinations whose background and accent are both valid by the theme rules" do
      combos = described_class.new(brand: "#1E6FD0").to_a

      expect(combos.size).to eq(3)
      combos.each do |combo|
        expect(Branding::Tones.new(role: :brand_background).valid?(combo.background)).to be true
        expect(Branding::Tones.new(role: :brand_600, background: combo.background).valid?(combo.accent)).to be true
      end
    end

    it "keeps the brand hue in the accent of a blue logo" do
      combos = described_class.new(brand: "#1E6FD0").to_a

      combos.each do |combo|
        hue = Branding::ColorScale.new(combo.accent).hue

        expect(hue).to be_within(40).of(210)
      end
    end

    it "offers three distinct backgrounds, from dark to light" do
      combos = described_class.new(brand: "#1E6FD0").to_a

      backgrounds = combos.map(&:background)
      luminances = backgrounds.map { |hex| Branding::ColorScale.new(hex).luminance }

      expect(backgrounds.uniq.size).to eq(3)
      expect(luminances).to eq(luminances.sort)
    end

    it "falls back to the suggestions the prototype draws, opening with the starting pair, when there is no brand color" do
      combos = described_class.new(brand: nil).to_a

      expect(combos.map { |combo| [ combo.background, combo.accent ] }).to eq(
        [ Branding::Palette::STARTING.values, [ "#2B1620", "#F0617A" ], [ "#F4F6F8", "#16324A" ] ]
      )
    end

    it "keeps every default suggestion valid by the theme rules" do
      combos = described_class.new(brand: nil).to_a

      expect(combos).to all(satisfy { |combo|
        Branding::Tones.new(role: :brand_background).valid?(combo.background) &&
          Branding::Tones.new(role: :brand_600, background: combo.background).valid?(combo.accent)
      })
    end

    it "writes every color in the casing the swatch sheet paints" do
      colors = [ nil, "#1e6fd0" ].flat_map { |brand| described_class.new(brand: brand).to_a.flat_map(&:to_h).flat_map(&:values) }

      expect(colors).to eq(colors.map(&:upcase))
    end

    it "falls back to the default suggestions for a greyscale logo" do
      with_brand = described_class.new(brand: nil).to_a
      greyscale = described_class.new(brand: "#8A8A8A").to_a

      expect(greyscale.map(&:background)).to eq(with_brand.map(&:background))
      expect(greyscale.map(&:accent)).to eq(with_brand.map(&:accent))
    end
  end
end
