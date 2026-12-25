require "rails_helper"

RSpec.describe Components::ColorChip, type: :component do
  it "paints the brand chip with the chosen accent token, not the saved brand token" do
    html = described_class.new(attribute: :accent_hex, size: :small).call

    expect(html).to include("bg-(--theme-accent)")
    expect(html).not_to include("bg-brand-600")
  end

  it "paints the background chip with the theme background token" do
    html = described_class.new(attribute: :background_hex, size: :small).call

    expect(html).to include("bg-(--theme-bg)")
    expect(html).not_to include("bg-brand-600")
  end

  it "paints the secondary chip with the secondary token" do
    html = described_class.new(attribute: :brand_secondary_600, size: :small).call

    expect(html).to include("bg-secondary-600")
    expect(html).not_to include("bg-brand-600")
  end

  it "paints the panel chip with the panel token" do
    html = described_class.new(attribute: :panel_color, size: :small).call

    expect(html).to include("bg-(--panel)")
    expect(html).not_to include("bg-brand-600")
  end

  it "sizes a settings row chip at 32 by 32 with a soft corner" do
    html = described_class.new(attribute: :panel_color, size: :row).call

    expect(html).to include(described_class::SIZES.fetch(:row))
  end

  it "sizes the chip for a form readout or for a settings row" do
    small = described_class.new(attribute: :accent_hex, size: :small).call
    large = described_class.new(attribute: :accent_hex, size: :large).call

    expect(small).to include(described_class::SIZES.fetch(:small))
    expect(large).to include(described_class::SIZES.fetch(:large))
    expect(small).not_to include(described_class::SIZES.fetch(:large))
  end

  it "carries the data attributes its caller hands it" do
    html = described_class.new(attribute: :accent_hex, size: :small, data: { "color-swatch-target": "chip" }).call

    expect(html).to include(%(data-color-swatch-target="chip"))
  end

  it "refuses a color the brand does not store" do
    expect { described_class.new(attribute: :accent_600, size: :small).call }.to raise_error(KeyError)
  end
end
