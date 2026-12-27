require "rails_helper"

RSpec.describe "Client WhatsApp step", type: :system, js: true do
  it "keeps the WhatsApp field at a zoom-safe size on a phone" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    service = create(:service, tenant: tenant)
    token = Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro", "service" => service.id }, expires_in: 15.minutes
    )

    visit new_client_account_phone_url(host: "#{tenant.subdomain}.zubio.com.br", token: token)

    expect(page).to have_content("Qual é o seu WhatsApp?")
    expect(page).to keep_fields_zoom_safe
    expect(page).to fit_the_phone_width
  end

  it "masks the typed WhatsApp as (DD) 9XXXX-XXXX" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    service = create(:service, tenant: tenant)
    token = Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro", "service" => service.id }, expires_in: 15.minutes
    )
    visit new_client_account_phone_url(host: "#{tenant.subdomain}.zubio.com.br", token: token)

    fill_in "WhatsApp", with: "11988771234"

    expect(page).to have_field("phone", with: "(11) 98877-1234")
  end

  %w[light dark].each do |scheme|
    it "focuses the refused WhatsApp, keeps what was typed and reads over the card in #{scheme}" do
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:branding, :with_background, tenant: tenant)
      token = Rails.application.message_verifier(:client_google_identity).generate(
        { "tenant" => tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro", "service" => nil }, expires_in: 15.minutes
      )
      emulate_color_scheme(scheme)
      visit new_client_account_phone_url(host: "#{tenant.subdomain}.zubio.com.br", token: token)
      fill_in "WhatsApp", with: "1198877"

      click_button "Continuar"

      expect(page).to have_css("#phone_error", text: "Informe seu WhatsApp com DDD.")
      expect(page).to have_css("#phone:focus[aria-invalid='true'][aria-describedby='phone_error']")
      expect(page).to have_field("phone", with: "(11) 9887-7")
      expect(contrast_against("#phone_error", "[data-phone-card]")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(page).to fit_the_phone_width
    end
  end
end
