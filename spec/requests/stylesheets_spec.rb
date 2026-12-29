require "rails_helper"

RSpec.describe "Generated stylesheets", type: :request do
  let(:outdated_safari) do
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.3 Safari/605.1.15"
  end

  describe "GET /branding.css" do
    it "serves the brand ramp and the theme of the establishment in the host and never another one's" do
      ze = create(:tenant, subdomain: "barbearia-do-ze")
      other = create(:tenant, subdomain: "salon-b")
      branding = create(:branding, :with_background, tenant: ze)
      create(:branding, tenant: other, accent_hex: "#DC2626")
      host! "barbearia-do-ze.zubio.com.br"

      get branding_stylesheet_path(v: branding.stylesheet_digest)

      expect(response.media_type).to eq("text/css")
      expect(response.body).to include("--theme-accent:#F0617A;")
      expect(response.body).to include("--theme-bg:#16324A;")
      expect(response.body).to include("--theme-card:#e7f0f8;")
      expect(response.body).not_to include("#DC2626")
    end

    it "serves the establishment's own panel color and never another one's" do
      ze = create(:tenant, subdomain: "barbearia-do-ze")
      other = create(:tenant, subdomain: "salon-b")
      branding = create(:branding, :with_panel_color, tenant: ze)
      create(:branding, tenant: other, panel_color: "#0F766E")
      host! "barbearia-do-ze.zubio.com.br"

      get branding_stylesheet_path(v: branding.stylesheet_digest)

      expect(response.body).to include("--panel:#1D4ED8;")
      expect(response.body).not_to include("#0F766E")
    end

    it "serves the panel's accent roles resolved against the panel color, in light" do
      ze = create(:tenant, subdomain: "barbearia-do-ze")
      branding = create(:branding, :with_panel_color, tenant: ze)
      host! "barbearia-do-ze.zubio.com.br"

      get branding_stylesheet_path(v: branding.stylesheet_digest)

      roles = Branding::Theme.accent_role_variables(branding.panel_scale, surface_theme: :light)

      expect(response.body).to include(roles)
    end

    it "carries the eighteen theme tokens, every one a six-digit hex" do
      ze = create(:tenant, subdomain: "barbearia-do-ze")
      branding = create(:branding, :with_background, tenant: ze)
      host! "barbearia-do-ze.zubio.com.br"

      get branding_stylesheet_path(v: branding.stylesheet_digest)

      root_block = response.body[/\A:root\{(.*?)\}/, 1]
      tokens = root_block.scan(/--theme-([\w-]+):([^;]+);/)

      expect(tokens.map(&:first)).to eq(%w[
        bg on-bg on-bg-muted bg-tint ghost danger-on-bg danger-line-on-bg
        card on-card on-card-muted card-line card-chip field-line
        danger-on-card accent on-accent focus selected-ring
      ])
      expect(tokens.map(&:last)).to all(match(/\A#\h{6}\z/))
      expect(response.body).not_to include("--secondary-")
    end

    it "keeps another establishment's background out of the sheet" do
      ze = create(:tenant, subdomain: "barbearia-do-ze")
      create(:branding, :with_background, tenant: ze)
      mary = create(:tenant, subdomain: "mary-sombracelhas")
      mary_branding = create(:branding, tenant: mary, accent_hex: "#8E4B6B")
      host! "mary-sombracelhas.zubio.com.br"

      get branding_stylesheet_path(v: mary_branding.stylesheet_digest)

      body = response.body.downcase
      leaked_background = Branding::ColorScale.new("#16324A").tokens.values.map(&:downcase)

      expect(body).not_to include("#16324a")
      expect(leaked_background.select { |hex| body.include?(hex) }).to be_empty
      expect(body).to include("--theme-bg:#f8fafb;")
      expect(body).to include("--theme-accent:#8e4b6b;")
    end

    it "serves the platform default at the platform root, where no establishment is resolved" do
      aurora = create(:tenant, subdomain: "estudio-aurora")
      create(:branding, tenant: aurora, accent_hex: "#1D4ED8")
      host! "zubio.com.br"

      get branding_stylesheet_path(v: Branding.platform_default.stylesheet_digest)

      expect(response.body).to include("--theme-accent:#{Branding::DEFAULT_ACCENT};")
      expect(response.body).not_to include("--theme-accent:#1D4ED8;")
      expect(response.body).to include("--theme-bg:#f8fafb;")
    end

    it "falls back to the platform default when the establishment has no branding yet" do
      create(:tenant, subdomain: "no-branding-yet")
      host! "no-branding-yet.zubio.com.br"

      get branding_stylesheet_path(v: Branding.platform_default.stylesheet_digest)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("--theme-accent:#{Branding::DEFAULT_ACCENT};")
    end

    it "answers nothing for a host no establishment owns" do
      host! "does-not-exist.zubio.com.br"

      get branding_stylesheet_path(v: "no-such-digest")

      expect(response).to have_http_status(:not_found)
    end

    it "lets the sheet be cached forever when the URL carries the digest of what it serves" do
      tenant = create(:tenant, subdomain: "estudio-aurora")
      branding = create(:branding, tenant: tenant, accent_hex: "#1D4ED8")
      host! "estudio-aurora.zubio.com.br"

      get branding_stylesheet_path(v: branding.stylesheet_digest)

      expect(response.headers["Cache-Control"]).to include("max-age=31536000")
      expect(response.headers["Cache-Control"]).to include("public")
    end

    it "refuses to be cached when the URL carries a version it no longer serves" do
      tenant = create(:tenant, subdomain: "estudio-aurora")
      create(:branding, tenant: tenant, accent_hex: "#1D4ED8")
      host! "estudio-aurora.zubio.com.br"

      get branding_stylesheet_path(v: "stale-digest")

      expect(response.headers["Cache-Control"]).to include("no-cache")
      expect(response.body).to include("--theme-accent:#1D4ED8;")
    end

    it "serves an outdated browser too, so the landing it paints never loses its colors" do
      host! "zubio.com.br"

      get branding_stylesheet_path(v: Branding.platform_default.stylesheet_digest),
        headers: { "User-Agent" => outdated_safari }

      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /showcase.css" do
    it "serves the demo ramps and never the tenant namespace" do
      host! "zubio.com.br"

      get showcase_stylesheet_path(v: Landing::ShowcaseBrand.stylesheet_digest)

      expect(response.media_type).to eq("text/css")
      expect(response.body).to include("--demo-600:#96590B;")
      expect(response.body).not_to include("--theme-accent:")
    end

    it "lets the sheet be cached forever when the URL carries the digest of what it serves" do
      host! "zubio.com.br"

      get showcase_stylesheet_path(v: Landing::ShowcaseBrand.stylesheet_digest)

      expect(response.headers["Cache-Control"]).to include("max-age=31536000")
    end
  end

  describe "GET /palette.css" do
    it "serves one background rule per swatch of the palette and the preview rules" do
      host! "zubio.com.br"

      get palette_stylesheet_path(v: Branding::Palette.stylesheet_digest)

      expect(response.media_type).to eq("text/css")
      expect(response.body).to include(%([data-swatch="#{Branding::Palette::BACKGROUNDS.first}"]))
      expect(response.body).to include(%([data-preview-bg="#{Branding::Palette::BACKGROUNDS.first}"]{))
      expect(response.body).to include(%([data-preview-accent="#{Branding::Palette::ACCENTS.first}"]{))
      expect(response.body).to include(%([data-swatch="#{Branding::Palette::PANEL.first}"]))
      expect(response.body).to include(%([data-preview-panel="#{Branding::Palette::PANEL.first}"]{))
    end

    it "is built from the families alone and never carries a stored brand color" do
      tenant = create(:tenant, subdomain: "estudio-aurora")
      create(:branding, tenant: tenant, accent_hex: "#123456")
      host! "estudio-aurora.zubio.com.br"

      get palette_stylesheet_path(v: Branding::Palette.stylesheet_digest)

      expect(response.body).to eq(Branding::Palette.stylesheet)
      expect(response.body).not_to include("#123456")
    end

    it "lets the sheet be cached forever when the URL carries the digest of what it serves" do
      host! "zubio.com.br"

      get palette_stylesheet_path(v: Branding::Palette.stylesheet_digest)

      expect(response.headers["Cache-Control"]).to include("max-age=31536000")
    end
  end

  describe "GET /swatches.css" do
    it "paints the given swatches, public and cacheable" do
      host! "zubio.com.br"

      get "/swatches.css", params: { colors: "1E3A55-F0617A" }

      expect(response.media_type).to eq("text/css")
      expect(response.body).to include(%([data-swatch="#1E3A55"]{background:#1E3A55;color:#1E3A55}))
      expect(response.headers["Cache-Control"]).to include("public", "max-age=31536000")
    end

    it "answers not found and never echoes an injection payload" do
      host! "zubio.com.br"

      get "/swatches.css", params: { colors: "fff;}body{background:red" }

      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include("body{")
    end

    it "paints every valid tone of a role and background, each paired with its own preview rule" do
      host! "zubio.com.br"

      get "/swatches.css", params: { role: "accent_hex", bg: "#16324A" }

      tones = Branding::Tones.new(role: :accent_hex, background: "#16324A")
      expect(response.media_type).to eq("text/css")
      expect(response.headers["Cache-Control"]).to include("public", "max-age=31536000")
      hex = tones.options_by_hue.values.flatten.first
      expect(response.body).to include(%([data-swatch="#{hex}"]))
      expect(response.body).to include(Branding::PreviewSheet.accent_rule(hex))
    end

    it "pairs a background role with preview-bg rules instead" do
      host! "zubio.com.br"

      get "/swatches.css", params: { role: "background_hex" }

      hex = Branding::Tones.new(role: :background_hex).options_by_hue.values.flatten.first
      expect(response.body).to include(Branding::PreviewSheet.bg_rule(hex))
    end

    it "answers not found for an unknown role" do
      host! "zubio.com.br"

      get "/swatches.css", params: { role: "not_a_role" }

      expect(response).to have_http_status(:not_found)
    end

    it "answers not found when the role background is outside the hex format" do
      host! "zubio.com.br"

      get "/swatches.css", params: { role: "accent_hex", bg: "not-a-hex" }

      expect(response).to have_http_status(:not_found)
    end

    it "styles an extra hex outside the generated grid, so a typed exact color still paints" do
      host! "zubio.com.br"

      get "/swatches.css", params: { role: "accent_hex", bg: "#16324A", hex: "#F0617A" }

      expect(response.body).to include(%([data-swatch="#F0617A"]{background:#F0617A;color:#F0617A}))
    end

    it "carries no establishment data and is identical on any host" do
      host! "estudio-aurora.zubio.com.br"
      get "/swatches.css", params: { role: "accent_hex", bg: "#16324A" }
      on_aurora = response.body

      host! "barbearia-do-ze.zubio.com.br"
      get "/swatches.css", params: { role: "accent_hex", bg: "#16324A" }

      expect(response.body).to eq(on_aurora)
    end
  end

  describe "GET /preview.css" do
    it "serves the background tokens for a valid hex, public and cacheable" do
      host! "zubio.com.br"

      get "/preview.css", params: { bg: "#2C6CB0" }

      expect(response.media_type).to eq("text/css")
      expect(response.body).to include(%([data-preview-bg="#2C6CB0"]{))
      expect(response.headers["Cache-Control"]).to include("public")
      expect(response.headers["Cache-Control"]).to include("max-age=31536000")
    end

    it "serves the accent tokens for a valid hex" do
      host! "zubio.com.br"

      get "/preview.css", params: { accent: "#E8493C" }

      expect(response.body).to include(%([data-preview-accent="#E8493C"]{))
    end

    it "serves the panel tokens for a valid hex" do
      host! "zubio.com.br"

      get "/preview.css", params: { panel: "#1D4ED8" }

      expect(response.body).to include(%([data-preview-panel="#1D4ED8"]{))
    end

    it "answers not found when the panel code is not a color" do
      host! "zubio.com.br"

      get "/preview.css", params: { panel: "#ZZZ123" }

      expect(response).to have_http_status(:not_found)
    end

    it "answers not found when the code is not a color" do
      host! "zubio.com.br"

      get "/preview.css", params: { bg: "#ZZZ123" }

      expect(response).to have_http_status(:not_found)
    end

    it "answers not found and never echoes an injection payload" do
      host! "zubio.com.br"

      get "/preview.css", params: { bg: "#fff;}body{background:red" }

      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include("body{")
    end

    it "answers not found when no valid role is given" do
      host! "zubio.com.br"

      get "/preview.css"

      expect(response).to have_http_status(:not_found)
    end

    it "carries no establishment data and is identical on any host" do
      tenant = create(:tenant, subdomain: "estudio-aurora")
      create(:branding, tenant: tenant, accent_hex: "#123456")
      host! "zubio.com.br"
      get "/preview.css", params: { bg: "#2C6CB0" }
      on_platform = response.body
      host! "estudio-aurora.zubio.com.br"

      get "/preview.css", params: { bg: "#2C6CB0" }

      expect(response.body).to eq(on_platform)
      expect(response.body).to include(%([data-preview-bg="#2C6CB0"]{))
      expect(response.body).not_to include("#123456")
    end
  end
end
