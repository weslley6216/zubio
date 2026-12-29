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

  describe ".bg_rule" do
    it "carries the background-derived tokens addressable by the hex, through the shared class rule" do
      rule = described_class.bg_rule("#16324A")

      expect(rule).to eq(%([data-preview-bg="#16324A"]{#{Branding::Theme.background_variables("#16324A")}}))
    end

    it "serves the background through the shared rule from the instance stylesheet" do
      sheet = described_class.new(bg: "#16324A", accent: nil).stylesheet

      expect(sheet).to eq(described_class.bg_rule("#16324A"))
    end
  end

  describe ".accent_rule" do
    it "carries the accent and its own foreground under the accent selector, in light" do
      rule = described_class.accent_rule("#F0617A")

      expect(rule).to start_with(%([data-preview-accent="#F0617A"]{--theme-accent:#F0617A;--theme-on-accent:#0e1a24;))
    end

    it "carries the accent ink/soft roles so the live preview tracks the candidate everywhere, not only in the panel" do
      scale = Branding::ColorScale.new("#F0617A")

      rule = described_class.accent_rule("#F0617A")

      expect(rule).to include(Branding::Theme.accent_role_variables(scale, surface_theme: :light))
    end

    it "swaps the accent ink/soft roles to dark on a dark device and on the chosen dark theme" do
      scale = Branding::ColorScale.new("#F0617A")
      dark = Branding::Theme.accent_role_variables(scale, surface_theme: :dark)

      rule = described_class.accent_rule("#F0617A")

      expect(rule).to include(%(@media (prefers-color-scheme: dark){:root:not([data-theme="light"]) [data-preview-accent="#F0617A"]{#{dark}))
      expect(rule).to include(%(:root[data-theme="dark"] [data-preview-accent="#F0617A"]{#{dark}))
    end
  end

  describe ".panel_rule" do
    it "opens with the attribute selector for the given hex" do
      expect(described_class.panel_rule("#F9C5D9")).to start_with(%([data-preview-panel="#F9C5D9"]{))
    end

    it "carries the panel surface, the action color and the panel emblem tokens" do
      rule = described_class.panel_rule("#F9C5D9")

      expect(rule).to include("--panel:#F9C5D9;")
      expect(rule).to include("--on-panel:#0e1a24;")
      expect(rule).to include("--theme-accent:#c21457;")
      expect(rule).to include("--theme-on-accent:#ffffff;")
      expect(rule).to include("--panel-emblem:var(--theme-accent-vivid);")
      expect(rule).to include("--on-panel-emblem:var(--theme-on-accent-vivid);")
    end

    it "swaps to the panel's dark tones on a dark device and on the chosen dark theme" do
      scale = Branding::ColorScale.new("#F9C5D9")
      dark = "#{Branding::Theme.accent_role_variables(scale, surface_theme: :dark)}--theme-accent:#F9C5D9;--theme-on-accent:#0e1a24;"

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

    it "keeps the pure panel color as the accent in dark, even when it sinks into the surface" do
      rule = described_class.panel_rule("#8E4B6B")

      expect(rule.scan("--theme-accent:#8E4B6B;--theme-on-accent:#ffffff;").size).to eq(3)
      expect(rule.scan("--theme-accent-vivid:#c38ea7;").size).to eq(2)
    end
  end
end
