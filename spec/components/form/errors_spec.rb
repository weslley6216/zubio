require "rails_helper"

RSpec.describe Components::Form::Errors, type: :component do
  it "stays silent when there are no messages" do
    html = render_phlex(described_class.new(messages: []))

    expect(html).to be_empty
  end

  it "paints the message with the icon and the danger tone by default" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(messages: [ "Campo obrigatório" ])))

    paragraph = document.at_css("p")
    expect(paragraph["class"].split).to eq(%w[mt-[7px] flex items-center gap-1.5 text-[13px] font-bold leading-[1.4] text-danger])
    expect(paragraph.at_css("svg[data-icon='circle-alert']")).to be_present
    expect(paragraph.xpath("text()").text).to eq("Campo obrigatório")
  end

  it "wears the on-card danger role when the context is the client card" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(messages: [ "Campo obrigatório" ], tone: :on_card)))

    paragraph = document.at_css("p")
    expect(paragraph["class"].split).to include("text-(--theme-danger-on-card)")
  end

  it "carries the id so a field can describe itself by it" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(messages: [ "Campo obrigatório" ], id: "name_error")))

    expect(document.at_css("p")["id"]).to eq("name_error")
  end

  it "replaces the default class with the one the screen gives it" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(messages: [ "Campo obrigatório" ], class_name: "text-[12px] text-danger")))

    paragraph = document.at_css("p")
    expect(paragraph["class"].split).to eq(%w[text-[12px] text-danger])
    expect(paragraph.at_css("svg[data-icon='circle-alert']")).to be_present
  end
end
