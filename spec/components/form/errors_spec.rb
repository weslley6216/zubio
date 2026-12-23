require "rails_helper"

RSpec.describe Components::Form::Errors, type: :component do
  it "stays silent when there are no messages" do
    html = render_phlex(described_class.new(messages: []))

    expect(html).to be_empty
  end

  it "paints the messages with the default class when none is given" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(messages: [ "Campo obrigatório" ])))

    paragraph = document.at_css("p")
    expect(paragraph.text).to eq("Campo obrigatório")
    expect(paragraph["class"].split).to eq(%w[mt-1 text-sm text-danger])
  end

  it "replaces the default class with the one the screen gives it" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(messages: [ "Campo obrigatório" ], class_name: "text-[12px] text-danger")))

    paragraph = document.at_css("p")
    expect(paragraph["class"].split).to eq(%w[text-[12px] text-danger])
  end
end
