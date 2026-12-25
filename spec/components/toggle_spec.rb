require "rails_helper"

RSpec.describe Components::Toggle, type: :component do
  it "draws a 52px pill with a sliding thumb off the brand track" do
    html = described_class.new.call

    expect(html).to include("w-[52px]")
    expect(html).to include("has-checked:bg-(--theme-accent)")
    expect(html).to include("peer-checked:translate-x-[26px]")
  end

  it "draws the larger 50px pill when asked for it" do
    html = described_class.new(size: :large).call

    expect(html).to include("w-[50px]")
    expect(html).to include("peer-checked:translate-x-5")
    expect(html).not_to include("w-[52px]")
  end

  it "forwards name, value, checked and id to a screen-reader-only checkbox" do
    html = described_class.new(name: "schedule_exception[attends]", value: "1", checked: true, id: "schedule_exception_attends").call

    checkbox = Nokogiri::HTML5.fragment(html).at_css("input")
    expect(checkbox["type"]).to eq("checkbox")
    expect(checkbox["class"]).to include("peer", "sr-only")
    expect(checkbox["name"]).to eq("schedule_exception[attends]")
    expect(checkbox["value"]).to eq("1")
    expect(checkbox["checked"]).to be_truthy
    expect(checkbox["id"]).to eq("schedule_exception_attends")
  end

  it "leaves an unchecked toggle without the checked attribute" do
    html = described_class.new(checked: false).call

    expect(Nokogiri::HTML5.fragment(html).at_css("input")["checked"]).to be_falsey
  end

  it "forwards data attributes so a consumer can wire its own behavior" do
    html = described_class.new(data: { action: "change->onboarding#toggleBreak", onboarding_target: "breakToggle" }).call

    checkbox = Nokogiri::HTML5.fragment(html).at_css("input")
    expect(checkbox["data-action"]).to eq("change->onboarding#toggleBreak")
    expect(checkbox["data-onboarding-target"]).to eq("breakToggle")
  end
end
