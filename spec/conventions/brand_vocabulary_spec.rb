require "rails_helper"

RSpec.describe "Brand color vocabulary is gone" do
  FORBIDDEN = /--(?:brand|secondary|on-brand)|\b(?:bg|text|border(?:-[trblxyse]{1,2})?|ring|ring-offset|inset-ring|outline|shadow|divide|decoration|placeholder|caret|accent|from|to|via|fill|stroke)-(?:brand|secondary)-|brand_secondary_600|\bbrand_600\b|\bbrand_background\b/

  it "leaves no removed color vocabulary in app or config" do
    offenders = Dir[Rails.root.join("{app,config}/**/*.{rb,js,css}")]
      .reject { |path| path.include?("/assets/builds/") }
      .select { |path| File.read(path).match?(FORBIDDEN) }

    expect(offenders.map { |path| Pathname.new(path).relative_path_from(Rails.root).to_s }).to be_empty
  end

  it "leaves none in the served tenant stylesheet" do
    expect(ActsAsTenant.without_tenant { Branding.platform_default.stylesheet }).not_to match(FORBIDDEN)
  end

  it "flags a probe that reintroduces the vocabulary" do
    expect("<div class=\"bg-brand-600\">".match?(FORBIDDEN)).to be true
    expect("--brand-ink: #000;".match?(FORBIDDEN)).to be true
  end

  it "flags the vocabulary behind every color utility" do
    utilities = %w[outline ring-offset shadow inset-shadow inset-ring drop-shadow text-shadow divide decoration placeholder caret accent border-t border-x]

    expect(utilities.map { |utility| "#{utility}-brand-600" }).to all(match(FORBIDDEN))
    expect(utilities.map { |utility| "#{utility}-secondary-600" }).to all(match(FORBIDDEN))
  end

  it "spares the secondary-button UI term and the theme/zubio vocabulary" do
    expect("SECONDARY_BUTTON_STYLE".match?(FORBIDDEN)).to be false
    expect("bg-(--theme-accent) text-zubio-100".match?(FORBIDDEN)).to be false
  end
end
