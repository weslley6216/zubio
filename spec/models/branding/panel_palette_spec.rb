require "rails_helper"

RSpec.describe Branding::PanelPalette do
  describe "#neutrals" do
    it "tints the light neutrals toward a warm brand color" do
      palette = Branding::PanelPalette.new(Branding::ColorScale.new("#B58128"))

      expect(palette.neutrals(:light).values).to eq(%w[#f7f6f3 #ffffff #fafaf8 #f3f2ee #ece8e3 #dcd7cd #1c1913 #817661 #afa28c])
    end

    it "tints the dark neutrals toward the same warm brand color" do
      palette = Branding::PanelPalette.new(Branding::ColorScale.new("#B58128"))

      expect(palette.neutrals(:dark).values).to eq(%w[#12100d #201d16 #27221b #2f2a21 #373026 #4b4334 #f2f0ec #b6aa96 #93856c])
    end

    it "tints the light neutrals toward a blue panel color" do
      palette = Branding::PanelPalette.new(Branding::ColorScale.new("#1D4ED8"))

      expect(palette.neutrals(:light).values).to eq(%w[#f5f5f8 #ffffff #f9f9fb #f0f1f5 #e7e9ef #d4d7e1 #161920 #6d7691 #9ca3b9])
    end

    it "tints the light neutrals toward a pink panel color" do
      palette = Branding::PanelPalette.new(Branding::ColorScale.new("#F9C5D9"))

      expect(palette.neutrals(:light).values).to eq(%w[#f8f5f6 #ffffff #fbf9fa #f5f0f2 #efe7ea #e1d5d9 #20171a #916e7b #b99ba7])
    end

    it "keeps each tinted tone within 0.005 of the original neutral's luminance" do
      palette = Branding::PanelPalette.new(Branding::ColorScale.new("#B58128"))

      Branding::PanelPalette::PRODUCT_NEUTRALS[:light].each do |name, hex|
        tinted = palette.neutrals(:light).fetch(name)

        expect((Branding::ColorScale.luminance_of(tinted) - Branding::ColorScale.luminance_of(hex)).abs).to be <= 0.005
      end
    end

    it "returns the product neutrals untouched for an achromatic panel color" do
      palette = Branding::PanelPalette.new(Branding::ColorScale.new("#767676"))

      expect(palette.neutrals(:light)).to eq(Branding::PanelPalette::PRODUCT_NEUTRALS[:light])
      expect(palette.neutrals(:dark)).to eq(Branding::PanelPalette::PRODUCT_NEUTRALS[:dark])
    end
  end
end
