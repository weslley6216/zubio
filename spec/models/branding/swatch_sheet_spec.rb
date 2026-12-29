require "rails_helper"

RSpec.describe Branding::SwatchSheet do
  describe ".param" do
    it "joins the hexes without the hash, in capitals" do
      expect(described_class.param(%w[#1e3a55 #F0617A])).to eq("1E3A55-F0617A")
    end
  end

  describe "#stylesheet" do
    it "paints each swatch addressable by its hex" do
      sheet = described_class.new("1E3A55-F0617A").stylesheet

      expect(sheet).to eq(%([data-swatch="#1E3A55"]{background:#1E3A55;color:#1E3A55}[data-swatch="#F0617A"]{background:#F0617A;color:#F0617A}))
    end

    it "drops any entry that is not a color, never echoing it" do
      sheet = described_class.new("1E3A55-fff;}body{background:red-ZZZ123").stylesheet

      expect(sheet).to eq(%([data-swatch="#1E3A55"]{background:#1E3A55;color:#1E3A55}))
    end

    it "stops at the most swatches a row can hold" do
      colors = Array.new(described_class::MAX_COLORS + 1) { |index| format("%06X", index) }.join("-")

      sheet = described_class.new(colors).stylesheet

      expect(sheet.scan("[data-swatch=").size).to eq(described_class::MAX_COLORS)
    end

    it "is empty when nothing is given" do
      expect(described_class.new(nil).stylesheet).to eq("")
    end
  end

  describe ".for_role" do
    it "returns nil for a role outside the known roles" do
      expect(described_class.for_role(role: "not_a_role", background: "#16324A")).to be_nil
    end

    it "returns nil when the background is given but outside the hex format" do
      expect(described_class.for_role(role: "accent_hex", background: "not-a-hex")).to be_nil
    end

    it "paints every valid tone of the role and background, plus its own preview-accent rule" do
      sheet = described_class.for_role(role: "accent_hex", background: "#16324A")
      tones = Branding::Tones.new(role: :accent_hex, background: "#16324A")

      tones.options_by_hue.values.flatten.uniq.each do |hex|
        expect(sheet.stylesheet).to include(%([data-swatch="#{hex}"]{background:#{hex};color:#{hex}}))
        expect(sheet.stylesheet).to include(Branding::PreviewSheet.accent_rule(hex))
      end
    end

    it "does not cap the tone family at the 24-swatch ceiling of the colors mode" do
      sheet = described_class.for_role(role: "accent_hex", background: "#16324A")
      tones = Branding::Tones.new(role: :accent_hex, background: "#16324A")

      expect(tones.options_by_hue.values.flatten.uniq.size).to be > described_class::MAX_COLORS
      expect(sheet.stylesheet.scan("[data-swatch=").size).to eq(tones.options_by_hue.values.flatten.uniq.size)
    end

    it "pairs each background tone with its own preview-bg rule" do
      sheet = described_class.for_role(role: "background_hex", background: nil)
      tones = Branding::Tones.new(role: :background_hex, background: nil)

      tones.options_by_hue.values.flatten.uniq.each { |hex| expect(sheet.stylesheet).to include(Branding::PreviewSheet.bg_rule(hex)) }
    end

    it "pairs each panel tone with its own preview-panel rule" do
      sheet = described_class.for_role(role: "panel", background: nil)
      tones = Branding::Tones.new(role: :panel, background: nil)

      tones.options_by_hue.values.flatten.uniq.each { |hex| expect(sheet.stylesheet).to include(Branding::PreviewSheet.panel_rule(hex)) }
    end

    it "pairs an extra hex outside the generated grid with its own swatch and preview rule too" do
      tones = Branding::Tones.new(role: :accent_hex, background: "#16324A")

      sheet = described_class.for_role(role: "accent_hex", background: "#16324A", extra: "#F0617A")

      expect(tones.options_by_hue.values.flatten.uniq).not_to include("#F0617A")
      expect(sheet.stylesheet).to include(%([data-swatch="#F0617A"]{background:#F0617A;color:#F0617A}))
      expect(sheet.stylesheet).to include(Branding::PreviewSheet.accent_rule("#F0617A"))
    end

    it "never duplicates the extra hex when it is already part of the generated grid" do
      tones = Branding::Tones.new(role: :accent_hex, background: "#16324A")
      already_offered = tones.options_by_hue.values.flatten.uniq.first

      sheet = described_class.for_role(role: "accent_hex", background: "#16324A", extra: already_offered)

      expect(sheet.stylesheet.scan(%([data-swatch="#{already_offered}"])).size).to eq(1)
    end

    it "returns nil when the extra hex is given but outside the hex format" do
      expect(described_class.for_role(role: "accent_hex", background: "#16324A", extra: "not-a-hex")).to be_nil
    end
  end
end
