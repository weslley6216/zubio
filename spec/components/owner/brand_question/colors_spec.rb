require "rails_helper"

RSpec.describe Components::Owner::BrandQuestion::Colors, type: :component do
  let(:tenant) { build(:tenant, name: "Barbearia do Zé") }

  it "asks about the page colors with the suggestions subtitle, when suggesting from the logo" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), suggest_combos: true))

    expect(html).to include(described_class::TITLE)
    expect(html).to include(described_class::SUGGEST_SUBTITLE)
  end

  it "asks about the page colors with the plain subtitle, outside onboarding" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant)))

    expect(html).to include(described_class::TITLE)
    expect(html).to include(described_class::SUBTITLE)
    expect(html).not_to include(described_class::SUGGEST_SUBTITLE)
  end

  it "offers three logo combinations when suggesting from the logo" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), suggest_combos: true)))

    expect(document.at_css("turbo-frame#color-combos")).to be_present
  end

  it "offers a way to pick other colors, revealing the background and accent groups" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), suggest_combos: true)))

    expect(document.at_css(%([data-reveal-colors]))).to be_present
    expect(document.at_css(%([data-color-detail]))).to be_present
  end

  it "wires the reveal button and the combo cards to the color controller" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), suggest_combos: true)))

    expect(document.at_css(%([data-reveal-colors]))["data-action"]).to eq("click->color-swatch#reveal")
    combos_block = document.at_css(%([data-combos]:has(turbo-frame)))
    expect(combos_block["data-action"]).to eq("change->color-swatch#choose")
  end

  it "keeps the background and accent groups directly visible, with no combos, outside onboarding" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant))))

    expect(document.at_css("turbo-frame#color-combos")).to be_nil
    expect(document.at_css(%([data-reveal-colors]))).to be_nil
    expect(document.at_css(%([data-color-detail]))).to be_nil
    expect(document.css("fieldset").map { |node| node["aria-label"] }).to include(described_class::BACKGROUND_LABEL, described_class::ACCENT_LABEL)
  end

  it "keeps the background and accent groups, each labelled, with no support-color group" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant)))

    expect(html).to include(%(<fieldset aria-label="#{described_class::BACKGROUND_LABEL}"))
    expect(html).to include(%(<fieldset aria-label="#{described_class::ACCENT_LABEL}"))
    expect(html).not_to include("Cor de apoio")
  end

  it "reads the stored background and accent colors back into their groups" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant, background_hex: "#1F4D3A", accent_hex: "#F2B33D")))

    expect(html).to include(%(value="#1F4D3A" checked))
    expect(html).to include(%(value="#F2B33D" checked))
  end

  it "marks no background radio when the stored background is nil" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant, background_hex: nil, accent_hex: "#F2B33D"))))

    background_fieldset = document.css("fieldset").find { |node| node["aria-label"] == described_class::BACKGROUND_LABEL }
    expect(background_fieldset.css(%(input[name="branding[background_hex]"][checked]))).to be_empty
  end

  it "mirrors the public page in the preview: emblem, name, prompt, two generic service cards and the book button" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), suggest_combos: true))

    expect(html).to include(Components::Owner::Onboarding::Preview::PREVIEW_PROMPT)
    expect(html).to include(tenant.name)
    expect(html.scan(Components::Owner::Onboarding::Preview::PREVIEW_SERVICE_NAME).size).to eq(4)
    expect(html).to include(Components::Owner::Onboarding::Preview::PREVIEW_BOOK)
    expect(html).not_to include("Corte + barba")
  end

  it "holds a hidden logo slot beside the preview emblem's initial, for the JS to reveal once a logo lands" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), suggest_combos: true)))

    slot = document.at_css("[data-color-swatch-target='preview'] [data-brand-logo-slot]")
    expect(slot.name).to eq("img")
    expect(slot.key?("hidden")).to be(true)
    expect(document.at_css("[data-color-swatch-target='preview'] [data-brand-initial]")).to be_present
  end

  it "labels the preview above the panel" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), suggest_combos: true)))

    label = document.at_xpath(".//*[normalize-space(text())='#{Components::Owner::Onboarding::Preview::PREVIEW_LABEL}']")
    expect(label).to be_present
    expect(label.at_xpath("following::*[contains(text(), '#{Components::Owner::Onboarding::Preview::PREVIEW_PROMPT}')]")).to be_present
  end

  it "drives the live preview from the color controller" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant)))

    expect(html).to include(%(data-controller="color-swatch"))
    expect(html).to include("data-color-swatch-target=\"preview\"")
    expect(html).to include("data-preview-bg")
    expect(html).to include("data-preview-accent")
  end

  it "falls back to the none background in the preview when there is no stored background" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant, background_hex: nil, accent_hex: "#F2B33D")))

    expect(html).to include(%(data-preview-bg="none"))
  end

  it "surfaces the background and accent errors beside their own group" do
    branding = build(:branding, tenant: tenant, background_hex: "#16324A", accent_hex: "#1E3A55")
    branding.valid?

    html = render_phlex(described_class.new(tenant: tenant, branding: branding))

    expect(html).to include("text-danger")
  end

  it "sizes the question title to the canvas 26px" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant))))

    expect(document.at_css("h1")["class"]).to include("text-[26px]")
  end

  describe "the Fundo/Destaque tabs, gated by one_at_a_time (DE01-74)" do
    it "renders the Fundo/Destaque tab bar under the flag" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), one_at_a_time: true)))

      tabs = document.at_css("[data-color-tabs]")
      expect(tabs["class"]).to include("journey:hidden")
      expect(tabs.css("button").map(&:text)).to eq([ described_class::BACKGROUND_LABEL, described_class::ACCENT_LABEL ])
    end

    it "tags each group with its tab under the flag" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), one_at_a_time: true)))

      expect(document.at_css(%([data-color-tab="background_hex"]))["class"].split).to contain_exactly("journey:block")
      expect(document.at_css(%([data-color-tab="accent_hex"]))["class"].split).to contain_exactly("journey:block", "hidden")
    end

    it "threads the flag into both swatch groups" do
      branding = build(:branding, tenant: tenant, background_hex: "#123456", accent_hex: "#F0617A")

      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: branding, one_at_a_time: true)))

      first_swatch = document.at_css(%([data-color-tab="background_hex"] [data-swatch-row] [data-swatch]))
      expect(first_swatch["data-swatch"]).to eq("#123456")
      expect(first_swatch.parent.at_css("input[type=radio]").key?("checked")).to be(true)
    end

    it "keeps the stacked groups and no tab bar without the flag" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant))))

      expect(document.at_css("[data-color-tabs]")).to be_nil
      expect(document.at_css("[data-color-tab]")).to be_nil
      expect(document.css("fieldset").map { |node| node["aria-label"] }).to include(described_class::BACKGROUND_LABEL, described_class::ACCENT_LABEL)
    end
  end
end
