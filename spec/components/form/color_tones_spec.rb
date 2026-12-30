require "rails_helper"

RSpec.describe Components::Form::ColorTones, type: :component do
  it "names the turbo frame by the role" do
    board = Branding::Tones.new(role: :accent_hex, background: "#16324A").board("#F0617A")

    html = render_phlex(described_class.new(role: :accent_hex, background: "#16324A", board: board))

    expect(Nokogiri::HTML5.fragment(html).at_css("turbo-frame#tones-accent_hex")).to be_present
  end

  it "renders twelve tone groups, the neutral last" do
    board = Branding::Tones.new(role: :accent_hex, background: "#16324A").board

    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(role: :accent_hex, background: "#16324A", board: board)))

    groups = document.css("[data-tone-group]")
    expect(groups.map { |group| group["data-tone-group"] }).to eq(Branding::Tones::HUES.map(&:to_s) + [ "neutral" ])
  end

  it "hides every group except the active hue" do
    board = Branding::Tones.new(role: :accent_hex, background: "#16324A").board("#F0617A")

    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(role: :accent_hex, background: "#16324A", board: board)))

    active_group = document.at_css(%([data-tone-group="#{board.active_hue}"]))
    other_group = document.css("[data-tone-group]").find { |group| group["data-tone-group"] != board.active_hue.to_s }
    expect(active_group.key?("hidden")).to be(false)
    expect(other_group.key?("hidden")).to be(true)
  end

  it "stamps an integer data-step on every tone and the current step on the wrapper" do
    board = Branding::Tones.new(role: :accent_hex, background: "#16324A").board("#F0617A")

    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(role: :accent_hex, background: "#16324A", board: board)))

    tone = document.at_css(%([data-tone-group="#{board.active_hue}"] [data-tone]))
    expect(tone["data-step"]).to match(/\A\d\z/)
    expect(document.at_css("turbo-frame")["data-current-step"]).to eq(board.current_step.to_s)
  end

  it "says which color the tones were drawn for, even when the marked tone was adjusted" do
    board = Branding::Tones.new(role: :accent_hex, background: "#0000FF").board("#ff0000")

    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(role: :accent_hex, background: "#0000FF", board: board)))

    expect(document.at_css("link")["data-reference"]).to eq("#FF0000")
    expect(document.at_css("input[checked]")["value"]).not_to eq("#FF0000")
  end

  it "marks exactly the board's selected tone" do
    board = Branding::Tones.new(role: :accent_hex, background: "#16324A").board("#F0617A")

    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(role: :accent_hex, background: "#16324A", board: board)))

    checked = document.css(%(input[type="radio"][checked]))
    expect(checked.size).to eq(1)
    expect(checked.first["value"]).to eq(board.selected)
  end

  it "shows the advice message when the board advises an adjustment" do
    board = Branding::Tones.new(role: :accent_hex, background: "#0000FF").board("#FF0000")

    html = render_phlex(described_class.new(role: :accent_hex, background: "#0000FF", board: board))

    expect(Nokogiri::HTML5.fragment(html).at_css("[data-tone-advice]")).to be_present
  end

  it "shows no advice message when the board does not advise an adjustment" do
    board = Branding::Tones.new(role: :accent_hex, background: "#16324A").board("#F0617A")

    html = render_phlex(described_class.new(role: :accent_hex, background: "#16324A", board: board))

    expect(Nokogiri::HTML5.fragment(html).at_css("[data-tone-advice]")).to be_nil
  end

  it "links the combined role+background swatch sheet, not the colors one" do
    board = Branding::Tones.new(role: :accent_hex, background: "#16324A").board("#F0617A")

    html = render_phlex(described_class.new(role: :accent_hex, background: "#16324A", board: board))

    href = Nokogiri::HTML5.fragment(html).at_css("link[rel=stylesheet]")["href"]
    expect(href).to eq("/swatches.css?bg=%2316324A&hex=%23F0617A&role=accent_hex")
  end
end
