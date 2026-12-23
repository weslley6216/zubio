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
end
