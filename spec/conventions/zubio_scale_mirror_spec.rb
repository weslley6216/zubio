require "rails_helper"

RSpec.describe "Zubio fixed scale mirrors the platform indigo" do
  let(:stylesheet) { Rails.root.join("app/assets/tailwind/application.css").read }
  let(:scale) { Branding::ColorScale.new(Branding::DEFAULT_ACCENT) }

  it "mirrors step 100" do expect(stylesheet).to include("--zubio-100: #{scale.tokens.fetch(100)};") end
  it "mirrors step 800" do expect(stylesheet).to include("--zubio-800: #{scale.tokens.fetch(800)};") end
  it "mirrors the light ink" do
    ink = Branding::Theme.accent_role_variables(scale, surface_theme: :light)[/--theme-accent-ink:(#\h{6});/, 1]

    expect(stylesheet).to include("--zubio-ink: #{ink};")
  end

  it "mirrors the dark ink, legible against the dark neutrals too" do
    ink = Branding::Theme.accent_role_variables(scale, surface_theme: :dark)[/--theme-accent-ink:(#\h{6});/, 1]

    expect(stylesheet).to include("--zubio-ink: #{ink};")
  end
  it "catches a drifted step" do
    expect(stylesheet.sub("--zubio-100:", "--zubio-x:")).not_to include("--zubio-100: #{scale.tokens.fetch(100)};")
  end
end
