require "rails_helper"

RSpec.describe Components::Platform::Emblem, type: :component do
  it "stamps the Zubio z on the fixed zubio scale for the header" do
    html = described_class.new(size: :header).call

    expect(html).to include(">z</span>")
    expect(html).to include("bg-zubio", "text-on-zubio")
  end

  it "grows the mark for the onboarding welcome" do
    expect(described_class.new(size: :onboarding).call).to include("h-13")
  end

  it "stays in the Zubio color on the onboarding, whatever the accent around it" do
    html = described_class.new(size: :onboarding).call

    expect(html).to include("bg-zubio", "text-on-zubio")
    expect(html).not_to include("brand-accent")
  end

  it "grows the mark to the login brand column, keeping the Zubio color" do
    html = described_class.new(size: :login).call

    expect(html).to include("h-16", "w-16", "rounded-[18px]", "text-[28px]")
    expect(html).to include("bg-zubio", "text-on-zubio")
    expect(html).to include(">z</span>")
  end
end
