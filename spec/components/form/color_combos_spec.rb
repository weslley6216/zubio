require "rails_helper"

RSpec.describe Components::Form::ColorCombos, type: :component do
  let(:combos) do
    [
      Branding::Combos::Combo.new(background: "#16324A", accent: "#F0617A", card: "#E7F0F8"),
      Branding::Combos::Combo.new(background: "#1E6FD0", accent: "#FFB400", card: "#DCE8FA"),
      Branding::Combos::Combo.new(background: "#F4F6F8", accent: "#1E6FD0", card: "#FFFFFF")
    ]
  end

  it "renders three combination cards inside the color-combos frame" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(combos: combos)))

    frame = document.at_css("turbo-frame#color-combos")
    expect(frame).to be_present
    expect(frame.css(%(input[type="radio"][name="combo"])).size).to eq(3)
  end

  it "carries each combination's background and accent for the form" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(combos: combos)))

    radios = document.css(%(input[type="radio"][name="combo"]))
    expect(radios.map { |radio| radio["data-background"] }).to eq(combos.map(&:background))
    expect(radios.map { |radio| radio["data-accent"] }).to eq(combos.map(&:accent))
  end

  it "checks the first combination by default" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(combos: combos)))

    radios = document.css(%(input[type="radio"][name="combo"]))
    expect(radios.first["checked"]).not_to be_nil
    expect(radios.drop(1).map { |radio| radio["checked"] }).to all(be_nil)
  end

  it "brings the swatch sheet that paints the three colors of each combination" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(combos: combos)))

    colors = combos.flat_map { |combo| [ combo.background, combo.accent, combo.card ] }
    expect(document.at_css("turbo-frame#color-combos link[rel=stylesheet]")["href"]).to eq("/swatches.css?colors=#{Branding::SwatchSheet.param(colors)}")
  end

  it "rings the selected card and leaves the rest borderless" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(combos: combos)))

    wrapper = document.css(%(input[type="radio"][name="combo"])).first.next_element
    expect(wrapper["class"].split).to include("peer-checked:border-ink", "border-transparent")
  end
end
