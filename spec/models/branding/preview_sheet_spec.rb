require "rails_helper"

RSpec.describe Branding::PreviewSheet do
  describe "#stylesheet" do
    it "carries the background-derived tokens addressable by the hex" do
      sheet = described_class.new(bg: "#16324A", accent: nil).stylesheet

      expect(sheet).to include(%([data-preview-bg="#16324A"]{))
      expect(sheet).to include("--theme-bg:#16324A;")
    end

    it "carries the accent tokens addressable by the hex" do
      sheet = described_class.new(bg: nil, accent: "#F0617A").stylesheet

      expect(sheet).to include(%([data-preview-accent="#F0617A"]{))
      expect(sheet).to include("--theme-accent:#F0617A;")
    end

    it "serves the accent through the shared rule" do
      sheet = described_class.new(bg: nil, accent: "#F0617A").stylesheet

      expect(sheet).to eq(described_class.accent_rule("#F0617A"))
    end

    it "serves only the role that was given, never the absent one" do
      bg_only = described_class.new(bg: "#16324A", accent: nil).stylesheet
      accent_only = described_class.new(bg: nil, accent: "#F0617A").stylesheet

      expect(bg_only).not_to include("data-preview-accent")
      expect(accent_only).not_to include("data-preview-bg")
    end

    it "carries both rules when both hexes are given" do
      sheet = described_class.new(bg: "#16324A", accent: "#F0617A").stylesheet

      expect(sheet).to include(%([data-preview-bg="#16324A"]{))
      expect(sheet).to include(%([data-preview-accent="#F0617A"]{))
    end

    it "is empty when neither hex is given" do
      expect(described_class.new(bg: nil, accent: nil).stylesheet).to eq("")
    end

    it "carries the panel rule addressable by the hex" do
      sheet = described_class.new(bg: nil, accent: nil, panel: "#F9C5D9").stylesheet

      expect(sheet).to include(%([data-preview-panel="#F9C5D9"]{))
      expect(sheet).to include("--panel:#F9C5D9;")
    end

    it "carries no panel rule when the panel hex is absent" do
      sheet = described_class.new(bg: nil, accent: "#F0617A").stylesheet

      expect(sheet).not_to include("data-preview-panel")
    end
  end

  describe ".accent_rule" do
    it "carries the accent and the whole brand ramp under the accent selector" do
      rule = described_class.accent_rule("#F0617A")

      expect(rule).to start_with(%([data-preview-accent="#F0617A"]{))
      expect(rule).to include("--theme-accent:#F0617A;", "--brand-600:#F0617A;", "--on-brand:#0e1a24;")
      expect(rule).to include("--brand-soft-light:#fef1f3;", "--brand-ink-light:#c41332;", "--brand-soft-dark:#660a1a;")
    end
  end

  describe ".panel_rule" do
    it "opens with the attribute selector for the given hex" do
      expect(described_class.panel_rule("#F9C5D9")).to start_with(%([data-preview-panel="#F9C5D9"]{))
    end

    it "carries the panel surface, the action color and the soft badge tokens" do
      rule = described_class.panel_rule("#F9C5D9")

      expect(rule).to include("--panel:#F9C5D9;")
      expect(rule).to include("--on-panel:#0e1a24;")
      expect(rule).to include("--brand-600:#c21457;")
      expect(rule).to include("--on-brand:#ffffff;")
      expect(rule).to include("--brand-soft:#fef1f6;")
      expect(rule).to include("--brand-ink:#c21457;")
    end

    it "swaps to the panel's dark tones on a dark device and on the chosen dark theme" do
      scale = Branding::ColorScale.new("#F9C5D9")
      dark = "--brand-600:#F9C5D9;--on-brand:#0e1a24;--brand-soft:#{scale.tokens.fetch(900)};"

      rule = described_class.panel_rule("#F9C5D9")

      expect(rule).to include(%(@media (prefers-color-scheme: dark){:root:not([data-theme="light"]) [data-preview-panel="#F9C5D9"]{#{dark}))
      expect(rule).to include(%(:root[data-theme="dark"] [data-preview-panel="#F9C5D9"]{#{dark}))
    end

    it "carries the theme accent roles and the resolved theme-accent token, in light" do
      scale = Branding::ColorScale.new("#F9C5D9")
      action = Branding::Theme.accent_action(scale, surface_theme: :light)

      rule = described_class.panel_rule("#F9C5D9")

      expect(rule).to include(Branding::Theme.accent_role_variables(scale, surface_theme: :light))
      expect(rule).to include("--theme-accent:#{action.hex};--theme-on-accent:#{action.foreground};")
    end

    it "carries the theme accent roles and the resolved theme-accent token, in dark" do
      scale = Branding::ColorScale.new("#F9C5D9")
      action = Branding::Theme.accent_action(scale, surface_theme: :dark)
      roles = Branding::Theme.accent_role_variables(scale, surface_theme: :dark)
      token = "--theme-accent:#{action.hex};--theme-on-accent:#{action.foreground};"

      rule = described_class.panel_rule("#F9C5D9")

      expect(rule.scan(roles).size).to eq(2)
      expect(rule.scan(token).size).to eq(2)
    end
  end
end
