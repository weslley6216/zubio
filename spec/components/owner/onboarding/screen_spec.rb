require "rails_helper"

RSpec.describe Components::Owner::Onboarding::Screen, type: :component do
  it "carries the group and the counter in the header" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 3, total: 5, primary: "Continuar").call { "corpo" }

    expect(html).to include("Sua marca")
    expect(html).to include("3 de 5")
  end

  it "fills one bar segment per answered question and leaves the rest empty" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 4, total: 5, primary: "Continuar").call { "corpo" }

    segments = Nokogiri::HTML5.fragment(html).css("[data-progress-bar] > div")
    expect(segments.length).to eq(5)
    expect(segments.take(4).map { |segment| segment["class"] }).to all(include("bg-(--theme-accent)"))
    expect(segments.last["class"]).to include("bg-line")
  end

  it "fills the answered bar segments in the Zubio color when asked" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 4, total: 5, primary: "Continuar", platform_bar: true).call { "corpo" }

    segments = Nokogiri::HTML5.fragment(html).css("[data-progress-bar] > div")
    expect(segments.take(4).map { |segment| segment["class"] }).to all(include("bg-zubio"))
    expect(segments.take(4).map { |segment| segment["class"] }).to all(satisfy { |classes| !classes.include?("bg-(--theme-accent)") })
    expect(segments.last["class"]).to include("bg-line")
  end

  it "paints the primary button in the accent color by default" do
    html = described_class.new(section: "name", group: "Sua marca", position: 2, total: 5, primary: "Continuar").call { "corpo" }

    primary = Nokogiri::HTML5.fragment(html).at_css("button[data-action='onboarding#next']")
    expect(primary["class"].split).to include("bg-(--theme-accent)", "text-(--theme-on-accent)", "min-h-13", "rounded-xl")
    expect(primary["class"].split).not_to include("bg-zubio")
  end

  it "paints the primary button in the Zubio color when asked" do
    html = described_class.new(section: "colors", group: "Sua marca", position: 1, total: 5, primary: "Continuar", platform_primary: true).call { "corpo" }

    primary = Nokogiri::HTML5.fragment(html).at_css("button[data-action='onboarding#next']")
    expect(primary["class"].split).to include("bg-zubio", "text-on-zubio", "text-[16px]", "leading-[normal]")
    expect(primary["class"].split).not_to include("bg-(--theme-accent)")
  end

  it "narrows the body and footer gutter to the T1 20px when asked" do
    html = described_class.new(section: "colors", group: "Sua marca", position: 1, total: 5, primary: "Continuar", gutter: :t1).call { "corpo" }

    document = Nokogiri::HTML5.fragment(html)
    expect(document.at_css("section > div:nth-child(3)")["class"].split).to include("px-5")
    expect(document.at_css("button[data-action='onboarding#next']").parent["class"].split).to include("px-5", "pb-6")
    expect(document.at_css("button[data-action='onboarding#next']").parent["class"].split).not_to include("pt-3")
  end

  it "keeps the regular 24px gutter by default" do
    html = described_class.new(section: "name", group: "Sua marca", position: 2, total: 5, primary: "Continuar").call { "corpo" }

    document = Nokogiri::HTML5.fragment(html)
    expect(document.at_css("section > div:nth-child(3)")["class"].split).to include("px-6")
    expect(document.at_css("button[data-action='onboarding#next']").parent["class"].split).to include("px-6", "pt-3", "pb-5")
  end

  it "anchors a next button by default" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 3, total: 5, primary: "Continuar").call { "corpo" }

    expect(html).to include("onboarding#next")
    expect(html).not_to include(%(type="submit"))
  end

  it "anchors a submit when asked" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 3, total: 5, primary: "Continuar", submit: true).call { "corpo" }

    expect(html).to include(%(type="submit"))
  end

  it "offers a secondary text button when given one" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 3, total: 5, primary: "Continuar", secondary: "Pular por enquanto").call { "corpo" }

    expect(html).to include("Pular por enquanto")
  end

  it "offers no secondary text button when not given one" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 3, total: 5, primary: "Continuar").call { "corpo" }

    expect(html).to include("Continuar")
    expect(html).not_to include("Pular por enquanto")
  end

  it "yields the body between header and footer" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 3, total: 5, primary: "Continuar").call { "meu corpo" }

    expect(html).to include("meu corpo")
  end

  it "hides the section when asked, so the client can reveal only the open question" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 3, total: 5, primary: "Continuar", hidden: true).call { "corpo" }

    expect(Nokogiri::HTML5.fragment(html).at_css(%([data-onboarding-target="section"])).key?("hidden")).to be(true)
  end

  it "shows the section by default" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 3, total: 5, primary: "Continuar").call { "corpo" }

    expect(Nokogiri::HTML5.fragment(html).at_css(%([data-onboarding-target="section"]))["hidden"]).to be_nil
  end

  it "names the icon-only back button for assistive tech and for clicking it by name" do
    html = described_class.new(section: "logo", group: "Sua marca", position: 3, total: 5, primary: "Continuar").call { "corpo" }

    expect(Nokogiri::HTML5.fragment(html).at_css(%([data-onboarding-target="back"]))["aria-label"]).to eq("Voltar")
  end
end
