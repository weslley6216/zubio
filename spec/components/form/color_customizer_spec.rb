require "rails_helper"

RSpec.describe Components::Form::ColorCustomizer, type: :component do
  it "renders Cor, the tones frame and the code field for the role" do
    board = Branding::Tones.new(role: :accent_hex, background: "#16324A").board("#F0617A")

    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(role: :accent_hex, background: "#16324A", board: board, attribute: :accent_hex, resolved: "#F0617A")))

    expect(document.at_css(%(input[name="hue-accent_hex"]))).to be_present
    expect(document.at_css("turbo-frame#tones-accent_hex")).to be_present
    code = document.at_css(%(input[name="branding[accent_hex_custom]"][data-code]))
    expect(code["value"]).to eq("#F0617A")
    cor_header = document.at_xpath(".//*[normalize-space(text())='Cor']")
    expect(cor_header.parent.next_element["class"]).to include("grid")
  end
end
