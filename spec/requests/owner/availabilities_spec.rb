require "rails_helper"

RSpec.describe "Owner availability preview", type: :request do
  let(:tenant) { create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora") }
  let(:owner) { create(:user, :with_professional, tenant: tenant, name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123") }
  let(:professional) { owner.professional }

  describe "GET /owner/availability" do
    it "offers the free slots of the chosen day and service" do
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

    it "recomputes the grid for the duration of the chosen service" do
      create(:branding, tenant: tenant)
      create(:service, tenant: tenant, name: "A long one", duration_minutes: 45)
      short_service = create(:service, tenant: tenant, name: "Short one", duration_minutes: 30)
      day = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: day.wday, opens_at: "09:00", closes_at: "10:30")
      sign_in_owner(owner)

      get owner_availability_path(service_id: short_service.id, day: day.iso8601)

      expect(Nokogiri::HTML5(response.body).css("[data-slot]").map { |slot| slot.text.strip }).to eq([ "09:00", "09:30", "10:00" ])
    end

    it "answers a frame request with only the grid of the chosen service and day" do
      create(:branding, tenant: tenant)
      create(:service, tenant: tenant, name: "A long one", duration_minutes: 45)
      short_service = create(:service, tenant: tenant, name: "Short one", duration_minutes: 30)
      day = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: day.wday, opens_at: "09:00", closes_at: "10:30")
      sign_in_owner(owner)

      get owner_availability_path(service_id: short_service.id, day: day.iso8601), headers: { "Turbo-Frame" => Components::Client::Bookings::Grid::FRAME_ID }

      document = Nokogiri::HTML5(response.body)
      expect(document.css("[data-slot]").map { |slot| slot.text.strip }).to eq([ "09:00", "09:30", "10:00" ])
      expect(document.at_css("[data-day-selector]")).to be_nil
    end

    it "says the day is closed inside the frame too" do
      create(:branding, tenant: tenant)
      service = create(:service, tenant: tenant)
      day = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: day.wday)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: day)
      sign_in_owner(owner)

      get owner_availability_path(service_id: service.id, day: day.iso8601), headers: { "Turbo-Frame" => Components::Client::Bookings::Grid::FRAME_ID }

      expect(response.body).to include(I18n.t("owner.availabilities.closed_day"))
    end

    it "says the day is closed on a day off that had no working hours anyway" do
      create(:branding, tenant: tenant)
      service = create(:service, tenant: tenant)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: tuesday.wday)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: tuesday + 1)
      sign_in_owner(owner)

      get owner_availability_path(service_id: service.id, day: (tuesday + 1).iso8601)

      expect(response.body).to include(I18n.t("owner.availabilities.closed_day"))
    end

    it "404s on a service of another tenant" do
      foreign_service = create(:service, tenant: create(:tenant))
      create(:branding, tenant: tenant)
      create(:service, tenant: tenant)
      sign_in_owner(owner)

      get owner_availability_path(service_id: foreign_service.id)

      expect(response).to have_http_status(:not_found)
    end

    it "strikes the taken slot through and keeps the free one" do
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

    it "offers the coming days from today on with the shown day marked" do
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

    it "says there is no service on a day without working hours" do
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

    it "says the day is closed on a day off" do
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

    it "invites to add the first service when none is active" do
      create(:branding, tenant: tenant)
      sign_in_owner(owner)

      get owner_availability_path

      document = Nokogiri::HTML5(response.body)
      expect(response.body).to include(Views::Owner::Services::Index::FIRST_LABEL)
      expect(document.at_css("a[href='#{new_owner_service_path}']")).not_to be_nil
      expect(document.css("[data-slot]")).to be_empty
    end

    it "invites to declare the working hours when nothing is published" do
      create(:branding, tenant: tenant)
      create(:service, tenant: tenant, duration_minutes: 45)
      sign_in_owner(owner)

      get owner_availability_path

      document = Nokogiri::HTML5(response.body)
      expect(response.body).to include(I18n.t("owner.availabilities.unpublished_cta"))
      expect(document.at_css("a[href='#{edit_owner_working_hours_path}']")).not_to be_nil
      expect(document.css("[data-slot]")).to be_empty
    end

    it "neither strikes a slot with another tenant's appointment nor leaks its data" do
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

    it "runs as many queries for the whole window as for a single day" do
      create(:branding, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      day = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: day.wday, opens_at: "09:00", closes_at: "12:00")
      sign_in_owner(owner)
      get owner_availability_path(service_id: service.id, day: day.iso8601)

      whole_window = count_queries { get owner_availability_path(service_id: service.id, day: day.iso8601) }
      allow(Appointment).to receive(:booking_window).and_return(day..day)
      single_day = count_queries { get owner_availability_path(service_id: service.id, day: day.iso8601) }

      expect(single_day).to be_positive
      expect(whole_window).to eq(single_day)
    end

    it "redirects a visitor without a session to the login and shows no slot" do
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
