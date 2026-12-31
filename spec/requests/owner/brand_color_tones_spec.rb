require "rails_helper"

RSpec.describe "Owner brand color tones", type: :request do
  let(:tenant) { create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }
  let(:owner) { create(:user, tenant: tenant, name: "José Souza", email: "ze@example.com", password: "s3cr3t123") }

  describe "GET /owner/brand_color_tones" do
    it "redirects to login when there is no owner session" do
      host! "#{tenant.subdomain}.zubio.com.br"

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF", hex: "#F0617A")

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "responds for an authenticated owner" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF", hex: "#F0617A")

      expect(response).to have_http_status(:ok)
    end

    it "responds even while the owner's onboarding gate is still open" do
      tenant = create(:tenant, :onboarding, subdomain: "aberta", name: "Aberta")
      owner = create(:user, tenant: tenant, name: "Dono", email: "dono@example.com", password: "s3cr3t123")
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF", hex: "#F0617A")

      expect(response).to have_http_status(:ok)
      expect(response).not_to be_redirect
    end

    it "returns all twelve hue groups as a tones turbo frame" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF", hex: "#F0617A")

      document = Nokogiri::HTML5.fragment(response.body)
      expect(document.at_css(%(turbo-frame#tones-accent_hex))).to be_present
      expect(document.css("[data-tone-group]").size).to eq(12)
    end

    it "offers only tones valid over the given background, never echoing the invalid red" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF", hex: "#FF0000")

      document = Nokogiri::HTML5.fragment(response.body)
      expect(response.body).not_to include(%(value="#FF0000"))
      document.css(%(input[type="radio"])).each do |radio|
        tones = Branding::Tones.new(role: :accent_hex, background: "#0000FF")

        expect(tones.valid?(radio["value"])).to be true
      end
    end

    it "answers the same tones on any establishment's host, reading nothing of its brand" do
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:branding, tenant: aurora, accent_hex: "#F2B33D", background_hex: "#1F4D3A")
      create(:branding, :with_background, tenant: tenant)
      sign_in_owner(create(:user, tenant: aurora, email: "ana@example.com", password: "s3cr3t123"))
      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF", hex: "#FF0000")
      on_aurora = response.body
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF", hex: "#FF0000")

      expect(response.body).to eq(on_aurora)
      expect(response.body).to include("data-tone=")
      expect(response.body).not_to include("#F2B33D", "#1F4D3A", "#16324A", "#F0617A")
    end

    it "brings the combined role+background swatch sheet that colors and themes the tones it returns" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF", hex: "#F0617A")

      document = Nokogiri::HTML5.fragment(response.body)
      selected = Branding::Tones.new(role: :accent_hex, background: "#0000FF").nearest_valid("#F0617A")
      expect(document.at_css("turbo-frame#tones-accent_hex link[rel=stylesheet]")["href"]).to eq("/swatches.css?bg=%230000FF&hex=%23#{selected.delete_prefix('#')}&role=accent_hex")
    end

    it "prepends the exact hex as the first, checked tone of its own hue, with no advice, when it is already valid" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#16324A", hex: "#F0617A")

      document = Nokogiri::HTML5.fragment(response.body)
      active_hue = Branding::Tones.nearest_hue("#F0617A")
      first_tone = document.at_css(%([data-tone-group="#{active_hue}"] [data-tone]))
      expect(first_tone["value"]).to eq("#F0617A")
      expect(first_tone.key?("checked")).to be(true)
      expect(document.at_css(%([data-tone-advice]))).to be_nil
    end

    it "advertises the nearest valid tone, selected, when the given hex is invalid" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF", hex: "#FF0000")

      document = Nokogiri::HTML5.fragment(response.body)
      checked = document.at_css(%(input[type="radio"][checked]))
      expect(checked).to be_present
      expect(checked["value"]).not_to eq("#FF0000")
      expect(document.at_css(%([data-tone-advice]))).to be_present
    end

    it "checks the adjusted tone among the offered ones when the typed hex has a fractional hue" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#F6EEF2", hex: "#F0617A")

      document = Nokogiri::HTML5.fragment(response.body)
      expect(document.at_css(%(input[type="radio"][checked]))["value"]).to eq(Branding::Tones.new(role: :accent_hex, background: "#F6EEF2").nearest_valid("#F0617A"))
      expect(document.at_css(%([data-tone-advice]))).to be_present
    end

    it "caches the response publicly" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF", hex: "#F0617A")

      expect(response.headers["Cache-Control"]).to include("public")
    end

    it "responds for the panel role with its own tones frame" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "panel", hex: "#1D4ED8")

      document = Nokogiri::HTML5.fragment(response.body)
      expect(document.at_css(%(turbo-frame#tones-panel))).to be_present
    end

    it "rejects an unknown role" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "not_a_role", hex: "#F0617A")

      expect(response).to have_http_status(:not_found)
    end

    it "rejects a background outside the hex format" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "not-a-hex", hex: "#F0617A")

      expect(response).to have_http_status(:not_found)
    end

    it "answers not found when asked without a hex" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "accent_hex", bg: "#0000FF")

      expect(response).to have_http_status(:not_found)
    end

    it "returns only background tones the card stands out over" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "background_hex", hex: "#16324A")

      document = Nokogiri::HTML5.fragment(response.body)
      tones = Branding::Tones.new(role: :background_hex)
      offered = document.css(%(input[type="radio"])).map { |radio| radio["value"] }
      expect(offered).not_to be_empty
      expect(offered).to all(satisfy { |hex| tones.separates_card?(hex) })
    end

    it "leaves out the pale yellow background the card would vanish on" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "background_hex", hex: "#FFFFF0")

      expect(response.body).to include(%(value="#F3F3E2"))
      expect(response.body).not_to include(%(value="#FBFBDA"))
    end

    it "adjusts a typed white background to the nearest valid tone, with the advice" do
      sign_in_owner(owner)

      get owner_brand_color_tones_path(role: "background_hex", hex: "#FFFFFF")

      document = Nokogiri::HTML5.fragment(response.body)
      checked = document.at_css(%(input[type="radio"][checked]))
      expect(checked).to be_present
      expect(checked["value"]).not_to eq("#FFFFFF")
      expect(document.at_css(%([data-tone-advice]))).to be_present
    end
  end

  describe "GET /owner/brand_accent_swatches" do
    it "returns an accent-swatches turbo frame with as many samples as the palette offers" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#F6EEF2", selected: "#F0617A")

      document = Nokogiri::HTML5.fragment(response.body)
      expect(document.at_css(%(turbo-frame#accent-swatches))).to be_present
      expect(document.css(%(input[type="radio"])).size).to eq(Branding::Palette::ACCENTS.size)
    end

    it "offers only tones valid over the given background" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#F6EEF2", selected: "#F0617A")

      document = Nokogiri::HTML5.fragment(response.body)
      tones = Branding::Tones.new(role: :accent_hex, background: "#F6EEF2")
      document.css(%(input[type="radio"])).each do |radio|
        expect(tones.valid?(radio["value"])).to be true
      end
    end

    it "reajusts the selected accent to the nearest valid tone when the background invalidates it" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#F0617A", selected: "#F0617A")

      document = Nokogiri::HTML5.fragment(response.body)
      checked = document.at_css(%(input[type="radio"][checked]))
      expect(checked).to be_present
      expect(checked["value"]).not_to eq("#F0617A")
    end

    it "keeps each sample's palette slot, so a second background change still finds the chosen one" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#F0617A", selected: "#F0617A")

      document = Nokogiri::HTML5.fragment(response.body)
      expect(document.css(%(input[type="radio"])).map { |radio| radio["data-accent"] }).to eq(Branding::Palette::ACCENTS)
      expect(document.at_css("turbo-frame#accent-swatches link[rel=stylesheet]")["href"]).to start_with("/swatches.css?colors=")
    end

    it "caches the response publicly" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#F6EEF2", selected: "#F0617A")

      expect(response.headers["Cache-Control"]).to include("public")
    end

    it "states the background and the accent it was asked for" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#f0617a", selected: "#f2b33d")

      sheet = Nokogiri::HTML5.fragment(response.body).at_css("turbo-frame#accent-swatches link[rel=stylesheet]")
      expect(sheet["data-background"]).to eq("#F0617A")
      expect(sheet["data-choice"]).to eq("#F2B33D")
    end

    it "states the accent in use it was asked for, not the tone it became" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#F0617A", in_use: "#F0617A")

      sheet = Nokogiri::HTML5.fragment(response.body).at_css("turbo-frame#accent-swatches link[rel=stylesheet]")
      expect(sheet["data-choice"]).to eq("#F0617A")
    end

    it "advertises the tone adjustment when the background re-tones the accents" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#F0617A", selected: "#F0617A")

      document = Nokogiri::HTML5.fragment(response.body)
      expect(document.at_css(%([data-accent-advice]))).to be_present
    end

    it "does not advertise an adjustment when no accent needs re-toning" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#000000", selected: "#F0617A")

      document = Nokogiri::HTML5.fragment(response.body)
      expect(Branding::Palette.accent_suggestions(background: "#000000")).to eq(Branding::Palette::ACCENTS)
      expect(document.at_css(%([data-accent-advice]))).to be_nil
    end

    it "puts an accent from outside the palette first and checked, moved to a tone valid on the background" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#F4F6F8", in_use: "#4A90D9")

      expected = Branding::Tones.new(role: :accent_hex, background: "#F4F6F8").nearest_valid("#4A90D9")
      radios = Nokogiri::HTML5.fragment(response.body).css(%(input[type="radio"]))
      expect(radios.first["value"]).to eq(expected)
      expect(radios.first.key?("checked")).to be(true)
      expect(radios.size).to eq(Branding::Palette::ACCENTS.size + 1)
    end

    it "rejects an accent in use outside the hex format" do
      sign_in_owner(owner)

      get owner_brand_accent_swatches_path(bg: "#F4F6F8", in_use: "not-a-hex")

      expect(response).to have_http_status(:not_found)
    end
  end
end
