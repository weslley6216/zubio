require "rails_helper"

RSpec.describe "Owner onboarding final", type: :request do
  describe "GET /owner/onboarding/final" do
    it "installs as the Agenda app, not as the client app" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant, name: "Ana Lima")
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get owner_onboarding_final_path

      expect(Nokogiri::HTML5(response.body).at_css('link[rel="manifest"]')["href"]).to eq(owner_pwa_manifest_path)
    end

    it "shows the owner's first name, the full address, the copy and WhatsApp actions, and the summary" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant, name: "Ana Lima")
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)
      create(:service, tenant: tenant, name: "Corte", duration_minutes: 30)
      ActsAsTenant.with_tenant(tenant) { professional.replace_weekly_hours!(weekdays: [ 2, 3 ], opens_at: "09:00", closes_at: "18:00") }

      get owner_onboarding_final_path

      expect(response.body).to include("Sua página está no ar, Ana")
      expect(response.body).to include("barbearia-do-ze.zubio.com.br")
      expect(response.body).to include("Barbearia do Zé")
      expect(response.body).to include("1 serviço")
      expect(response.body).to include("30 min")
      expect(response.body).to include("wa.me")
    end

    it "bands the weekly schedule in the summary, like the canvas" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant, name: "Ana Lima")
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_weekly_hours!(weekdays: (2..6).to_a, opens_at: "09:00", closes_at: "18:00") }

      get owner_onboarding_final_path

      expect(response.body).to include("Ter a Sáb")
      expect(response.body).to include("09:00–18:00")
    end

    it "lays each summary value beside its label on the same row" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant, name: "Ana Lima")
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)
      create(:service, tenant: tenant, name: "Corte", duration_minutes: 30)
      ActsAsTenant.with_tenant(tenant) { professional.replace_weekly_hours!(weekdays: (2..6).to_a, opens_at: "09:00", closes_at: "18:00") }

      get owner_onboarding_final_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_xpath("//*[@data-summary-value][text()='09:00–18:00']/..").text).to include("Ter a Sáb")
      expect(document.at_xpath("//*[@data-summary-value][text()='30 min']/..").text).to include("1 serviço")
    end

    it "names the missing service and leads back to registering one" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_final_path

      expect(response.body).to include("Nenhum serviço cadastrado")
      expect(response.body).to include(%(href="#{new_owner_service_path}"))
    end

    it "sends a tenant still mid-onboarding to the onboarding document instead" do
      tenant = create(:tenant, :onboarding, subdomain: "barbearia-do-ze")
      sign_in_owner(create(:user, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_final_path

      expect(response).to redirect_to(owner_onboarding_path)
    end

    it "lets a tenant who has finished onboarding reach the panel, with no way back into setup" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      sign_in_owner(create(:user, tenant: tenant, name: "Ana Lima"))

      get owner_appointments_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include(owner_onboarding_path)
    end

    it "does not leak another tenant's summary, but shows its own" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      sign_in_owner(create(:user, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_final_path

      expect(response.body).not_to include("Estúdio Aurora")
      expect(response.body).not_to include(other_tenant.canonical_host)
      expect(response.body).to include("Barbearia do Zé")
      expect(response.body).to include(tenant.canonical_host)
    end

    it "spans the colored band across the window and keeps the body in a column" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_final_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("main")["class"].split).not_to include("max-w-md")
      expect(document.at_css("main > :first-child")["class"].split).not_to include("max-w-md")
      expect(document.at_css("main > :first-child > :first-child")["class"].split).to include("max-w-md")
      expect(document.at_css("main > :nth-child(2)")["class"].split).to include("max-w-md")
    end

    it "sums the distinct service durations in ascending order, like the canvas" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant, name: "Ana Lima")
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)
      create(:service, tenant: tenant, name: "Corte + barba", duration_minutes: 60)
      create(:service, tenant: tenant, name: "Corte na máquina", duration_minutes: 30)
      create(:service, tenant: tenant, name: "Pezinho", duration_minutes: 30)

      get owner_onboarding_final_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_xpath("//*[@data-summary-value][contains(text(),'min')]").text).to eq("30 min · 1 h")
    end

    it "counts only the current tenant's services in the summary, not another tenant's" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      owner = create(:user, tenant: tenant, name: "Ana Lima")
      sign_in_owner(owner)
      create(:service, tenant: tenant, name: "Corte", duration_minutes: 30)
      ActsAsTenant.with_tenant(other_tenant) { create(:service, tenant: other_tenant, name: "Sessão", duration_minutes: 50) }

      get owner_onboarding_final_path

      expect(response.body).to include("1 serviço")
      expect(response.body).to include("30 min")
      expect(response.body).not_to include("50 min")
    end
  end
end
