require "rails_helper"

RSpec.describe "Public booking day and time selection", type: :request do
  let(:tenant) { create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora") }

  it "offers the free slots of the chosen day for the service" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601)

    expect(response).to have_http_status(:ok)
    expect(Nokogiri::HTML5(response.body).css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to eq([ "09:00", "09:45", "10:30", "11:15" ])
    expect(response.body).to include("Design de sobrancelhas")
  end

  it "themes the guest data fields with a visible focus ring" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
    create(:working_hour, tenant: tenant, professional: professional, weekday: Date.current.wday, opens_at: "09:00", closes_at: "18:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service)

    expect(response.body).to include("(--theme-focus)")
    expect(response.body).to include("(--theme-field-line)")
  end

  it "disables native prefetch on the bookable day pills" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601)

    pill = Nokogiri::HTML5(response.body).at_css("a[data-day='#{tuesday.iso8601}']")
    expect(pill["data-turbo-prefetch"]).to eq("false")
  end

  it "strikes a taken slot through and still offers the free ones" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: tuesday.in_time_zone.change(hour: 9, min: 45))
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601)

    document = Nokogiri::HTML5(response.body)
    expect(document.css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to eq([ "09:00", "10:30", "11:15" ])
    taken = document.css("[data-slots] [data-slot-taken]")
    expect(taken.map { |slot| slot.text.strip }).to eq([ "09:45" ])
    expect(taken.first["aria-label"]).to eq("09:45, ocupado")
    expect(taken.first["class"]).to include("line-through")
  end

  it "spells the service and the chosen day like the canvas" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45, price_cents: 6_000)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service)

    document = Nokogiri::HTML5(response.body)
    expect(document.at_css("[data-price]").text).to eq("R$ 60")
    expect(response.body).to include("45 min")
    expect(document.at_css("[data-summary-prompt]").text).to eq("Escolha um horário")
    expect(document.at_css("[data-summary-meta]")).to have_attribute("hidden")
    expect(document.at_css("[data-day='2026-09-08'] span:last-child").text).to eq("08")
  end

  it "names the single day with no free slot in the hint" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "12:00") }
    create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.new(2026, 9, 11))
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service)

    expect(Nokogiri::HTML5(response.body).at_css("[data-days-off-hint]").text).to eq("Sexta está em cinza: sem horário livre.")
  end

  it "groups several days with no free slot in the hint" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service)

    expect(Nokogiri::HTML5(response.body).at_css("[data-days-off-hint]").text).to eq(Components::Client::Bookings::Panel::DAYS_OFF_HINT)
  end

  it "leaves the hint out when every day has a free slot" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    (0..6).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "12:00") }
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service)

    document = Nokogiri::HTML5(response.body)
    expect(document.css("[data-day-selector] a[data-day]").size).to eq(Appointment::WINDOW_DAYS)
    expect(document.at_css("[data-days-off-hint]")).to be_nil
  end

  it "leads back to the establishment page from the header" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service)

    back = Nokogiri::HTML5(response.body).at_css("header a[aria-label='#{Views::Client::Bookings::New::BACK_LABEL}']")
    expect(back["href"]).to eq(establishment_path)
  end

  it "offers the next days from today and disables the ones with no free slot" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    [ 2, 3, 4 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "12:00") }
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service)

    document = Nokogiri::HTML5(response.body)
    days = document.css("[data-day-selector] [data-day]")
    expect(days.size).to eq(Appointment::WINDOW_DAYS)
    expect(days.first["data-day"]).to eq(Date.current.iso8601)
    expect(days.any? { |day| day["aria-disabled"] == "true" }).to be(true)
    expect(days.any? { |day| day.name == "a" }).to be(true)
  end

  it "answers another day's grid keeping the service" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte", duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    wednesday = tuesday + 1
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    create(:working_hour, tenant: tenant, professional: professional, weekday: 3, opens_at: "14:00", closes_at: "16:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: wednesday.iso8601)

    expect(Nokogiri::HTML5(response.body).css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to eq([ "14:00", "15:00" ])
    expect(response.body).to include(new_client_service_booking_path(service, day: tuesday.iso8601))
    expect(response.body).to include("Corte")
  end

  it "steps the grid by the service duration" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 30)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601)

    expect(Nokogiri::HTML5(response.body).css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to eq([ "09:00", "09:30", "10:00", "10:30" ])
  end

  it "explains a day with no service instead of an empty grid" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    monday = Date.current.next_week(:monday)
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: monday.iso8601)

    expect(Nokogiri::HTML5(response.body).css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to be_empty
    expect(response.body).to include(Components::Client::Bookings::Grid::NO_SERVICE_MESSAGE)
  end

  it "explains a day off instead of an empty grid" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: tuesday)
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601)

    expect(Nokogiri::HTML5(response.body).css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to be_empty
    expect(response.body).to include(Components::Client::Bookings::Grid::NO_SERVICE_MESSAGE)
  end

  it "explains a fully booked day instead of an empty grid" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "09:45")
    create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: tuesday.in_time_zone.change(hour: 9))
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601)

    expect(Nokogiri::HTML5(response.body).css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to be_empty
    expect(response.body).to include(Components::Client::Bookings::Grid::FULLY_BOOKED_MESSAGE)
  end

  it "tells an establishment with no published hours has no grid" do
    create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(Components::Client::Bookings::Panel::UNPUBLISHED_MESSAGE)
    expect(response.body).not_to include("data-day-selector")
  end

  it "tells an establishment whose only professional is inactive has no grid" do
    professional = create(:professional, tenant: tenant, active: false)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(Components::Client::Bookings::Panel::UNPUBLISHED_MESSAGE)
    expect(response.body).not_to include("data-day-selector")
  end

  it "answers the embedded panel frame with the unpublished notice for an establishment with no professional" do
    service = create(:service, tenant: tenant, duration_minutes: 45)
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service), headers: { "Turbo-Frame" => Components::Client::Bookings::PanelFrame::FRAME_ID }

    document = Nokogiri::HTML5(response.body)
    expect(document.at_css("turbo-frame#booking")).to be_present
    expect(response.body).to include(Components::Client::Bookings::Panel::UNPUBLISHED_MESSAGE)
    expect(document.at_css("[data-day-selector]")).to be_nil
  end

  it "keeps the confirm button inert while no time can be chosen" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601)

    button = Nokogiri::HTML5(response.body).css("button").find { |candidate| candidate.text.strip == Components::Client::Bookings::Panel::CONTINUE_LABEL }
    expect(button).to be_present
    expect(button.key?("disabled")).to be(true)
  end

  %w[banana 2020-01-01 2026-13-40].each do |unusable_day|
    it "falls back to the first bookable day for day=#{unusable_day}" do
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      monday = Date.current.next_week(:monday)
      tuesday = monday + 1
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"

      travel_to(monday.in_time_zone.change(hour: 8)) { get new_client_service_booking_path(service, day: unusable_day) }

      document = Nokogiri::HTML5(response.body)
      expect(response).to have_http_status(:ok)
      expect(document.css("[data-day-selector] [aria-current='date']").map { |day| day["data-day"] }).to eq([ tuesday.iso8601 ])
      expect(document.css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to eq([ "09:00", "09:45", "10:30", "11:15" ])
    end
  end

  it "shows today as no longer bookable once its working hours are over" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    travel_to(tuesday.in_time_zone.change(hour: 15)) { get new_client_service_booking_path(service, day: tuesday.iso8601) }

    document = Nokogiri::HTML5(response.body)
    expect(document.at_css("[data-day='#{tuesday.iso8601}']")["aria-disabled"]).to eq("true")
    expect(response.body).to include(Components::Client::Bookings::Grid::FULLY_BOOKED_MESSAGE)
  end

  it "answers only the grid to a frame request" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601), headers: { "Turbo-Frame" => Components::Client::Bookings::Grid::FRAME_ID }

    document = Nokogiri::HTML5(response.body)
    expect(document.css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to eq([ "09:00", "09:45", "10:30", "11:15" ])
    expect(document.at_css("turbo-frame#booking-grid")).to be_present
    expect(document.at_css("[data-day-selector]")).to be_nil
    expect(document.at_css("header")).to be_nil
    expect(document.at_css("input[name='name']")).to be_nil
  end

  it "answers the whole page to a request without the frame header" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601)

    document = Nokogiri::HTML5(response.body)
    expect(document.at_css("header")).to be_present
    expect(document.at_css("[data-day-selector]")).to be_present
    expect(document.at_css("input[name='name']")).to be_present
  end

  it "answers not found to a frame request for another tenant's service" do
    other_tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    other_service = create(:service, tenant: other_tenant, name: "Barba do Zé")
    host! "#{tenant.subdomain}.zubio.com.br"
    allow(Rails.application).to receive(:env_config).and_wrap_original do |env_config|
      env_config.call.merge("action_dispatch.show_detailed_exceptions" => false)
    end

    get new_client_service_booking_path(other_service), headers: { "Turbo-Frame" => Components::Client::Bookings::Grid::FRAME_ID }

    expect(response).to have_http_status(:not_found)
    expect(response.body).not_to include("Barba do Zé")
  end

  it "answers ok to a frame request for the request tenant's own service" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601), headers: { "Turbo-Frame" => Components::Client::Bookings::Grid::FRAME_ID }

    expect(response).to have_http_status(:ok)
    expect(Nokogiri::HTML5(response.body).at_css("[data-slots]")).to be_present
  end

  it "answers not found for another establishment's service, with none of its data" do
    other_tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    other_service = create(:service, tenant: other_tenant, name: "Barba do Zé")
    host! "#{tenant.subdomain}.zubio.com.br"
    allow(Rails.application).to receive(:env_config).and_wrap_original do |env_config|
      env_config.call.merge("action_dispatch.show_detailed_exceptions" => false)
    end

    get new_client_service_booking_path(other_service)

    expect(response).to have_http_status(:not_found)
    expect(response.body).not_to include("Barba do Zé")
  end

  it "answers not found for a deactivated service" do
    service = create(:service, tenant: tenant, active: false)
    host! "#{tenant.subdomain}.zubio.com.br"
    allow(Rails.application).to receive(:env_config).and_wrap_original do |env_config|
      env_config.call.merge("action_dispatch.show_detailed_exceptions" => false)
    end

    get new_client_service_booking_path(service)

    expect(response).to have_http_status(:not_found)
  end

  it "keeps another tenant's appointment from removing a slot here" do
    aurora_professional = create(:professional, tenant: tenant)
    aurora_service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: aurora_professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    ze_professional = create(:professional, tenant: ze)
    ze_service = create(:service, tenant: ze, duration_minutes: 45)
    create(:working_hour, tenant: ze, professional: ze_professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:appointment, tenant: ze, professional: ze_professional, service: ze_service, starts_at: tuesday.in_time_zone.change(hour: 9))
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(aurora_service, day: tuesday.iso8601)

    expect(Nokogiri::HTML5(response.body).css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to include("09:00")
  end

  it "keeps another tenant's appointment out of the grid frame" do
    ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    ze_professional = create(:professional, tenant: ze)
    ze_service = create(:service, tenant: ze, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: ze, professional: ze_professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:appointment, tenant: ze, professional: ze_professional, service: ze_service, starts_at: tuesday.in_time_zone.change(hour: 9))
    aurora_professional = create(:professional, tenant: tenant)
    aurora_service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: aurora_professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    create(:appointment, tenant: tenant, professional: aurora_professional, service: aurora_service, starts_at: tuesday.in_time_zone.change(hour: 10, min: 30))
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(aurora_service, day: tuesday.iso8601), headers: { "Turbo-Frame" => Components::Client::Bookings::Grid::FRAME_ID }

    document = Nokogiri::HTML5(response.body)
    expect(document.css("[data-slots] [data-slot]").map { |slot| slot.text.strip }).to include("09:00")
    expect(document.css("[data-slot-taken]").map { |slot| slot.text.strip }).to eq([ "10:30" ])
  end

  it "answers the embedded panel to a booking frame request, without another tenant's service" do
    ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    ze_professional = create(:professional, tenant: ze)
    ze_service = create(:service, tenant: ze, name: "Barba do Zé", duration_minutes: 45)
    create(:working_hour, tenant: ze, professional: ze_professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte", duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601), headers: { "Turbo-Frame" => Components::Client::Bookings::PanelFrame::FRAME_ID }

    document = Nokogiri::HTML5(response.body)
    expect(document.at_css("turbo-frame#booking")).to be_present
    expect(document.at_css("[data-slots]")).to be_present
    expect(document.at_css("header")).to be_nil
    expect(response.body).to include("Corte")
    expect(response.body).not_to include("Barba do Zé")
  end

  it "paints the grid with theme tokens and never a demo token" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601)

    expect(response.body).to include("(--theme-bg)")
    expect(response.body).to include("tabular-nums")
    expect(response.body).not_to include("demo")
  end

  it "asks the database the same number of times regardless of how full the window is" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    (1..5).each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    host! "#{tenant.subdomain}.zubio.com.br"
    get new_client_service_booking_path(service)
    single = count_queries { get new_client_service_booking_path(service) }
    (7..11).each { |offset| create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current + offset) }

    many = count_queries { get new_client_service_booking_path(service) }

    expect(single).to be_positive
    expect(many).to eq(single)
  end

  it "leaves the data step out for a signed-in client" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    client = create(:client, tenant: tenant)
    sign_in_client(client)

    get new_client_service_booking_path(service, day: "2026-09-08")

    expect(response.body).not_to include(Components::Client::Bookings::Panel::DATA_STEP)
    expect(Nokogiri::HTML5(response.body).at_css("input[name='name']")).to be_nil
  end

  it "shows the data step to a visitor without a session" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    professional = create(:professional, tenant: tenant, display_name: "Mary")
    service = create(:service, tenant: tenant, duration_minutes: 45)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: "2026-09-08")

    document = Nokogiri::HTML5(response.body)
    expect(response.body).to include(Components::Client::Bookings::Panel::DATA_STEP)
    expect(document.at_css("[data-booking-step='data']")).to have_attribute("hidden")
    expect(document.at_css("[data-google-button]")).not_to be_nil
    expect(response.body).to include("ou sem conta")
    expect(document.at_css("input[name='phone']")["inputmode"]).to eq("tel")
    expect(response.body).to include("WhatsApp")
  end

  it "shows the data step on another establishment even with a session elsewhere" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    mary_client = create(:client, tenant: tenant)
    sign_in_client(mary_client)
    ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    ze_professional = create(:professional, tenant: ze, display_name: "Zé")
    ze_service = create(:service, tenant: ze, duration_minutes: 45)
    create(:working_hour, tenant: ze, professional: ze_professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "barbearia-do-ze.zubio.com.br"

    get new_client_service_booking_path(ze_service, day: "2026-09-08")

    expect(response.body).to include(Components::Client::Bookings::Panel::DATA_STEP)
  end

  it "renders the taken-time notice hidden below the grid" do
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, duration_minutes: 45)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
    host! "#{tenant.subdomain}.zubio.com.br"

    get new_client_service_booking_path(service, day: tuesday.iso8601)

    notice = Nokogiri::HTML5(response.body).at_css("[data-slot-taken-notice]")
    expect(notice).to have_attribute("hidden")
    expect(notice.text).to eq("Esse horário acabou de ser ocupado. Escolha outro.")
  end

  describe "GET new with a chosen time" do
    it "preselects a free chosen time and starts on the schedule screen" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Time.zone.local(2026, 9, 8, 9, 45)

      get new_client_service_booking_path(service, starts_at: starts_at.iso8601)

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-slot][data-time='09:45']")["aria-pressed"]).to eq("true")
      expect(document.at_css("input[name='starts_at']")["value"]).to eq(starts_at.iso8601)
      expect(document.at_css("[data-booking-step='schedule']")).not_to have_attribute("hidden")
      expect(document.at_css("[data-booking-step='data']")).to have_attribute("hidden")
      expect(document.at_css("[data-slot-taken-notice]")).to have_attribute("hidden")
    end

    it "reopens with the nearest free time and the taken notice when the chosen time was taken" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      starts_at = Time.zone.local(2026, 9, 8, 11, 15)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: starts_at)
      host! "#{tenant.subdomain}.zubio.com.br"

      get new_client_service_booking_path(service, starts_at: starts_at.iso8601)

      document = Nokogiri::HTML5(response.body)
      expect(document.css("[data-slot-taken]").map { |slot| slot.text.strip }).to include("11:15")
      expect(document.at_css("[data-slot][aria-pressed='true']").text.strip).to eq("10:30")
      notice = document.at_css("[data-slot-taken-notice]")
      expect(notice).not_to have_attribute("hidden")
      expect(notice.text).to eq(Components::Client::Bookings::Panel::SLOT_TAKEN_NOTICE)
    end

    it "ignores a chosen time outside the grid" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"

      get new_client_service_booking_path(service, starts_at: Time.zone.local(2026, 9, 8, 23, 0).iso8601)

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-slot][aria-pressed='true']")).to be_nil
      expect(document.at_css("[data-slot-taken-notice]")).to have_attribute("hidden")
      expect(document.at_css("[data-booking-step='data']")).to have_attribute("hidden")
    end

    it "answers not found for another establishment's service even with a chosen time" do
      other_tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      other_service = create(:service, tenant: other_tenant, name: "Barba do Zé")
      host! "#{tenant.subdomain}.zubio.com.br"
      allow(Rails.application).to receive(:env_config).and_wrap_original do |env_config|
        env_config.call.merge("action_dispatch.show_detailed_exceptions" => false)
      end

      get new_client_service_booking_path(other_service, starts_at: Time.zone.local(2026, 9, 8, 9, 45).iso8601)

      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include("Barba do Zé")
    end
  end

  describe "POST create" do
    it "returns to the chosen time with a warning when the form token went stale" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)
      ActionController::Base.allow_forgery_protection = true

      begin
        post client_service_booking_path(service), params: { authenticity_token: "stale", name: "Ana Paula Ribeiro", phone: "(11) 98877-1234", starts_at: starts_at.iso8601 }
      ensure
        ActionController::Base.allow_forgery_protection = false
      end

      document = Nokogiri::HTML5(response.body)
      expect(response).to have_http_status(:unprocessable_content)
      expect(document.at_css("[role='status']").text).to include("A página ficou desatualizada. Confira o horário e confirme de novo.")
      expect(document.at_css("[data-slot][aria-pressed='true']").text.strip).to eq("09:00")
      expect(document.at_css("input[name='starts_at']")["value"]).to eq(starts_at.iso8601)
      expect(document.at_css("input[name='name']")["value"]).to eq("Ana Paula Ribeiro")
      expect(document.at_css("input[name='authenticity_token']")["value"]).not_to eq("stale")
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.count }).to eq(0)
    end

    it "answers a stale form with the unpublished notice when the only professional went inactive" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, active: false)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)
      ActionController::Base.allow_forgery_protection = true

      begin
        post client_service_booking_path(service), params: { authenticity_token: "stale", starts_at: starts_at.iso8601 }
      ensure
        ActionController::Base.allow_forgery_protection = false
      end

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(Components::Client::Bookings::Panel::UNPUBLISHED_MESSAGE)
      expect(response.body).not_to include("data-day-selector")
    end

    it "answers a confirm with the unpublished notice when the hours were withdrawn" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "Ana Paula Ribeiro", phone: "(11) 98877-1234", starts_at: starts_at.iso8601 }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(Components::Client::Bookings::Panel::UNPUBLISHED_MESSAGE)
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.count }).to eq(0)
    end

    it "refuses a valid time with the unpublished notice when the only professional went inactive" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, active: false)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "Ana Paula Ribeiro", phone: "(11) 98877-1234", starts_at: starts_at.iso8601 }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(Components::Client::Bookings::Panel::UNPUBLISHED_MESSAGE)
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.count }).to eq(0)
    end

    it "answers a confirm without a time with the unpublished notice when no professional is active" do
      service = create(:service, tenant: tenant, duration_minutes: 45)
      host! "#{tenant.subdomain}.zubio.com.br"

      post client_service_booking_path(service), params: { name: "Ana Paula Ribeiro", phone: "(11) 98877-1234" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(Components::Client::Bookings::Panel::UNPUBLISHED_MESSAGE)
    end

    it "answers not found for a stale form that names another tenant's service" do
      ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      ze_service = create(:service, tenant: ze, name: "Barba do Zé")
      create(:professional, tenant: tenant)
      host! "#{tenant.subdomain}.zubio.com.br"
      ActionController::Base.allow_forgery_protection = true

      begin
        post client_service_booking_path(ze_service), params: { authenticity_token: "stale", starts_at: Time.current.iso8601 }
      ensure
        ActionController::Base.allow_forgery_protection = false
      end

      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include("Barba do Zé")
    end

    it "confirming creates a confirmed appointment and renders the receipt" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "Ana Paula Ribeiro", phone: "(11) 98877-1234", starts_at: starts_at.iso8601 }
      follow_redirect!

      appointment_attributes = ActsAsTenant.with_tenant(tenant) do
        appointment = Appointment.occupying.sole
        [ appointment.service, appointment.professional, appointment.starts_at, appointment.confirmed? ]
      end
      expect(response).to have_http_status(:ok)
      expect(appointment_attributes).to eq([ service, professional, starts_at, true ])
      expect(response.body).to include("Horário confirmado")
      expect(response.body).to include("Ter, 8 set · 09:00")
    end

    it "answers the confirm with a see-other redirect to the receipt, so a reload shows it again" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: starts_at.iso8601 }

      token = ActsAsTenant.with_tenant(tenant) { Appointment.occupying.sole.cancel_token }
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(client_receipt_path(token))
    end

    it "sends a reload of the confirm address back to the booking page" do
      service = create(:service, tenant: tenant)
      host! "#{tenant.subdomain}.zubio.com.br"

      get client_service_booking_path(service)

      expect(response).to redirect_to(new_client_service_booking_path(service))
    end

    it "creates the client and opens no client session" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "Ana Paula Ribeiro", phone: "11988771234", starts_at: starts_at.iso8601 }

      expect(ActsAsTenant.with_tenant(tenant) { Client.where(phone: "11988771234").count }).to eq(1)
      expect(session[:client_id]).to be_nil
    end

    it "an existing phone reuses the single client" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      existing = create(:client, tenant: tenant, name: "Ana", phone: "11988771234")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "Ana Paula Ribeiro", phone: "11988771234", starts_at: starts_at.iso8601 }

      expect(ActsAsTenant.with_tenant(tenant) { Client.count }).to eq(1)
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.occupying.sole.client }).to eq(existing)
    end

    it "tells a signed-in client the receipt went to her masked email" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      client = create(:client, tenant: tenant, email: "ana@gmail.com")
      sign_in_client(client)
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9, min: 45)

      post client_service_booking_path(service), params: { starts_at: starts_at.iso8601 }
      follow_redirect!

      expect(response.body).to include("Comprovante enviado")
      expect(response.body).to include("a***@gmail.com")
      expect(response.body).to include("href=\"#{client_my_appointments_path}\"")
      expect(response.body).to include("Esta tela também é o comprovante.")
      expect(response.body).not_to include("Não perca este horário")
    end

    it "invites a visitor without a session to sign in with Google" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9, min: 45)

      post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: starts_at.iso8601 }
      follow_redirect!

      token = ActsAsTenant.with_tenant(tenant) { Appointment.occupying.sole.cancel_token }
      expect(response.body).to include("Não perca este horário")
      expect(response.body).to include("Sem conta, para desmarcar você fala com Mary.")
      expect(response.body).not_to include("fala com a Mary")
      expect(response.body).to include("Continuar com o Google")
      expect(response.body).to include("appointment_token=#{token}")
      expect(response.body).not_to include("Comprovante enviado")
    end

    it "keeps the cancel button and drops the link box and copy on the guest receipt" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9, min: 45)

      post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: starts_at.iso8601 }
      follow_redirect!

      token = ActsAsTenant.with_tenant(tenant) { Appointment.occupying.sole.cancel_token }
      expect(Nokogiri::HTML5(response.body).at_css("[data-cancel-link]")["href"]).to eq("/a/#{token}")
      expect(response.body).not_to include("Copiar link")
      expect(response.body).not_to include("Guarde este link")
      expect(response.body).not_to include('data-controller="clipboard"')
    end

    it "keeps the cancel button and drops the link box and copy on the signed-in receipt" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      client = create(:client, tenant: tenant, email: "ana@gmail.com")
      sign_in_client(client)
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9, min: 45)

      post client_service_booking_path(service), params: { starts_at: starts_at.iso8601 }
      follow_redirect!

      token = ActsAsTenant.with_tenant(tenant) { Appointment.occupying.sole.cancel_token }
      expect(Nokogiri::HTML5(response.body).at_css("[data-cancel-link]")["href"]).to eq("/a/#{token}")
      expect(response.body).not_to include("Copiar link")
      expect(response.body).not_to include("Guarde este link")
      expect(response.body).not_to include('data-controller="clipboard"')
    end

    it "books in the request tenant and creates nothing in another" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: starts_at.iso8601 }

      expect(ActsAsTenant.with_tenant(tenant) { Appointment.count }).to eq(1)
      expect(ActsAsTenant.with_tenant(ze) { [ Appointment.count, Client.count ] }).to eq([ 0, 0 ])
    end

    it "blocks further booking attempts after the rate limit is exceeded, creating nothing extra" do
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      10.times { post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: "not-a-time" } }

      post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: "not-a-time" }

      expect(response).to redirect_to(new_client_service_booking_path(service))
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.count }).to eq(0)
    end

    it "flags a blank name in the field and creates nothing" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "", phone: "11988771234", starts_at: starts_at.iso8601 }

      document = Nokogiri::HTML5(response.body)
      expect(response).to have_http_status(:unprocessable_content)
      expect(document.at_css("#name_error")).to be_present
      expect(document.at_css("input[name='name']")["aria-invalid"]).to eq("true")
      expect(document.at_css("input[name='phone']")["value"]).to eq("11988771234")
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.count }).to eq(0)
    end

    it "flags a phone that is not a phone and creates nothing" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "Ana", phone: "1198877", starts_at: starts_at.iso8601 }

      document = Nokogiri::HTML5(response.body)
      expect(response).to have_http_status(:unprocessable_content)
      expect(document.at_css("#phone_error")).to be_present
      expect(document.at_css("input[name='phone']")["aria-invalid"]).to eq("true")
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.count }).to eq(0)
    end

    it "dresses the guest data error with aria and the on-card danger role" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "", phone: "", starts_at: starts_at.iso8601 }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('aria-invalid="true"')
      expect(response.body).to include('aria-describedby="name_error"')
      expect(response.body).to include('id="name_error"')
      expect(response.body).to include("text-(--theme-danger-on-card)")
      expect(response.body).to include("Informe seu nome.")
      expect(response.body).to include("Informe seu WhatsApp com DDD.")
    end

    it "refuses a time outside the hours and re-shows the grid without a race message" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      dawn = Date.new(2026, 9, 8).in_time_zone.change(hour: 3)

      post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: dawn.iso8601 }

      expect(response).to have_http_status(:unprocessable_content)
      expect(Nokogiri::HTML5(response.body).css("[data-slots] [data-slot]")).to be_present
      expect(response.body).not_to include("antes de você")
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.count }).to eq(0)
    end

    it "refuses a past time" do
      travel_to Time.zone.local(2026, 9, 8, 15, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "18:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      nine = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: nine.iso8601 }

      expect(response).to have_http_status(:unprocessable_content)
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.count }).to eq(0)
    end

    it "posts the picked slot and keeps its hidden field and the step-4 form" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"

      get new_client_service_booking_path(service, day: "2026-09-08")

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("form[data-controller~='slot-selector']")["action"]).to eq(client_service_booking_path(service))
      expect(document.at_css("input[type='hidden'][name='starts_at']")).to be_present
      expect(document.at_css("[data-field='name'] input[name='name']")).to be_present
      expect(document.css("[data-slots] button[data-slot]").first["data-starts-at"]).to be_present
    end

    it "confirming enqueues the owner notice for the request tenant and the new appointment" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      expect { post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: starts_at.iso8601 } }
        .to have_enqueued_mail(OwnerMailer, :new_appointment).with(tenant.id, a_kind_of(Integer))
    end

    it "a failing owner notice leaves the booking created and the receipt shown" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)
      allow(OwnerMailer).to receive(:new_appointment).and_raise(StandardError.new("resend down"))

      post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: starts_at.iso8601 }
      follow_redirect!

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Horário confirmado")
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.occupying.count }).to eq(1)
    end

    it "cancelling a booked appointment enqueues no new-appointment notice" do
      appointment = create(:appointment, tenant: tenant)
      host! "#{tenant.subdomain}.zubio.com.br"

      expect { post client_cancellation_path(appointment.cancel_token) }
        .not_to have_enqueued_mail(OwnerMailer, :new_appointment)
    end

    it "re-saving an appointment enqueues no second notice" do
      appointment = create(:appointment, tenant: tenant)

      expect {
        ActsAsTenant.with_tenant(tenant) do
          appointment.update!(starts_at: appointment.starts_at + 1.hour, ends_at: appointment.ends_at + 1.hour)
        end
      }.not_to have_enqueued_mail(OwnerMailer, :new_appointment)
    end

    it "a rejected booking enqueues no owner notice" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      expect { post client_service_booking_path(service), params: { name: "", phone: "11988771234", starts_at: starts_at.iso8601 } }
        .not_to have_enqueued_mail(OwnerMailer, :new_appointment)
    end

    it "books a signed-in client's appointment for the session client" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      client = create(:client, tenant: tenant, email: "ana@gmail.com")
      sign_in_client(client)
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { starts_at: starts_at.iso8601 }

      expect(ActsAsTenant.with_tenant(tenant) { Appointment.occupying.sole.client }).to eq(client)
    end

    it "ignores a name and phone posted alongside a session" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro", phone: "11988771234", email: "ana@gmail.com")
      sign_in_client(client)
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      post client_service_booking_path(service), params: { name: "Other", phone: "11900000000", starts_at: starts_at.iso8601 }

      expect(ActsAsTenant.with_tenant(tenant) { Appointment.occupying.sole.client }).to eq(client)
      expect(ActsAsTenant.with_tenant(tenant) { Client.where(phone: "11900000000") }).to be_empty
      expect(client.reload.name).to eq("Ana Paula Ribeiro")
    end

    it "enqueues the client receipt for a signed-in booking" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      client = create(:client, tenant: tenant, email: "ana@gmail.com")
      sign_in_client(client)
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      expect { post client_service_booking_path(service), params: { starts_at: starts_at.iso8601 } }
        .to have_enqueued_mail(ClientMailer, :booking_receipt).with(tenant.id, a_kind_of(Integer))
    end

    it "enqueues no client receipt for a booking without a session" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)

      expect { post client_service_booking_path(service), params: { name: "Ana", phone: "11988771234", starts_at: starts_at.iso8601 } }
        .not_to have_enqueued_mail(ClientMailer, :booking_receipt)
    end

    it "a failing client receipt leaves the booking created and the receipt shown" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      client = create(:client, tenant: tenant, email: "ana@gmail.com")
      sign_in_client(client)
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9)
      allow(ClientMailer).to receive(:booking_receipt).and_raise(StandardError.new("resend down"))

      post client_service_booking_path(service), params: { starts_at: starts_at.iso8601 }
      follow_redirect!

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Horário confirmado")
      expect(ActsAsTenant.with_tenant(tenant) { Appointment.occupying.count }).to eq(1)
    end

    it "shows the session client's name and phone on the race screen" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro", phone: "11988771234")
      sign_in_client(client)
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9, min: 45)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: starts_at)

      post client_service_booking_path(service), params: { starts_at: starts_at.iso8601 }

      expect(response.body).to include(client.name)
      expect(response.body).to include(client.phone_display)
    end

    it "shows the guest's typed phone formatted on the race screen" do
      travel_to Time.zone.local(2026, 9, 8, 7, 0)
      professional = create(:professional, tenant: tenant, display_name: "Mary")
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      host! "#{tenant.subdomain}.zubio.com.br"
      starts_at = Date.new(2026, 9, 8).in_time_zone.change(hour: 9, min: 45)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: starts_at)

      post client_service_booking_path(service), params: { name: "Rafael Lima", phone: "11987654321", starts_at: starts_at.iso8601 }

      expect(response.body).to include("(11) 98765-4321")
    end
  end
end
