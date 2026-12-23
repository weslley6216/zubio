require "rails_helper"

RSpec.describe Components::Form::AccentSwatches, type: :component do
  it "shows the tone advice when told the accents were adjusted" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tones: Branding::Palette::ACCENTS, selected: "#F0617A", advise: true)))

    advice = document.at_css(%([data-accent-advice]))
    expect(advice).to be_present
    expect(advice.text).to eq(described_class::ADVICE_MESSAGE)
  end

  it "says nothing about an adjustment by default" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tones: Branding::Palette::ACCENTS, selected: "#F0617A")))

    expect(document.at_css(%([data-accent-advice]))).to be_nil
  end
end
