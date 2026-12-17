require "rails_helper"

RSpec.describe Branding::StartupImage do
  let(:colors) { { background: [ 0, 0, 0 ], ink: [ 255, 255, 255 ], muted: [ 120, 120, 120 ] } }
  let(:device) { { width: 390, height: 844, ratio: 3 } }

  it "sets the title in the project font, at the width drawn on the approved board" do
    png = described_class.new(**device, **colors, logo: nil, title: "Agenda").to_png

    _left, _top, width, _height = Vips::Image.new_from_buffer(png, "").find_trim(background: [ 0, 0, 0 ])
    expect(width).to be_within(8).of(126 * 1170 / 584)
  end

  it "stacks the subtitle below the title in the muted ink" do
    png = described_class.new(**device, **colors, logo: nil, title: "Agenda", subtitle: "Barber Shop").to_png

    image = Vips::Image.new_from_buffer(png, "")
    _left, top, _width, height = image.find_trim(background: [ 0, 0, 0 ])
    expect(image.crop(0, top, 1170, 60).max).to eq(255)
    expect(image.crop(0, top + height - 30, 1170, 30).max).to eq(120)
  end

  it "draws markup characters in the name literally" do
    plain = described_class.new(**device, **colors, logo: nil, title: "Cut").to_png
    marked = described_class.new(**device, **colors, logo: nil, title: "<b>Cut</b> & Co").to_png

    plain_width = Vips::Image.new_from_buffer(plain, "").find_trim(background: [ 0, 0, 0 ])[2]
    marked_width = Vips::Image.new_from_buffer(marked, "").find_trim(background: [ 0, 0, 0 ])[2]
    expect(marked_width).to be > plain_width * 3
  end

  it "wraps a long name inside the screen" do
    png = described_class.new(**device, **colors, logo: nil, title: "Studio of Beauty and Wellness Saint Catherine Downtown").to_png

    left, _top, width, height = Vips::Image.new_from_buffer(png, "").find_trim(background: [ 0, 0, 0 ])
    expect(left).to be >= 100
    expect(left + width).to be <= 1070
    expect(height).to be > 100
  end

  it "is only the background when there is nothing to draw" do
    png = described_class.new(**device, **colors, logo: nil, title: nil).to_png

    expect(Vips::Image.new_from_buffer(png, "").max).to eq(0)
  end
end
