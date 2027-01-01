require "rails_helper"

RSpec.describe "Owner availability preview", type: :request do
  let(:tenant) { create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora") }
  let(:owner) { create(:user, :with_professional, tenant: tenant, name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123") }
  let(:professional) { owner.professional }

  describe "GET /owner/availability" do
    it "exibe os horários livres do dia e do serviço escolhidos" do
      create(:branding, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      day = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: day.wday, opens_at: "09:00", closes_at: "12:00")
      sign_in_owner(owner)

      get owner_availability_path(service_id: service.id, day: day.iso8601)

      expect(response.body).to include("09:00")
      expect(response.body).to include("09:45")
      expect(response.body).to include("10:30")
      expect(response.body).to include("11:15")
    end

    it "recalcula a grade para a duração do serviço escolhido" do
      create(:branding, tenant: tenant)
      long_service = create(:service, tenant: tenant, duration_minutes: 45)
      short_service = create(:service, tenant: tenant, duration_minutes: 30)
      day = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: day.wday, opens_at: "09:00", closes_at: "12:00")
      sign_in_owner(owner)

      get owner_availability_path(service_id: short_service.id, day: day.iso8601)
      expect(response.body).to include("09:30")

      get owner_availability_path(service_id: long_service.id, day: day.iso8601)
      expect(response.body).not_to include("09:30")
    end

    it "marca o horário ocupado como indisponível e mantém o livre" do
      create(:branding, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      day = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: day.wday, opens_at: "09:00", closes_at: "12:00")
      ActsAsTenant.with_tenant(tenant) { create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: day.in_time_zone.change(hour: 9, min: 45)) }
      sign_in_owner(owner)

      get owner_availability_path(service_id: service.id, day: day.iso8601)

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-slot-taken]").text.strip).to eq("09:45")
      expect(document.css("[data-slot]").map { |slot| slot.text.strip }).to include("09:00")
    end

    it "oferece os próximos dias a partir de hoje com o dia exibido marcado" do
      create(:branding, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      day = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: day.wday, opens_at: "09:00", closes_at: "12:00")
      sign_in_owner(owner)

      get owner_availability_path(service_id: service.id, day: day.iso8601)

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("a[data-day='#{Date.current.iso8601}']")).not_to be_nil
      current = document.at_css("a[aria-current='date']")
      expect(current["data-day"]).to eq(day.iso8601)
    end

    it "informa que não há atendimento num dia sem expediente" do
      create(:branding, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: tuesday.wday, opens_at: "09:00", closes_at: "12:00")
      wednesday = tuesday + 1
      sign_in_owner(owner)

      get owner_availability_path(service_id: service.id, day: wednesday.iso8601)

      expect(response.body).to include(Components::Client::Bookings::Grid::NO_SERVICE_MESSAGE)
      expect(Nokogiri::HTML5(response.body).css("[data-slot]")).to be_empty
    end

    it "informa que o dia está fechado numa folga" do
      create(:branding, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: tuesday.wday, opens_at: "09:00", closes_at: "12:00")
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: tuesday, closed: true)
      sign_in_owner(owner)

      get owner_availability_path(service_id: service.id, day: tuesday.iso8601)

      expect(response.body).to include(I18n.t("owner.availabilities.closed_day"))
      expect(response.body).not_to include(Components::Client::Bookings::Grid::NO_SERVICE_MESSAGE)
    end

    it "convida a cadastrar o primeiro serviço quando não há serviço ativo" do
      create(:branding, tenant: tenant)
      sign_in_owner(owner)

      get owner_availability_path

      document = Nokogiri::HTML5(response.body)
      expect(response.body).to include(Views::Owner::Services::Index::FIRST_LABEL)
      expect(document.at_css("a[href='#{new_owner_service_path}']")).not_to be_nil
      expect(document.css("[data-slot]")).to be_empty
    end

    it "convida a declarar o expediente quando nada foi publicado" do
      create(:branding, tenant: tenant)
      create(:service, tenant: tenant, duration_minutes: 45)
      sign_in_owner(owner)

      get owner_availability_path

      document = Nokogiri::HTML5(response.body)
      expect(response.body).to include(I18n.t("owner.availabilities.unpublished_cta"))
      expect(document.at_css("a[href='#{edit_owner_working_hours_path}']")).not_to be_nil
      expect(document.css("[data-slot]")).to be_empty
    end

    it "não risca horário com agendamento de outro tenant e não vaza dado dele" do
      other = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      day = Date.current.next_week(:tuesday)
      ActsAsTenant.with_tenant(other) do
        other_professional = create(:professional, tenant: other)
        create(:working_hour, tenant: other, professional: other_professional, weekday: day.wday, opens_at: "09:00", closes_at: "12:00")
        other_service = create(:service, tenant: other, name: "Corte do Zé", duration_minutes: 45)
        other_client = create(:client, tenant: other, name: "Cliente do Zé")
        create(:appointment, tenant: other, professional: other_professional, service: other_service, client: other_client, starts_at: day.in_time_zone.change(hour: 9))
      end
      create(:branding, tenant: tenant)
      service = create(:service, tenant: tenant, name: "Corte do Studio", duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: day.wday, opens_at: "09:00", closes_at: "12:00")
      sign_in_owner(owner)

      get owner_availability_path(service_id: service.id, day: day.iso8601)

      document = Nokogiri::HTML5(response.body)
      expect(document.css("[data-slot]").map { |slot| slot.text.strip }).to include("09:00")
      expect(response.body).not_to include("Corte do Zé")
      expect(response.body).not_to include("Cliente do Zé")
      expect(response.body).to include("Corte do Studio")
    end

    it "faz o mesmo número de queries com um dia e com muitos" do
      create(:branding, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      day = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: day.wday, opens_at: "09:00", closes_at: "12:00")
      ActsAsTenant.with_tenant(tenant) { create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: day.in_time_zone.change(hour: 9)) }
      sign_in_owner(owner)

      single = count_queries { get owner_availability_path(service_id: service.id, day: day.iso8601) }

      (1..3).each do |week|
        later = day + (week * 7)
        ActsAsTenant.with_tenant(tenant) { create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: later.in_time_zone.change(hour: 9)) }
      end
      many = count_queries { get owner_availability_path(service_id: service.id, day: day.iso8601) }

      expect(single).to be_positive
      expect(many).to eq(single)
    end

    it "redireciona o visitante sem sessão para o login sem vazar horário" do
      create(:branding, tenant: tenant)
      create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: Date.current.wday, opens_at: "09:00", closes_at: "18:00")
      host! "estudio-aurora.zubio.com.br"

      get owner_availability_path

      expect(response).to redirect_to(new_owner_session_path)
      expect(response.body).not_to include("09:00")
    end
  end
end
