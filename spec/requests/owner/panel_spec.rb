require "rails_helper"

RSpec.describe "Owner panel", type: :request do
  let(:tenant) { create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora") }
  let(:owner) { create(:user, :with_professional, tenant: tenant, name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123") }

  describe "GET /owner/panel" do
    it "redirects to login when there is no active session" do
      host! "#{tenant.subdomain}.zubio.com.br"

      get owner_panel_path

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "greets the owner and shows the host's share link" do
      sign_in_owner(owner)

      get owner_panel_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Olá, #{owner.name}")
      expect(response.body).to include("Este é o painel de #{tenant.name}")
      expect(response.body).to include(tenant.canonical_host)
      expect(response.body).to include(Components::Owner::ShareLink::LABEL)
    end

    it "offers Copiar and Enviar no WhatsApp on the share link, with no Abrir" do
      sign_in_owner(owner)

      get owner_panel_path

      expect(response.body).to include(Components::Owner::ShareLink::COPY_LABEL)
      expect(response.body).to include(Components::Owner::ShareLink::WHATSAPP_LABEL)
      expect(Nokogiri::HTML5(response.body).css("[data-share-open]")).to be_empty
    end

    it "shows the badged owner icon in the install invite when there is a logo" do
      create(:branding, :with_logo, tenant: tenant)
      sign_in_owner(owner)

      get owner_panel_path

      image = Nokogiri::HTML5(response.body).at_css("[data-controller='pwa-install'] img")
      expect(image["src"]).to start_with("/owner/app-icon")
    end

    describe "tenant isolation" do
      it "names the host establishment and never another tenant's" do
        other = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
        sign_in_owner(owner)

        get owner_panel_path

        expect(response.body).to include(tenant.name)
        expect(response.body).not_to include(other.name)
      end

      it "lists only the host's appointment for today and never another tenant's" do
        travel_to Time.zone.local(2026, 9, 8, 7, 0)
        other = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
        other_professional = create(:professional, tenant: other)
        other_service = create(:service, tenant: other, name: "Barba")
        other_client = create(:client, tenant: other, name: "Zé da Silva")
        ActsAsTenant.with_tenant(other) do
          create(:appointment, tenant: other, professional: other_professional, service: other_service, client: other_client, starts_at: Time.zone.local(2026, 9, 8, 10, 0))
        end
        service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
        client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
        ActsAsTenant.with_tenant(tenant) do
          create(:appointment, tenant: tenant, professional: owner.professional, service: service, client: client, starts_at: Time.zone.local(2026, 9, 8, 9, 45))
        end
        sign_in_owner(owner)

        get owner_panel_path

        expect(response.body).to include("Ana Paula Ribeiro")
        expect(response.body).not_to include("Zé da Silva")
        expect(response.body).not_to include("10:00")
      end
    end

    describe "the install invite" do
      it "holds the invite until the second visit when the tenant has no appointment" do
        sign_in_owner(owner)

        get owner_panel_path

        invite = Nokogiri::HTML5(response.body).at_css("[data-controller='pwa-install']")
        expect(invite["data-pwa-install-require-visit-value"]).not_to be_nil
      end

      it "drops the wait once an appointment exists" do
        service = create(:service, tenant: tenant)
        client = create(:client, tenant: tenant)
        ActsAsTenant.with_tenant(tenant) { create(:appointment, tenant: tenant, professional: owner.professional, service: service, client: client, starts_at: Time.current.change(hour: 9)) }
        sign_in_owner(owner)

        get owner_panel_path

        invite = Nokogiri::HTML5(response.body).at_css("[data-controller='pwa-install']")
        expect(invite["data-pwa-install-require-visit-value"]).to be_nil
      end

      it "counts only the current tenant's appointments for the invite timing" do
        other_tenant = create(:tenant, subdomain: "other-salon")
        other_professional = create(:user, :with_professional, tenant: other_tenant).professional
        other_service = create(:service, tenant: other_tenant)
        other_client = create(:client, tenant: other_tenant)
        ActsAsTenant.with_tenant(other_tenant) do
          create(:appointment, tenant: other_tenant, professional: other_professional, service: other_service, client: other_client, starts_at: Time.current.change(hour: 9))
        end
        sign_in_owner(owner)

        get owner_panel_path

        invite = Nokogiri::HTML5(response.body).at_css("[data-controller='pwa-install']")
        expect(invite["data-pwa-install-require-visit-value"]).not_to be_nil
      end
    end

    describe "the today card" do
      it "lists the day's appointments with time, duration, client, service and status" do
        travel_to Time.zone.local(2026, 9, 8, 7, 0)
        create(:working_hour, tenant: tenant, professional: owner.professional, weekday: 2, opens_at: "09:00", closes_at: "18:00")
        grooming = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45)
        henna = create(:service, tenant: tenant, name: "Design com henna", duration_minutes: 60)
        ana = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
        juliana = create(:client, tenant: tenant, name: "Juliana Prado")
        camila = create(:client, tenant: tenant, name: "Camila Nunes")
        ActsAsTenant.with_tenant(tenant) do
          create(:appointment, tenant: tenant, professional: owner.professional, service: grooming, client: ana, starts_at: Time.zone.local(2026, 9, 8, 9, 45))
          create(:appointment, tenant: tenant, professional: owner.professional, service: henna, client: juliana, starts_at: Time.zone.local(2026, 9, 8, 14, 0))
          create(:appointment, tenant: tenant, professional: owner.professional, service: grooming, client: camila, starts_at: Time.zone.local(2026, 9, 8, 18, 30))
        end
        sign_in_owner(owner)

        get owner_panel_path

        body = response.body
        expect(body).to include("3 atendimentos")
        expect(body).to include("09:45")
        expect(body).to include("45 min")
        expect(body).to include("Ana Paula Ribeiro")
        expect(body).to include("Design de sobrancelhas")
        expect(body).to include("Design com henna")
        expect(body).to include(Components::Owner::AppointmentRow::OUT_OF_HOURS_LABEL)
        expect(body).to include(%(href="#{owner_appointments_path(day: Date.current.iso8601)}"))
      end

      it "shows the empty copy and no row when the day has no appointment" do
        sign_in_owner(owner)

        get owner_panel_path

        document = Nokogiri::HTML5(response.body)
        expect(response.body).to include("Nenhum agendamento hoje.")
        expect(document.css("[data-today-row]")).to be_empty
      end

      it "excludes a cancelled appointment from the count and the list" do
        travel_to Time.zone.local(2026, 9, 8, 7, 0)
        service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
        confirmed_client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
        cancelled_client = create(:client, tenant: tenant, name: "Juliana Prado")
        ActsAsTenant.with_tenant(tenant) do
          create(:appointment, tenant: tenant, professional: owner.professional, service: service, client: confirmed_client, starts_at: Time.zone.local(2026, 9, 8, 9, 45))
          create(:appointment, :cancelled, tenant: tenant, professional: owner.professional, service: service, client: cancelled_client, starts_at: Time.zone.local(2026, 9, 8, 14, 0))
        end
        sign_in_owner(owner)

        get owner_panel_path

        expect(response.body).to include("1 atendimento")
        expect(response.body).to include("Ana Paula Ribeiro")
        expect(response.body).not_to include("Juliana Prado")
      end

      it "does not crash when the owner has no professional of their own" do
        travel_to Time.zone.local(2026, 9, 8, 7, 0)
        professional = create(:professional, tenant: tenant)
        service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
        client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
        ActsAsTenant.with_tenant(tenant) { create(:appointment, tenant: tenant, professional: professional, service: service, client: client, starts_at: Time.zone.local(2026, 9, 8, 9, 45)) }
        owner_without_professional = create(:user, tenant: tenant, name: "Ana Lima", email: "ana-sem-profissional@example.com", password: "s3cr3t123")
        sign_in_owner(owner_without_professional)

        get owner_panel_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Ana Paula Ribeiro")
      end

      it "queries the database the same number of times for many appointments as for one" do
        travel_to Time.zone.local(2026, 9, 8, 7, 0)
        service = create(:service, tenant: tenant)
        client = create(:client, tenant: tenant)
        ActsAsTenant.with_tenant(tenant) { create(:appointment, tenant: tenant, professional: owner.professional, service: service, client: client, starts_at: Time.zone.local(2026, 9, 8, 9, 0)) }
        sign_in_owner(owner)

        single = count_queries { get owner_panel_path }

        ActsAsTenant.with_tenant(tenant) do
          4.times { |index| create(:appointment, tenant: tenant, professional: owner.professional, service: service, client: create(:client, tenant: tenant), starts_at: Time.zone.local(2026, 9, 8, 10 + index, 0)) }
        end
        many = count_queries { get owner_panel_path }

        expect(single).to be_positive
        expect(many).to eq(single)
      end
    end
  end
end
