require "rails_helper"

RSpec.describe "Neutral surfaces mirrored for color derivation" do
  it "mirrors in Ruby the neutral surfaces the stylesheet declares for each theme" do
    stylesheet = Rails.root.join("app/assets/tailwind/application.css").read

    expect(stylesheet).to mirror_branding_neutrals
  end

  it "catches a neutral that changes in the stylesheet and not in the mirror" do
    stylesheet = Rails.root.join("app/assets/tailwind/application.css").read

    drifted = stylesheet.sub("--surface-3: #eef2f5;", "--surface-3: #e5e9ec;")

    expect(drifted).not_to eq(stylesheet)
    expect(drifted).not_to mirror_branding_neutrals
  end

  it "mirrors the app ink as the dark text of the color derivation" do
    stylesheet = Rails.root.join("app/assets/tailwind/application.css").read

    expect(stylesheet).to include("--ink: #{Branding::ColorScale::DARK_NEUTRAL};")
  end

  it "declares every product neutral the panel palette tints" do
    stylesheet = Rails.root.join("app/assets/tailwind/application.css").read
    light = stylesheet[/^:root \{(.*?)\}/m, 1].to_s.scan(/--([\w-]+):\s*(#\h{6});/).to_h
    dark = stylesheet[/:root:not\(\[data-theme="light"\]\) \{(.*?)\}/m, 1].to_s.scan(/--([\w-]+):\s*(#\h{6});/).to_h

    Branding::PanelPalette::PRODUCT_NEUTRALS.fetch(:light).each do |name, hex|
      expect(light[name]).to eq(hex)
    end

    Branding::PanelPalette::PRODUCT_NEUTRALS.fetch(:dark).each do |name, hex|
      expect(dark[name]).to eq(hex)
    end
  end
end
