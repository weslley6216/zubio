require "rails_helper"

RSpec.describe "Client account phone", type: :request do
  let(:tenant) { create(:tenant) }
  let(:service) { create(:service, tenant: tenant) }

  before { host! "#{tenant.subdomain}.zubio.com.br" }

  let(:identity_token) do
    Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro", "service" => service.id }, expires_in: 15.minutes
    )
  end

  it "shows the WhatsApp step with the Google name prefilled" do
    get new_client_account_phone_path(token: identity_token)

    expect(response.body).to include("Qual é o seu WhatsApp?", "Ana Paula Ribeiro")
    expect(response.body).to include("Usamos só para falar dos seus horários. Pedimos só desta vez.")
    expect(response.body).not_to include("fala com você sobre seus horários")
  end

  it "themes the phone field with a visible focus ring" do
    get new_client_account_phone_path(token: identity_token)

    expect(response.body).to include("(--theme-focus)")
    expect(response.body).to include("(--theme-field-line)")
  end

  it "links the account, starts the session and lands on the service booking" do
    post client_account_phone_path, params: { token: identity_token, phone: "(11) 98877-1234" }

    client = ActsAsTenant.with_tenant(tenant) { Client.find_by(google_uid: "g-1") }
    expect(client.account_linked_at).to be_present
    expect(response).to redirect_to(new_client_service_booking_path(service.id))
  end

  it "lands on the service booking with the chosen time" do
    starts_at = Time.zone.local(2026, 9, 8, 10, 20).iso8601
    token = Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro",
        "service" => service.id, "starts_at" => starts_at }, expires_in: 15.minutes
    )

    post client_account_phone_path, params: { token: token, phone: "(11) 98877-1234" }

    expect(response).to redirect_to(new_client_service_booking_path(service.id, starts_at: starts_at))
  end

  it "lands on the establishment when the identity carries no service" do
    serviceless_token = Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro", "service" => nil }, expires_in: 15.minutes
    )

    post client_account_phone_path, params: { token: serviceless_token, phone: "(11) 98877-1234" }

    expect(response).to redirect_to(establishment_path)
  end

  it "sends a brand-new account that came for the list straight to my appointments" do
    list_token = Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro", "appointments" => "1" }, expires_in: 15.minutes
    )

    post client_account_phone_path, params: { token: list_token, phone: "(11) 98877-1234" }

    expect(response).to redirect_to(client_my_appointments_path)
  end

  it "reuses a phone-only client without claiming its past appointments" do
    create(:client, tenant: tenant, phone: "11988771234")

    post client_account_phone_path, params: { token: identity_token, phone: "(11) 98877-1234" }

    expect(ActsAsTenant.with_tenant(tenant) { Client.count }).to eq(1)
    linked = ActsAsTenant.with_tenant(tenant) { Client.find_by(phone: "11988771234") }
    expect(linked.account_linked_at).to be_present
  end

  it "refuses a WhatsApp already linked to another Google account" do
    ActsAsTenant.with_tenant(tenant) { Client.link_google!(uid: "g-A", email: "a@gmail.com", name: "A", phone: "11988771234") }
    other_account_token = Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => tenant.subdomain, "uid" => "g-B", "email" => "b@gmail.com", "name" => "B", "service" => service.id }, expires_in: 15.minutes
    )

    post client_account_phone_path, params: { token: other_account_token, phone: "(11) 98877-1234" }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include(Client::PHONE_TAKEN_MESSAGE)
    linked = ActsAsTenant.with_tenant(tenant) { Client.find_by(phone: "11988771234") }
    expect(linked.google_uid).to eq("g-A")
  end

  it "re-renders the step for a phone too short to be a phone" do
    post client_account_phone_path, params: { token: identity_token, phone: "1198877" }

    expect(response).to have_http_status(:unprocessable_content)
    expect(ActsAsTenant.with_tenant(tenant) { Client.where(google_uid: "g-1") }).to be_empty
  end

  it "treats a brand-new account as first time in another tenant" do
    aurora = create(:tenant, name: "Estúdio Aurora")
    aurora_client = ActsAsTenant.with_tenant(aurora) { Client.link_google!(uid: "g-1", email: "ana@gmail.com", name: "Ana", phone: "21977665544") }

    post client_account_phone_path, params: { token: identity_token, phone: "(11) 98877-1234" }

    ze_client = ActsAsTenant.with_tenant(tenant) { Client.find_by(google_uid: "g-1") }
    expect(ze_client).to be_present
    expect(ze_client.id).not_to eq(aurora_client.id)
    expect(ze_client.phone).to eq("11988771234")
    expect(aurora_client.reload.phone).to eq("21977665544")
  end

  it "refuses an identity token minted for another tenant" do
    other_tenant = create(:tenant, name: "Estúdio Aurora")
    foreign_token = Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => other_tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro", "service" => service.id },
      expires_in: 15.minutes
    )

    post client_account_phone_path, params: { token: foreign_token, phone: "(11) 98877-1234" }

    expect(response).to redirect_to(establishment_path)
    expect(ActsAsTenant.with_tenant(tenant) { Client.where(google_uid: "g-1") }).to be_empty
  end

  it "refuses an identity token with a tampered signature" do
    get new_client_account_phone_path(token: "#{identity_token}x")

    expect(response).to redirect_to(establishment_path)
  end

  it "claims the receipt's appointment when the WhatsApp matches" do
    guest = create(:client, tenant: tenant, phone: "11988771234")
    appointment = create(:appointment, tenant: tenant, client: guest)
    token = Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro", "service" => service.id,
        "appointment_token" => appointment.cancel_token }, expires_in: 15.minutes
    )

    post client_account_phone_path, params: { token: token, phone: "(11) 98877-1234" }

    expect(appointment.reload.claimed_at).to be_present
    expect(response).to redirect_to(client_my_appointments_path)
  end

  it "links the account but claims nothing when the WhatsApp differs" do
    guest = create(:client, tenant: tenant, phone: "11988771234")
    appointment = create(:appointment, tenant: tenant, client: guest)
    token = Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro", "service" => service.id,
        "appointment_token" => appointment.cancel_token }, expires_in: 15.minutes
    )

    post client_account_phone_path, params: { token: token, phone: "(11) 97766-5544" }

    linked = ActsAsTenant.with_tenant(tenant) { Client.find_by(google_uid: "g-1") }
    expect(linked.account_linked_at).to be_present
    expect(appointment.reload.claimed_at).to be_nil
  end

  it "ignores an appointment token from another tenant" do
    ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    ze_guest = create(:client, tenant: ze, phone: "11988771234")
    ze_appointment = create(:appointment, tenant: ze, client: ze_guest)
    guest = create(:client, tenant: tenant, phone: "11988771234")
    create(:appointment, tenant: tenant, client: guest)
    token = Rails.application.message_verifier(:client_google_identity).generate(
      { "tenant" => tenant.subdomain, "uid" => "g-1", "email" => "ana@gmail.com", "name" => "Ana Paula Ribeiro", "service" => service.id,
        "appointment_token" => ze_appointment.cancel_token }, expires_in: 15.minutes
    )

    post client_account_phone_path, params: { token: token, phone: "(11) 98877-1234" }

    expect(ze_appointment.reload.claimed_at).to be_nil
    linked = ActsAsTenant.with_tenant(tenant) { Client.find_by(google_uid: "g-1") }
    expect(linked.account_linked_at).to be_present
  end

  it "claims nothing for an identity without an appointment token" do
    appointment = create(:appointment, tenant: tenant, client: create(:client, tenant: tenant, phone: "11988771234"))

    post client_account_phone_path, params: { token: identity_token, phone: "(11) 98877-1234" }

    expect(appointment.reload.claimed_at).to be_nil
    expect(response).to redirect_to(new_client_service_booking_path(service.id))
  end
end
