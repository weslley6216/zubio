require "rails_helper"

RSpec.describe Branding, type: :model do
  describe "validations" do
    it "is valid with a well-formed hex accent_hex with sufficient contrast" do
      branding = build(:branding, accent_hex: "#4F46E5")

      expect(branding).to be_valid
    end

    it "is invalid without a accent_hex" do
      branding = build(:branding, accent_hex: nil)

      expect(branding).not_to be_valid
    end

    it "is invalid when accent_hex is not a 6-digit hex color" do
      branding = build(:branding, accent_hex: "#fff")

      expect(branding).not_to be_valid
    end

    it "is invalid when accent_hex carries a CSS injection payload" do
      branding = build(:branding, accent_hex: "#4F46E5; } body { display: none } .x {")

      expect(branding).not_to be_valid
    end

    it "is invalid when accent_hex reaches 4.5:1 against neither a light nor a dark foreground" do
      branding = build(:branding, accent_hex: "#7A7A7A")

      expect(branding).not_to be_valid
      expect(branding.errors[:accent_hex]).to be_present
    end

    it "accepts a vivid accent_hex that fails against white but carries a dark foreground" do
      branding = build(:branding, accent_hex: "#ff00bb")

      expect(Branding::ColorScale.new("#ff00bb").contrast_against_white).to be < Branding::ColorScale::MIN_CONTRAST
      expect(branding).to be_valid
    end

    it "is valid without a background" do
      branding = build(:branding, background_hex: nil)

      expect(branding).to be_valid
    end

    it "is valid with a background its accent stands out on" do
      branding = build(:branding, :with_background)

      expect(branding).to be_valid
    end

    it "is invalid when the background is not a 6-digit hex color" do
      branding = build(:branding, background_hex: "#fff")

      expect(branding).not_to be_valid
    end

    it "is invalid when the background carries a CSS injection payload" do
      branding = build(:branding, background_hex: "#16324A;}body{")

      expect(branding).not_to be_valid
    end

    it "refuses a background no text reads on" do
      branding = build(:branding, background_hex: "#7A7A7A", accent_hex: "#000000")

      expect(branding).not_to be_valid
      expect(branding.errors[:background_hex]).to eq([ Branding::CONTRAST_MESSAGE ])
    end

    it "refuses an accent lost on the background with the stands-out message" do
      branding = build(:branding, background_hex: "#16324A", accent_hex: "#1E3A55")

      expect(branding).not_to be_valid
      expect(branding.errors[:accent_hex]).to eq([ Branding::STANDS_OUT_MESSAGE ])
    end

    it "refuses the exact production bug pair and does not persist it" do
      branding = build(:branding, background_hex: "#0000FF", accent_hex: "#FF0000")

      expect(branding.save).to be false
      expect(branding.errors[:accent_hex]).to include(Branding::STANDS_OUT_MESSAGE)
    end

    it "persists a pair the selector would have offered for the same background" do
      background = "#0000FF"
      accent = Branding::Tones.new(role: :accent_hex, background: background).options(0).first
      branding = build(:branding, background_hex: background, accent_hex: accent)

      expect(branding.save).to be true
    end

    it "rejects exactly what Tones.valid? rejects for the same role and background" do
      tones = Branding::Tones.new(role: :accent_hex, background: "#0000FF")
      branding = build(:branding, background_hex: "#0000FF", accent_hex: "#FF0000")

      expect(tones.valid?("#FF0000")).to be false
      expect(branding).not_to be_valid
    end

    it "refuses a light accent with no background, since it would sit on the neutral" do
      branding = build(:branding, accent_hex: "#F2B33D")

      expect(branding).not_to be_valid
    end

    it "accepts the same light accent over a dark background" do
      branding = build(:branding, accent_hex: "#F2B33D", background_hex: "#1F4D3A")

      expect(branding).to be_valid
    end

    it "keeps a stored light accent valid when only another field changes" do
      branding = create(:branding)
      ActsAsTenant.with_tenant(branding.tenant) { branding.update_column(:accent_hex, "#EAB308") }
      branding.reload

      branding.panel_color = "#1D4ED8"

      expect(branding).to be_valid
    end

    it "still refuses the stored light accent when the owner chooses it again" do
      branding = create(:branding)

      branding.accent_hex = "#EAB308"

      expect(branding).not_to be_valid
      expect(branding.errors[:accent_hex]).to eq([ Branding::STANDS_OUT_MESSAGE ])
    end

    it "refuses a white background with the invisible-cards message and does not persist it" do
      branding = build(:branding, background_hex: "#FFFFFF", accent_hex: "#4F46E5")

      expect(branding.save).to be false
      expect(branding.errors[:background_hex]).to eq([ Branding::INVISIBLE_CARDS_MESSAGE ])
    end

    it "accepts a tinted background the card stands out over" do
      branding = build(:branding, background_hex: "#F6EEF2", accent_hex: "#A88638")

      expect(branding).to be_valid
    end

    it "keeps a stored white background valid when only another field changes" do
      branding = create(:branding)
      ActsAsTenant.with_tenant(branding.tenant) { branding.update_column(:background_hex, "#FFFFFF") }
      branding.reload

      branding.panel_color = "#1D4ED8"

      expect(branding).to be_valid
    end

    it "is invalid when logo content type is not png, jpeg or webp" do
      branding = build(:branding)
      branding.logo.attach(
        io: StringIO.new("%PDF-1.4 fake pdf content"),
        filename: "logo.pdf",
        content_type: "application/pdf"
      )

      expect(branding).not_to be_valid
    end

    it "is invalid when logo exceeds the maximum upload size" do
      branding = build(:branding)
      branding.logo.attach(
        io: StringIO.new("a" * (Branding::LOGO_MAX_BYTES + 1)),
        filename: "logo.png",
        content_type: "image/png"
      )

      expect(branding).not_to be_valid
    end

    it "is invalid when a spoofed image/png header does not match the file's real (PDF) bytes" do
      branding = build(:branding)
      branding.logo.attach(
        io: StringIO.new("%PDF-1.4 fake pdf content"),
        filename: "logo.png",
        content_type: "image/png"
      )

      expect(branding).not_to be_valid
      expect(branding.logo.blob.content_type).to eq("application/pdf")
    end

    it "is invalid when the logo has an image extension but text bytes" do
      branding = build(:branding)
      branding.logo.attach(
        io: StringIO.new("not an image"),
        filename: "logo.png",
        content_type: "image/png"
      )

      expect(branding).not_to be_valid
      expect(branding.errors[:logo]).to eq([ Branding::INVALID_IMAGE_MESSAGE ])
    end

    it "is invalid when the logo is a truncated image the processor cannot decode" do
      branding = build(:branding)
      branding.logo.attach(
        io: StringIO.new(File.binread(Rails.root.join("spec/fixtures/files/logo.png"))[0, 40]),
        filename: "logo.png",
        content_type: "image/png"
      )

      expect(branding).not_to be_valid
      expect(branding.errors[:logo]).to eq([ Branding::INVALID_IMAGE_MESSAGE ])
    end

    it "accepts a real PNG logo" do
      branding = build(:branding, :with_logo)

      expect(branding).to be_valid
    end

    it "accepts a real PNG logo assigned by signed id, as a direct upload does" do
      blob = ActiveStorage::Blob.create_and_upload!(
        io: File.open(Rails.root.join("spec/fixtures/files/logo.png")),
        filename: "logo.png",
        content_type: "image/png"
      )
      branding = build(:branding)

      branding.logo = blob.signed_id

      expect(branding).to be_valid
    end

    it "is invalid when a direct upload signed id points to text bytes declared as PNG" do
      blob = ActiveStorage::Blob.create_and_upload!(
        io: StringIO.new("not an image"),
        filename: "logo.png",
        content_type: "image/png",
        identify: false
      )
      branding = build(:branding)

      branding.logo = blob.signed_id

      expect(branding).not_to be_valid
      expect(branding.errors[:logo]).to eq([ Branding::INVALID_IMAGE_MESSAGE ])
    end

    it "is invalid when the signed id points to a blob already attached to another tenant" do
      other_tenant = create(:tenant)
      other_branding = create(:branding, :with_logo, tenant: other_tenant)
      foreign_blob = other_branding.logo.blob
      branding = build(:branding)

      branding.logo = foreign_blob.signed_id

      expect(branding).not_to be_valid
      expect(branding.errors[:logo]).to eq([ Branding::FOREIGN_BLOB_MESSAGE ])
    end

    it "does not re-check an already stored logo when another field changes" do
      branding = create(:branding, :with_logo)
      branding.reload

      branding.accent_hex = "#2C6CB0"

      expect(branding).to be_valid
    end

    it "is invalid, with the oversized-dimensions message, when the logo exceeds the maximum pixel size" do
      branding = build(:branding)
      branding.logo.attach(
        io: StringIO.new(Vips::Image.black(20000, 20000).pngsave_buffer),
        filename: "huge.png",
        content_type: "image/png"
      )

      expect(branding).not_to be_valid
      expect(branding.errors[:logo]).to eq([ Branding::OVERSIZED_IMAGE_MESSAGE ])
    end

    it "is invalid when only the width exceeds the maximum pixel size" do
      branding = build(:branding)
      branding.logo.attach(
        io: StringIO.new(Vips::Image.black(Branding::LOGO_MAX_PIXELS + 1, 1).pngsave_buffer),
        filename: "wide.png",
        content_type: "image/png"
      )

      expect(branding).not_to be_valid
      expect(branding.errors[:logo]).to eq([ Branding::OVERSIZED_IMAGE_MESSAGE ])
    end

    it "is invalid when only the height exceeds the maximum pixel size" do
      branding = build(:branding)
      branding.logo.attach(
        io: StringIO.new(Vips::Image.black(1, Branding::LOGO_MAX_PIXELS + 1).pngsave_buffer),
        filename: "tall.png",
        content_type: "image/png"
      )

      expect(branding).not_to be_valid
      expect(branding.errors[:logo]).to eq([ Branding::OVERSIZED_IMAGE_MESSAGE ])
    end

    it "does not decode past the header when the logo is over the pixel ceiling" do
      branding = build(:branding, :with_logo)
      image = Vips::Image.black(1, 1)
      allow(image).to receive(:width).and_return(20000)
      allow(image).to receive(:height).and_return(20000)
      allow(Vips::Image).to receive(:new_from_buffer).and_return(image)
      expect(image).not_to receive(:avg)

      expect(branding).not_to be_valid
      expect(branding.errors[:logo]).to eq([ Branding::OVERSIZED_IMAGE_MESSAGE ])
    end

    it "decodes a logo at the pixel ceiling to confirm it is a real image" do
      branding = build(:branding, :with_logo)
      image = Vips::Image.black(1, 1)
      allow(image).to receive(:width).and_return(4096)
      allow(image).to receive(:height).and_return(4096)
      allow(Vips::Image).to receive(:new_from_buffer).and_return(image)
      expect(image).to receive(:avg).and_call_original

      expect(branding).to be_valid
    end

    it "accepts a logo at the maximum pixel size" do
      branding = build(:branding)
      branding.logo.attach(
        io: StringIO.new(Vips::Image.black(4096, 4096).pngsave_buffer),
        filename: "edge.png",
        content_type: "image/png"
      )

      expect(branding).to be_valid
    end

    it "is valid without a panel_color" do
      branding = build(:branding, panel_color: nil)

      expect(branding).to be_valid
    end

    it "is valid with a well-formed panel_color" do
      branding = build(:branding, panel_color: "#F9C5D9")

      expect(branding).to be_valid
    end

    it "is invalid when panel_color is not a hex color" do
      branding = build(:branding, panel_color: "azul")

      expect(branding).not_to be_valid
    end

    it "is invalid when panel_color is blank" do
      branding = build(:branding, panel_color: "")

      expect(branding).not_to be_valid
    end

    it "is invalid when panel_color is a well-formed hex that fails contrast" do
      branding = build(:branding, panel_color: "#808080")

      expect(branding).not_to be_valid
      expect(branding.errors[:panel_color]).to eq([ Branding::CONTRAST_MESSAGE ])
    end

    it "keeps an illegible stored panel_color valid when only accent_hex changes" do
      branding = create(:branding)
      ActsAsTenant.with_tenant(branding.tenant) { branding.update_column(:panel_color, "#808080") }
      branding.reload

      branding.accent_hex = "#1E60C4"

      expect(branding).to be_valid
    end
  end

  describe ".platform_default" do
    it "returns an unpersisted branding with the platform's default color" do
      branding = Branding.platform_default

      expect(branding).not_to be_persisted
      expect(branding.accent_hex).to eq(Branding::DEFAULT_ACCENT)
    end

    it "has a default color that satisfies the accent_hex format and contrast validation" do
      branding = Branding.platform_default
      branding.valid?

      expect(branding.errors[:accent_hex]).to be_empty
    end
  end

  describe ".resolve_color" do
    it "takes the chosen swatch when the choice is a color" do
      expect(Branding.resolve_color("#2F6FED", "#000000")).to eq("#2F6FED")
    end

    it "takes the typed code when the choice is the custom sentinel" do
      expect(Branding.resolve_color(Branding::CUSTOM_COLOR_CHOICE, "#2F6FED")).to eq("#2F6FED")
    end

    it "resolves an empty choice to nothing, so an optional color clears instead of storing a blank" do
      expect(Branding.resolve_color("", nil)).to be_nil
    end
  end

  describe "#theme" do
    it "builds the theme from the stored background and accent" do
      branding = build(:branding, :with_background)

      expect(branding.theme.tokens["card"]).to eq("#e7f0f8")
    end

    it "falls back to the neutral background when the stored one is not a well-formed hex" do
      branding = build(:branding, background_hex: "not-a-hex")

      expect(branding.theme.background).to eq("#f8fafb")
      expect { branding.css_variables }.not_to raise_error
    end
  end

  describe "#css_variables" do
    it "equals the theme's own css variables" do
      branding = build(:branding, :with_background)

      expect(branding.css_variables).to eq(branding.theme.css_variables)
    end

    it "falls back to the default color instead of raising when accent_hex is not a well-formed hex" do
      branding = build(:branding, accent_hex: "not-a-hex")

      expect { branding.css_variables }.not_to raise_error
      expect(branding.css_variables).to include("--theme-accent:#{Branding::DEFAULT_ACCENT};")
    end

    it "gives every swatch a light pair that reads against the product neutrals, in both themes" do
      scales = Branding::Palette.swatches.map { |hex| Branding::ColorScale.new(hex) }

      expect(Branding::Palette.swatches.size).to eq(10)
      expect(scales).to all(have_legible_accent_roles)
    end
  end

  describe "#panel_scale" do
    it "falls back to the brand scale when there is no panel_color" do
      branding = build(:branding, accent_hex: "#B58128")

      expect(branding.panel_scale.hex).to eq("#B58128")
    end

    it "uses the panel_color when it is set" do
      branding = build(:branding, accent_hex: "#B58128", panel_color: "#1D4ED8")

      expect(branding.panel_scale.hex).to eq("#1D4ED8")
    end
  end

  describe "#stylesheet" do
    it "wraps the theme tokens in a root rule a browser can apply on its own" do
      branding = build(:branding, accent_hex: "#4F46E5")

      expect(branding.stylesheet).to start_with(":root{")
      expect(branding.stylesheet).to include("--theme-accent:#4F46E5;")
      expect(branding.stylesheet).to end_with("}")
    end

    it "declares the product neutrals in light and the neutral surface in both dark blocks" do
      branding = build(:branding, accent_hex: "#B58128")

      stylesheet = branding.stylesheet

      expect(stylesheet).to include("--canvas:#f4f6f8;")
      expect(stylesheet).to include("--panel:#B58128;")
      expect(stylesheet).to include("--on-panel:#0e1a24;")
      expect(stylesheet.scan("--surface:#141e27;").size).to eq(2)
    end

    it "sets the panel's theme accent to the action tone derived from the panel color, in light" do
      branding = build(:branding, panel_color: "#F9C5D9")

      light_rule = branding.stylesheet[/#{Regexp.escape(described_class::PANEL_ROOT)}\{(.*?)\}/m, 1]

      expect(light_rule).to include("--theme-accent:#c21457;")
      expect(light_rule).to include("--theme-on-accent:#ffffff;")
    end

    it "keeps the theme accent equal to the raw panel color when it already stands out on the light surface" do
      branding = build(:branding, panel_color: "#F0617A")

      light_rule = branding.stylesheet[/#{Regexp.escape(described_class::PANEL_ROOT)}\{(.*?)\}/m, 1]

      expect(light_rule).to include("--theme-accent:#F0617A;")
      expect(light_rule).to include("--theme-on-accent:#0e1a24;")
    end

    it "keeps the pure panel color as the accent in both dark blocks, apart from the lightened line" do
      branding = build(:branding, panel_color: "#1D4ED8")

      stylesheet = branding.stylesheet

      expect(stylesheet.scan("--theme-accent:#1D4ED8;--theme-on-accent:#ffffff;").size).to eq(3)
      expect(stylesheet).not_to include("--theme-accent:#6689ea;")
    end

    it "draws the line in the raw panel color in both themes when it stands out on each surface" do
      branding = build(:branding, panel_color: "#F0617A")

      expect(branding.stylesheet.scan("--panel-mark:#F0617A;").size).to eq(3)
    end

    it "lightens the dark line of a panel color that sinks into the dark surface" do
      branding = build(:branding, panel_color: "#1D4ED8")

      stylesheet = branding.stylesheet

      expect(stylesheet.scan("--panel-mark:#1D4ED8;").size).to eq(1)
      expect(stylesheet.scan("--panel-mark:#6689ea;").size).to eq(2)
    end

    it "keeps css_variables free of panel variables while :root still carries the theme tokens" do
      branding = build(:branding, accent_hex: "#4F46E5", panel_color: "#1D4ED8")

      expect(branding.stylesheet).to start_with(":root{#{branding.css_variables}}")
      expect(branding.css_variables).not_to include("--panel")
    end

    it "never recolors the danger token even when the panel colors the action" do
      branding = build(:branding, panel_color: "#F9C5D9")

      stylesheet = branding.stylesheet

      expect(stylesheet).to include("--theme-accent:#c21457;")
      expect(stylesheet).not_to include("--danger:")
    end

    it "exposes the accent ink/soft roles outside the panel too, from the stored accent" do
      branding = build(:branding, accent_hex: "#8E4B6B")
      scale = branding.color_scale

      stylesheet = branding.stylesheet
      outside_panel = stylesheet[0...stylesheet.index(described_class::PANEL_ROOT)]

      expect(outside_panel).to include(Branding::Theme.accent_role_variables(scale, surface_theme: :light))
    end
  end

  describe "#panel_theme_colors" do
    it "uses the product's neutral surfaces, the same for any brand" do
      branding = build(:branding, accent_hex: "#B58128")

      expect(branding.panel_theme_colors).to eq(light: "#ffffff", dark: "#141e27")
    end
  end

  describe "#stylesheet_digest" do
    it "repeats for the same brand and changes for a different one" do
      indigo = build(:branding, accent_hex: "#4F46E5")
      twin = build(:branding, accent_hex: "#4F46E5")
      crimson = build(:branding, accent_hex: "#B42318")

      expect(indigo.stylesheet_digest).to eq(twin.stylesheet_digest)
      expect(indigo.stylesheet_digest).not_to eq(crimson.stylesheet_digest)
    end

    it "changes when only panel_color changes" do
      without_panel = build(:branding, accent_hex: "#4F46E5")
      with_panel = build(:branding, accent_hex: "#4F46E5", panel_color: "#1D4ED8")

      expect(without_panel.stylesheet_digest).not_to eq(with_panel.stylesheet_digest)
    end

    it "is short enough to travel in a URL" do
      expect(build(:branding).stylesheet_digest.length).to eq(StylesheetProducer::DIGEST_LENGTH)
    end

    it "changes when only the background changes" do
      navy = build(:branding, accent_hex: "#F0617A", background_hex: "#16324A")
      green = build(:branding, accent_hex: "#F0617A", background_hex: "#1F4D3A")

      expect(navy.stylesheet_digest).not_to eq(green.stylesheet_digest)
    end
  end

  describe "tenant association" do
    it "is accessible from its tenant" do
      tenant = create(:tenant)
      branding = create(:branding, tenant: tenant)

      expect(tenant.branding).to eq(branding)
    end
  end

  describe "tenant isolation" do
    it "does not include brandings from another tenant" do
      tenant_a = create(:tenant)
      tenant_b = create(:tenant)
      create(:branding, tenant: tenant_a)

      result = ActsAsTenant.with_tenant(tenant_b) { Branding.all }

      expect(result).to be_empty
    end

    it "includes the branding from its own tenant" do
      tenant = create(:tenant)
      branding = create(:branding, tenant: tenant)

      result = ActsAsTenant.with_tenant(tenant) { Branding.all }

      expect(result).to include(branding)
    end
  end

  describe "#icon_variants" do
    it "is empty when no logo is attached" do
      branding = create(:branding)

      expect(branding.icon_variants).to eq([])
    end

    it "returns a 192 and 512 'any' variant plus a 512 'maskable' variant when a logo is attached" do
      branding = create(:branding, :with_logo)

      sizes_and_purposes = branding.icon_variants.map { |icon| [ icon[:sizes], icon[:purpose] ] }

      expect(sizes_and_purposes).to contain_exactly(
        [ "192x192", "any" ],
        [ "512x512", "any" ],
        [ "512x512", "maskable" ]
      )
    end
  end

  describe "#social_image_variant" do
    it "is nil when no logo is attached" do
      branding = create(:branding)

      expect(branding.social_image_variant).to be_nil
    end

    it "fills a 512 square png from the logo for the link preview" do
      branding = create(:branding, :with_logo)

      expect(branding.social_image_variant.variation.transformations[:resize_to_fill]).to eq([ Branding::SOCIAL_IMAGE_SIZE, Branding::SOCIAL_IMAGE_SIZE ])
    end
  end

  describe "#header_logo" do
    it "is nil when no logo is attached" do
      branding = create(:branding)

      expect(branding.header_logo).to be_nil
    end

    it "fills a 128 square png from the logo for the emblem" do
      branding = create(:branding, :with_logo)

      expect(branding.header_logo.variation.transformations[:resize_to_fill]).to eq([ Branding::EMBLEM_LOGO_SIZE, Branding::EMBLEM_LOGO_SIZE ])
    end

    it "is nil when a rejected upload left an attachment whose blob was never persisted" do
      branding = build(:branding, :with_logo)

      expect(branding.header_logo).to be_nil
    end
  end

  describe "#invite_icon" do
    it "is nil when no logo is attached" do
      branding = create(:branding)

      expect(branding.invite_icon).to be_nil
    end

    it "fills a 192 square png, reusing the manifest's 192 'any' icon instead of cutting a second crop" do
      branding = create(:branding, :with_logo)
      manifest_icon = branding.icon_variants.find { |icon| icon[:sizes] == "192x192" && icon[:purpose] == "any" }[:variant]

      expect(branding.invite_icon.variation.transformations[:resize_to_fill]).to eq([ Branding::INVITE_ICON_SIZE, Branding::INVITE_ICON_SIZE ])
      expect(branding.invite_icon.variation.key).to eq(manifest_icon.variation.key)
    end

    it "is nil when a rejected upload left an attachment whose blob was never persisted" do
      branding = build(:branding, :with_logo)

      expect(branding.invite_icon).to be_nil
    end
  end

  describe "#apple_touch_icon" do
    it "is nil when no logo is attached" do
      branding = create(:branding)

      expect(branding.apple_touch_icon).to be_nil
    end

    it "fills a 180 square jpeg and flattens transparency onto a white background, so iOS shows no black corners" do
      branding = create(:branding, :with_logo)

      transformations = branding.apple_touch_icon.variation.transformations
      expect(transformations[:resize_to_fill]).to eq([ 180, 180 ])
      expect(transformations[:format]).to eq(:jpeg)
      expect(transformations[:saver]).to eq(background: [ 255, 255, 255 ], Q: 90)
    end

    it "renders a transparent logo as an opaque 180 square with white corners" do
      transparent_logo = Vips::Image.black(600, 400, bands: 4).copy(interpretation: :srgb).pngsave_buffer
      branding = build(:branding)
      branding.logo.attach(io: StringIO.new(transparent_logo), filename: "logo.png", content_type: "image/png")
      branding.save!

      icon = Vips::Image.new_from_buffer(branding.apple_touch_icon.processed.download, "")

      expect(icon.size).to eq([ 180, 180 ])
      expect(icon.has_alpha?).to be(false)
      expect(icon.getpoint(0, 0)).to eq([ 255, 255, 255 ])
    end

    it "is nil when a rejected upload left an attachment whose blob was never persisted" do
      branding = build(:branding, :with_logo)

      expect(branding.apple_touch_icon).to be_nil
    end
  end

  describe "#owner_app_icon" do
    it "is nil when no logo is attached" do
      branding = create(:branding)

      expect(branding.owner_app_icon(size: 192, purpose: "any")).to be_nil
    end

    it "composes a 192 png the size of the icon with a full alpha channel" do
      branding = create(:branding, :with_logo)

      icon = branding.owner_app_icon(size: 192, purpose: "any")
      image = Vips::Image.new_from_buffer(icon[:data], "")

      expect(icon[:content_type]).to eq("image/png")
      expect(image.size).to eq([ 192, 192 ])
      expect(image.has_alpha?).to be(true)
    end

    it "paints the badge in the panel colour at the bottom-right corner" do
      branding = create(:branding, :with_wide_logo, panel_color: "#2F6FEB")

      icon = branding.owner_app_icon(size: 520, purpose: "any")
      image = Vips::Image.new_from_buffer(icon[:data], "")

      expect(image.getpoint(380, 300).first(3)).to eq([ 47, 111, 235 ])
      expect(image.getpoint(5, 5).first(3)).not_to eq([ 47, 111, 235 ])
    end

    it "shapes the badge as a rounded square, filling where a circle would leave the logo showing" do
      branding = create(:branding, :with_logo, panel_color: "#2F6FEB")

      icon = branding.owner_app_icon(size: 520, purpose: "any")
      image = Vips::Image.new_from_buffer(icon[:data], "")

      expect(image.getpoint(305, 305).first(3)).to eq([ 47, 111, 235 ])
      expect(image.getpoint(262, 262).first(3)).not_to eq([ 255, 255, 255 ])
    end

    it "rings the badge in white so it reads over any logo" do
      branding = create(:branding, :with_logo, panel_color: "#2F6FEB")

      icon = branding.owner_app_icon(size: 520, purpose: "any")
      image = Vips::Image.new_from_buffer(icon[:data], "")

      expect(image.getpoint(380, 270).first(3)).to eq([ 255, 255, 255 ])
      expect(image.getpoint(380, 250).first(3)).not_to eq([ 255, 255, 255 ])
      expect(image.getpoint(490, 380).first(3)).to eq([ 255, 255, 255 ])
    end

    it "serves the apple-touch purpose as an opaque jpeg with no alpha" do
      transparent_logo = Vips::Image.black(600, 400, bands: 4).copy(interpretation: :srgb).pngsave_buffer
      branding = build(:branding)
      branding.logo.attach(io: StringIO.new(transparent_logo), filename: "logo.png", content_type: "image/png")
      branding.save!

      icon = branding.owner_app_icon(size: 180, purpose: "apple")
      image = Vips::Image.new_from_buffer(icon[:data], "")

      expect(icon[:content_type]).to eq("image/jpeg")
      expect(image.has_alpha?).to be(false)
      expect(image.getpoint(0, 0)).to eq([ 255, 255, 255 ])
    end

    it "converts a logo with a phone colour profile to standard colours, which would tint the badge otherwise" do
      solid = (Vips::Image.black(600, 600, bands: 3).copy(interpretation: :srgb) + [ 200, 80, 40 ]).cast(:uchar)
      branding = create(:branding, panel_color: "#2F6FEB")
      branding.update!(logo: { io: StringIO.new(solid.icc_export(output_profile: "p3").pngsave_buffer), filename: "logo.png", content_type: "image/png" })

      image = Vips::Image.new_from_buffer(branding.owner_app_icon(size: 520, purpose: "any")[:data], "")

      expect(image.get_fields).not_to include("icc-profile-data")
      expect(image.getpoint(5, 5).first(3).zip([ 200, 80, 40 ]).map { |drawn, original| (drawn - original).abs }.max).to be <= 5
      expect(image.getpoint(380, 300).first(3)).to eq([ 47, 111, 235 ])
    end

    it "composes from the tenant's own logo, never another tenant's" do
      tenant_b = create(:tenant)
      logo_b = (Vips::Image.black(10, 10, bands: 3).copy(interpretation: :srgb) + [ 10, 200, 10 ]).cast(:uchar).pngsave_buffer
      branding_b = build(:branding, tenant: tenant_b)
      branding_b.logo.attach(io: StringIO.new(logo_b), filename: "logo.png", content_type: "image/png")
      branding_b.save!

      tenant_a = create(:tenant)
      logo_a = (Vips::Image.black(10, 10, bands: 3).copy(interpretation: :srgb) + [ 200, 10, 10 ]).cast(:uchar).pngsave_buffer
      branding_a = build(:branding, tenant: tenant_a)
      branding_a.logo.attach(io: StringIO.new(logo_a), filename: "logo.png", content_type: "image/png")
      branding_a.save!

      icon_a = Vips::Image.new_from_buffer(branding_a.owner_app_icon(size: 192, purpose: "any")[:data], "")
      icon_b = Vips::Image.new_from_buffer(branding_b.owner_app_icon(size: 192, purpose: "any")[:data], "")

      expect(icon_a.getpoint(5, 5).first(3)).to eq([ 200, 10, 10 ])
      expect(icon_a.getpoint(5, 5).first(3)).not_to eq(icon_b.getpoint(5, 5).first(3))
    end
  end

  describe "#client_startup_image" do
    it "fills the device pixel size with the business gradient" do
      branding = create(:branding, :with_background, :with_logo)

      image = Vips::Image.new_from_buffer(branding.client_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      gradient = Branding::StartupPalette.new(Branding::ColorScale.new("#16324A")).gradient
      corners = [ image.getpoint(0, 0), image.getpoint(1169, 2531) ].map { |pixel| format("#%02x%02x%02x", *pixel) }
      expect(image.size).to eq([ 1170, 2532 ])
      expect(corners).to eq([ gradient.first, gradient.last ])
    end

    it "sizes and rounds the logo as drawn on the approved board" do
      branding = create(:branding, :with_background, :with_logo)

      image = Vips::Image.new_from_buffer(branding.client_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      row = image.crop(0, 1150, 1170, 5)
      left, _top, width, _height = row.find_trim(background: row.getpoint(5, 0), threshold: 40)
      expect(left).to be_within(2).of(321)
      expect(width).to be_within(4).of(528)
      top = (0...2532).find { |line| (image.getpoint(585, line)[0] - image.getpoint(5, line)[0]).abs > 10 }
      expect((image.getpoint(left + 8, top + 8)[2] - image.getpoint(5, top + 8)[2]).abs).to be < 20
    end

    it "draws the initial on a tile in the accent colour when there is no logo" do
      tenant = create(:tenant, name: "Zeta Studio")
      branding = create(:branding, :with_background, tenant: tenant)

      image = Vips::Image.new_from_buffer(branding.client_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      tile = image.crop(330, 1010, 510, 80)
      expect((tile == [ 240, 97, 122 ]).bandand.avg).to be > 100
      expect((image.crop(330, 900, 510, 500) == [ 14, 26, 36 ]).bandand.max).to eq(255)
    end

    it "leaves the tile without a letter when the establishment has no name yet" do
      branding = Branding.platform_default

      image = Vips::Image.new_from_buffer(branding.client_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      expect((image.crop(330, 900, 510, 500) == [ 79, 70, 229 ]).bandand.avg).to be > 180
    end

    it "still shows the name over the background when there is no logo" do
      branding = create(:branding, :with_background)

      image = Vips::Image.new_from_buffer(branding.client_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      expect(image.crop(100, 1500, 970, 200).max).to eq(255)
      expect(image.has_alpha?).to be(false)
    end

    it "centres the logo alone and leaves no name beneath it when there is a logo" do
      branding = create(:branding, :with_background, :with_logo)

      image = Vips::Image.new_from_buffer(branding.client_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      logo_top = (0...2532).find { |line| (image.getpoint(585, line)[0] - image.getpoint(5, line)[0]).abs > 10 }
      expect(logo_top).to be_within(2).of(1001)
      expect(image.crop(100, 1550, 970, 600).max).to be < 255
    end

    it "paints the business background in its own colour when the logo carries a phone colour profile" do
      profiled = Vips::Image.new_from_file("spec/fixtures/files/logo.png").icc_export(output_profile: "p3").pngsave_buffer
      branding = create(:branding, :with_background)
      branding.update!(logo: { io: StringIO.new(profiled), filename: "logo.png", content_type: "image/png" })

      image = Vips::Image.new_from_buffer(branding.client_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      expect(Vips::Image.new_from_buffer(profiled, "").get_fields).to include("icc-profile-data")
      expect(image.get_fields).not_to include("icc-profile-data")
    end

    it "composes from the tenant's own background, never another tenant's" do
      tenant_b = create(:tenant)
      branding_b = ActsAsTenant.with_tenant(tenant_b) { create(:branding, tenant: tenant_b) }
      branding_a = create(:branding, :with_background)
      device = { width: 390, height: 844, ratio: 3 }

      pixel_a = Vips::Image.new_from_buffer(branding_a.client_startup_image(**device)[:data], "").getpoint(0, 0)
      pixel_b = ActsAsTenant.with_tenant(tenant_b) { Vips::Image.new_from_buffer(branding_b.client_startup_image(**device)[:data], "").getpoint(0, 0) }

      expect(format("#%02x%02x%02x", *pixel_a)).to eq(Branding::StartupPalette.new(Branding::ColorScale.new("#16324A")).gradient.first)
      expect(pixel_a).not_to eq(pixel_b)
    end
  end

  describe "#owner_startup_image" do
    it "opens on the business background, not on the panel neutrals" do
      branding = create(:branding, :with_background, :with_logo, panel_color: "#2F6FEB")

      image = Vips::Image.new_from_buffer(branding.owner_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      expect(format("#%02x%02x%02x", *image.getpoint(0, 0))).to eq(Branding::StartupPalette.new(Branding::ColorScale.new("#16324A")).gradient.first)
    end

    it "keeps the calendar badge on the initial tile when there is no logo" do
      branding = create(:branding, :with_background, panel_color: "#2F6FEB")

      image = Vips::Image.new_from_buffer(branding.owner_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      _left, _top, width, _height = (image == [ 47, 111, 235 ]).bandand.find_trim(background: 0)
      expect(width).to be_within(8).of(184)
    end

    it "hangs the calendar badge in the panel colour over the corner of the logo" do
      branding = create(:branding, :with_background, :with_logo, panel_color: "#2F6FEB")

      image = Vips::Image.new_from_buffer(branding.owner_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      panel_pixels = (image == [ 47, 111, 235 ]).bandand
      left, top, width, height = panel_pixels.find_trim(background: 0)
      expect(width).to be_within(8).of(184)
      expect(height).to be_within(8).of(184)
      expect(left + width).to be_between(849, 880)
      expect(top).to be > 1100
    end

    it "keeps the app name and the business name beneath the logo" do
      branding = create(:branding, :with_background, :with_logo)

      image = Vips::Image.new_from_buffer(branding.owner_startup_image(width: 390, height: 844, ratio: 3)[:data], "")

      colors = Branding::StartupPalette.new(Branding::ColorScale.new("#16324A")).colors
      app_name, business_name = colors.values_at(:ink, :muted).map { |hex| hex.delete("#").scan(/../).map(&:hex) }
      expect((image.crop(100, 1450, 970, 170) == app_name).bandand.max).to eq(255)
      expect((image.crop(100, 1620, 970, 200) == business_name).bandand.max).to eq(255)
    end
  end

  describe "#startup_image_digest" do
    it "changes when the drawing itself is redesigned, so no cached image keeps the old look" do
      branding = create(:branding, :with_logo)
      digest_before = branding.startup_image_digest

      stub_const("Branding::ARTWORK_VERSION", Branding::ARTWORK_VERSION + 1)

      expect(branding.startup_image_digest).not_to eq(digest_before)
    end

    it "changes when the establishment is renamed" do
      tenant = create(:tenant, name: "Old Name")
      branding = create(:branding, tenant: tenant)
      digest_before = branding.startup_image_digest

      tenant.update!(name: "New Name")

      expect(branding.startup_image_digest).not_to eq(digest_before)
    end

    it "changes when the accent changes, which paints the tile without a logo" do
      branding = create(:branding, :with_background)
      digest_before = branding.startup_image_digest

      branding.update!(accent_hex: "#F2B33D")

      reloaded = ActsAsTenant.with_tenant(branding.tenant) { Branding.find(branding.id) }
      expect(reloaded.startup_image_digest).not_to eq(digest_before)
    end

    it "changes when the background changes" do
      branding = create(:branding, :with_background)
      digest_before = branding.startup_image_digest

      branding.update!(background_hex: "#1D4D36")

      expect(branding.startup_image_digest).not_to eq(digest_before)
    end

    it "changes when the logo is replaced" do
      branding = create(:branding, :with_logo)
      digest_before = branding.startup_image_digest

      branding.update!(logo: fixture_file_upload("spec/fixtures/files/logo-wide.png", "image/png"))

      expect(branding.startup_image_digest).not_to eq(digest_before)
    end

    it "survives the logo analysis, which touches the branding after the image was warmed" do
      branding = create(:branding, :with_logo)
      digest_before = branding.startup_image_digest

      travel(1.minute) { ActsAsTenant.with_tenant(branding.tenant) { branding.logo.analyze } }

      reloaded = ActsAsTenant.with_tenant(branding.tenant) { Branding.find(branding.id) }
      expect(reloaded.updated_at).to be > branding.created_at + 30.seconds
      expect(reloaded.startup_image_digest).to eq(digest_before)
    end

    it "stays computable for the platform default, which has no tenant" do
      expect(Branding.platform_default.startup_image_digest).to match(/\A[0-9a-f]{16}\z/)
    end
  end

  describe "#owner_icon_digest" do
    it "changes when the drawing itself is redesigned, so no cached image keeps the old look" do
      branding = create(:branding, :with_logo)
      digest_before = branding.owner_icon_digest

      stub_const("Branding::ARTWORK_VERSION", Branding::ARTWORK_VERSION + 1)

      expect(branding.owner_icon_digest).not_to eq(digest_before)
    end

    it "changes when the panel colour changes" do
      branding = create(:branding, :with_logo, panel_color: "#2F6FEB")

      before_digest = branding.owner_icon_digest
      branding.update!(panel_color: "#16324A")

      expect(branding.owner_icon_digest).not_to eq(before_digest)
    end

    it "changes when the logo is replaced" do
      branding = create(:branding, :with_logo)
      digest_before = branding.owner_icon_digest

      branding.update!(logo: fixture_file_upload("spec/fixtures/files/logo-wide.png", "image/png"))

      expect(branding.owner_icon_digest).not_to eq(digest_before)
    end

    it "survives the logo analysis, which touches the branding after the icon was warmed" do
      branding = create(:branding, :with_logo)
      digest_before = branding.owner_icon_digest

      travel(1.minute) { ActsAsTenant.with_tenant(branding.tenant) { branding.logo.analyze } }

      reloaded = ActsAsTenant.with_tenant(branding.tenant) { Branding.find(branding.id) }
      expect(reloaded.updated_at).to be > branding.created_at + 30.seconds
      expect(reloaded.owner_icon_digest).to eq(digest_before)
    end

    it "stays computable for the platform default, which has no tenant" do
      expect(Branding.platform_default.owner_icon_digest).to match(/\A[0-9a-f]{16}\z/)
    end
  end

  describe "logo_source validations" do
    it "accepts a real PNG logo_source assigned by signed id" do
      blob = ActiveStorage::Blob.create_and_upload!(
        io: File.open(Rails.root.join("spec/fixtures/files/logo.png")),
        filename: "logo.png",
        content_type: "image/png"
      )
      branding = build(:branding)

      branding.logo_source = blob.signed_id

      expect(branding).to be_valid
    end

    it "is invalid when logo_source bytes are not an image" do
      branding = build(:branding)
      branding.logo_source.attach(
        io: StringIO.new("not an image"),
        filename: "logo.png",
        content_type: "image/png"
      )

      expect(branding).not_to be_valid
      expect(branding.errors[:logo_source]).to eq([ Branding::INVALID_IMAGE_MESSAGE ])
    end

    it "is invalid when logo_source exceeds the pixel ceiling" do
      branding = build(:branding)
      branding.logo_source.attach(
        io: StringIO.new(Vips::Image.black(Branding::LOGO_MAX_PIXELS + 1, 1).pngsave_buffer),
        filename: "wide.png",
        content_type: "image/png"
      )

      expect(branding).not_to be_valid
      expect(branding.errors[:logo_source]).to eq([ Branding::OVERSIZED_IMAGE_MESSAGE ])
    end

    it "is invalid when the logo_source signed id points to a blob already attached to another tenant" do
      other_tenant = create(:tenant)
      other_branding = create(:branding, :with_logo_source, tenant: other_tenant)
      foreign_blob = other_branding.logo_source.blob
      branding = build(:branding)

      branding.logo_source = foreign_blob.signed_id

      expect(branding).not_to be_valid
      expect(branding.errors[:logo_source]).to eq([ Branding::FOREIGN_BLOB_MESSAGE ])
    end
  end

  describe "logo_frame" do
    it "stores a normalized frame when assigned a JSON string" do
      branding = build(:branding)

      branding.logo_frame = '{"scale":1.8,"x":0,"y":0}'

      expect(branding.logo_frame).to eq({ "scale" => 1.8, "x" => 0.0, "y" => 0.0 })
    end

    it "defaults to an empty frame" do
      expect(build(:branding).logo_frame).to eq({})
    end

    it "keeps each tenant's frame isolated" do
      other_tenant = create(:tenant)
      other_branding = create(:branding, tenant: other_tenant, logo_frame: '{"scale":2.0,"x":0.1,"y":0.1}')
      tenant = create(:tenant)
      branding = create(:branding, tenant: tenant, logo_frame: '{"scale":3.0,"x":-0.2,"y":0.2}')

      reloaded_branding = ActsAsTenant.with_tenant(tenant) { Branding.find(branding.id) }
      reloaded_other = ActsAsTenant.with_tenant(other_tenant) { Branding.find(other_branding.id) }

      expect(reloaded_branding.logo_frame).to eq({ "scale" => 3.0, "x" => -0.2, "y" => 0.2 })
      expect(reloaded_other.logo_frame).not_to eq(reloaded_branding.logo_frame)
    end
  end
end
