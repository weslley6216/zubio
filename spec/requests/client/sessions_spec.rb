require "rails_helper"

RSpec.describe "Client session", type: :request do
  let(:tenant) { create(:tenant) }
  let(:service) { create(:service, tenant: tenant) }
  let(:client) { create(:client, tenant: tenant) }

  before { host! "#{tenant.subdomain}.zubio.com.br" }

  describe "GET /session/new (prancheta 17)" do
    it "offers Google and no-account for a tapped service without a session" do
      get new_client_session_path(service_id: service.id)

      expect(response.body).to include("Entre para agendar", "Continuar com o Google", "Continuar sem conta")
      expect(response.body).to include(%(href="#{new_client_service_booking_path(service)}"))
      expect(response.body).to include("Entre para marcar e acompanhar seus horários.")
      expect(response.body).not_to include("seus horários na")
    end

    it "paints the logo-less initial on the theme card instead of the brand accent" do
      get new_client_session_path(service_id: service.id)

      initial = Nokogiri::HTML5(response.body).at_css("[data-brand-initial]")
      expect(initial["class"]).to include("bg-(--theme-card)")
      expect(initial["class"]).not_to include("bg-brand-accent")
    end
  end

  describe "GET /session/new no modo lista" do
    it "offers Google to see my appointments, without the guest option, when no service is tapped" do
      get new_client_session_path

      expect(response.body).to include("Entre para agendar", "Continuar com o Google")
      expect(response.body).not_to include("Continuar sem conta")
      google_href = Nokogiri::HTML5(response.body).at_css("[data-google-button]")["href"]
      expect(google_href).to include("appointments=1")
      expect(google_href).not_to include("service=")
    end
  end

  describe "DELETE /session (logout)" do
    it "clears the client session and returns to the establishment" do
      service
      sign_in_client(client)

      delete client_session_path

      expect(response).to redirect_to(establishment_path)
      follow_redirect!
      expect(response.body).to include(%(href="#{new_client_session_path(service_id: service.id)}"))
    end
  end

  describe "cross-tenant isolation" do
    it "does not authenticate a client cookie from another establishment" do
      other_tenant = create(:tenant, subdomain: "other-salon")
      sign_in_client(client)
      stale_cookie = cookies[:client_id]

      host! "#{other_tenant.subdomain}.zubio.com.br"
      cookies[:client_id] = stale_cookie

      get client_my_appointments_path

      expect(response).to redirect_to(establishment_path)
    end

    it "authenticates the client cookie on its own establishment" do
      sign_in_client(client)

      get client_my_appointments_path

      expect(response).not_to redirect_to(establishment_path)
    end
  end

  describe "a client session is not an owner session" do
    it "lets an owner session reach the owner dashboard" do
      owner = create(:user, tenant: tenant)
      sign_in_owner(owner)

      get owner_appointments_path

      expect(response).not_to redirect_to(new_owner_session_path)
    end

    it "treats a logged-in client as a visitor on owner routes" do
      sign_in_client(client)

      get owner_appointments_path

      expect(response).to redirect_to(new_owner_session_path)
    end
  end
end
