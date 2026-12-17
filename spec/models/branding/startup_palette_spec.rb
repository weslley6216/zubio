require "rails_helper"

RSpec.describe Branding::StartupPalette do
  it "passes through the business background, darker at the start and lighter at the end" do
    background = Branding::ColorScale.new("#16324A")

    start, middle, finish = described_class.new(background).gradient

    expect(middle).to eq("#16324A")
    expect(Branding::ColorScale.luminance_of(start)).to be < background.luminance
    expect(Branding::ColorScale.luminance_of(finish)).to be > background.luminance
  end

  it "starts on a light background and deepens it at the end" do
    background = Branding::ColorScale.new("#F3E3DA")

    start, middle, finish = described_class.new(background).gradient

    expect(start).to eq("#F3E3DA")
    expect(Branding::ColorScale.luminance_of(middle)).to be > background.luminance
    expect(Branding::ColorScale.luminance_of(finish)).to be < background.luminance
  end

  it "keeps both inks legible over every stop, whatever the background" do
    failures = %w[#16324A #F3E3DA #000000 #FFFFFF #F0617A #2F6FEB #C0392B #F2B33D #767676 #7E22CE].flat_map do |hex|
      palette = described_class.new(Branding::ColorScale.new(hex))
      palette.gradient.product([ palette.ink, palette.muted ]).filter_map do |stop, ink|
        contrast = Branding::ColorScale.new(ink).contrast_against(Branding::ColorScale.new(stop))
        [ hex, stop, ink, contrast.round(2) ] if contrast < Branding::ColorScale::MIN_CONTRAST
      end
    end

    expect(failures).to eq([])
  end
end
