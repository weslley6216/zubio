require "rails_helper"

RSpec.describe "Owner brand color combos", type: :request do
  let(:tenant) { create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }
  let(:owner) { create(:user, tenant: tenant, name: "José Souza", email: "ze@example.com", password: "s3cr3t123") }

  describe "GET /owner/brand_color_combos" do
    it "redirects to login when there is no owner session" do
      host! "#{tenant.subdomain}.zubio.com.br"

      get owner_brand_color_combos_path(brand: "#1E6FD0")

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "responds for an authenticated owner" do
      sign_in_owner(owner)

      get owner_brand_color_combos_path(brand: "#1E6FD0")

      expect(response).to have_http_status(:ok)
    end

    it "responds even while the owner's onboarding gate is still open" do
      tenant = create(:tenant, :onboarding, subdomain: "aberta", name: "Aberta")
      owner = create(:user, tenant: tenant, name: "Dono", email: "dono@example.com", password: "s3cr3t123")
      sign_in_owner(owner)

      get owner_brand_color_combos_path(brand: "#1E6FD0")

      expect(response).to have_http_status(:ok)
      expect(response).not_to be_redirect
    end

    it "returns a color-combos turbo frame with three combinations" do
      sign_in_owner(owner)

      get owner_brand_color_combos_path(brand: "#1E6FD0")

      document = Nokogiri::HTML5.fragment(response.body)
      expect(document.at_css(%(turbo-frame#color-combos))).to be_present
      expect(document.css(%(input[type="radio"][name="combo"])).size).to eq(3)
    end

    it "returns only combinations valid by the theme rules for a blue brand, in the blue family" do
      sign_in_owner(owner)

      get owner_brand_color_combos_path(brand: "#1E6FD0")

      document = Nokogiri::HTML5.fragment(response.body)
      document.css(%(input[type="radio"][name="combo"])).each do |radio|
        background = radio["data-background"]
        accent = radio["data-accent"]

        expect(Branding::Tones.new(role: :brand_background).valid?(background)).to be true
        expect(Branding::Tones.new(role: :brand_600, background: background).valid?(accent)).to be true
        expect(Branding::ColorScale.new(accent).hue).to be_within(40).of(210)
      end
    end

    it "falls back to the default suggestions when given no brand color" do
      sign_in_owner(owner)

      get owner_brand_color_combos_path

      document = Nokogiri::HTML5.fragment(response.body)
      accents = document.css(%(input[type="radio"][name="combo"])).map { |radio| radio["data-accent"] }
      expect(accents).to eq(Branding::Combos.new(brand: nil).to_a.map(&:accent))
    end

    it "falls back to the default suggestions when the brand is not a hex" do
      sign_in_owner(owner)

      get owner_brand_color_combos_path(brand: "lavanda")

      document = Nokogiri::HTML5.fragment(response.body)
      accents = document.css(%(input[type="radio"][name="combo"])).map { |radio| radio["data-accent"] }
      expect(accents).to eq(Branding::Combos.new(brand: nil).to_a.map(&:accent))
    end

    it "brings the swatch sheet that colors the combinations it returns" do
      sign_in_owner(owner)

      get owner_brand_color_combos_path(brand: "#1E6FD0")

      document = Nokogiri::HTML5.fragment(response.body)
      combos = Branding::Combos.new(brand: "#1E6FD0").to_a
      colors = combos.flat_map { |combo| [ combo.background, combo.accent, combo.card ] }
      expect(document.at_css("turbo-frame#color-combos link[rel=stylesheet]")["href"]).to eq("/swatches.css?colors=#{Branding::SwatchSheet.param(colors)}")
    end

    it "answers the same combinations on any establishment's host, reading nothing of its brand" do
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:branding, tenant: aurora, brand_600: "#F2B33D", brand_background: "#1F4D3A")
      create(:branding, :with_background, tenant: tenant)
      sign_in_owner(create(:user, tenant: aurora, email: "ana@example.com", password: "s3cr3t123"))
      get owner_brand_color_combos_path(brand: "#1E6FD0")
      on_aurora = response.body
      sign_in_owner(owner)

      get owner_brand_color_combos_path(brand: "#1E6FD0")

      expect(response.body).to eq(on_aurora)
      expect(response.body).not_to include("#F2B33D", "#1F4D3A", "#16324A")
    end

    it "caches the response publicly" do
      sign_in_owner(owner)

      get owner_brand_color_combos_path(brand: "#1E6FD0")

      expect(response.headers["Cache-Control"]).to include("public")
    end
  end
end
