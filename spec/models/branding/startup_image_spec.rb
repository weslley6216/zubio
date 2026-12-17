require "rails_helper"

RSpec.describe Branding::StartupImage do
  let(:colors) { { gradient: [ "#000000", "#000000", "#000000" ], ink: "#ffffff", muted: "#787878" } }
  let(:device) { { width: 390, height: 844, ratio: 3 } }

  it "sets the client title at the width drawn on the approved board" do
    png = described_class.new(**device, **colors, logo: nil, title: "Barbearia 2K").to_png

    _left, _top, width, _height = Vips::Image.new_from_buffer(png, "").find_trim(background: [ 0, 0, 0 ])
    expect(width).to be_within(12).of(268 * 1170 / 438)
  end

  it "sets the owner title larger, at the width drawn on the approved board" do
    png = described_class.new(**device, **colors, logo: nil, title: "Agenda", title_size: described_class::OWNER_TITLE_SIZE).to_png

    _left, _top, width, _height = Vips::Image.new_from_buffer(png, "").find_trim(background: [ 0, 0, 0 ])
    expect(width).to be_within(12).of(209 * 1170 / 438)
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
    marked = described_class.new(**device, **colors, logo: nil, title: "<b>Cut</b>&Co").to_png

    plain_width = Vips::Image.new_from_buffer(plain, "").find_trim(background: [ 0, 0, 0 ])[2]
    marked_width = Vips::Image.new_from_buffer(marked, "").find_trim(background: [ 0, 0, 0 ])[2]
    expect(marked_width).to be > plain_width * 3
  end

  it "shrinks and wraps a long name inside the screen" do
    png = described_class.new(**device, **colors, logo: nil, title: "Studio Aurora Beauty and Wellness Center").to_png

    left, _top, width, height = Vips::Image.new_from_buffer(png, "").find_trim(background: [ 0, 0, 0 ])
    expect(left).to be >= 80
    expect(left + width).to be <= 1090
    expect(height).to be_between(150, 330)
  end

  it "breaks a long name into lines of similar length instead of leaving one word alone" do
    png = described_class.new(**device, **colors, logo: nil, title: nil, subtitle: "Studio Aurora Beauty and Care Spa").to_png

    image = Vips::Image.new_from_buffer(png, "")
    _left, top, _width, height = image.find_trim(background: [ 0, 0, 0 ])
    line_widths = [ top, top + (height * 2 / 3) ].map { |line| image.crop(0, line, 1170, height / 3).find_trim(background: [ 0, 0, 0 ])[2] }
    expect(line_widths.min).to be > line_widths.max * 0.6
  end

  it "breaks a single word wider than the screen" do
    png = described_class.new(**device, **colors, logo: nil, title: "Barbeariacabeleireiroesteticaespecial").to_png

    left, _top, width, _height = Vips::Image.new_from_buffer(png, "").find_trim(background: [ 0, 0, 0 ])
    expect(left).to be >= 80
    expect(left + width).to be <= 1090
  end

  it "runs the gradient from the top left to the bottom right through the middle colour" do
    png = described_class.new(**device, **colors.merge(gradient: [ "#102030", "#203040", "#506070" ]), logo: nil, title: nil).to_png

    image = Vips::Image.new_from_buffer(png, "")
    expect(image.getpoint(0, 0)).to eq([ 16, 32, 48 ])
    expect(image.getpoint(585, 1266)).to eq([ 32, 48, 64 ])
    expect(image.getpoint(1169, 2531)).to eq([ 80, 96, 112 ])
  end

  it "blends the soft edges of the logo with the gradient behind it" do
    logo = (Vips::Image.black(300, 300, bands: 3) + 255).bandjoin(0).cast(:uchar).copy(interpretation: :srgb)

    png = described_class.new(**device, **colors.merge(gradient: [ "#102030", "#203040", "#506070" ]), logo: logo, title: nil).to_png

    expect(Vips::Image.new_from_buffer(png, "").getpoint(585, 1266)).to eq([ 32, 48, 64 ])
  end

  it "is only the background when there is nothing to draw" do
    png = described_class.new(**device, **colors, logo: nil, title: nil).to_png

    expect(Vips::Image.new_from_buffer(png, "").max).to eq(0)
  end
end
