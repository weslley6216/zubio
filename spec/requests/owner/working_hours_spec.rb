require "rails_helper"

RSpec.describe "Owner working hours", type: :request do
  let(:tenant) { create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }
  let(:owner) { create(:user, tenant: tenant, name: "José Souza", email: "ze@example.com", password: "s3cr3t123") }

  describe "GET /owner/working_hours/edit" do
    it "shows the saved days marked with their hours and the rest unmarked" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "12:00" ], [ "14:00", "18:00" ] ]) }
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(response).to have_http_status(:ok)
      expect(document.at_css(%(input[name="working_hours[2][active]"]))["checked"]).to be_truthy
      expect(document.at_css(%(input[name="working_hours[2][opens_at]"]))["value"]).to eq("09:00")
      expect(document.at_css(%(input[name="working_hours[2][closes_at]"]))["value"]).to eq("18:00")
      expect(document.at_css(%(input[name="working_hours[2][break_starts_at]"]))["value"]).to eq("12:00")
      expect(document.at_css(%(input[name="working_hours[2][break_ends_at]"]))["value"]).to eq("14:00")
    end

    it "greets an owner without a schedule with a blank week and an invitation" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(WorkingHour::WEEKDAYS.map { |weekday| document.at_css(%(input[name="working_hours[#{weekday}][active]"]))["checked"] }).to all(be_falsey)
      expect(document.at_css("[data-invite]")).to be_present
    end

    it "drops the invitation once a day is declared" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-invite]")).to be_nil
    end

    it "marks Horários as the current section on this screen" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("nav a[aria-current='page']").text).to eq(Components::Owner::Header::WORKING_HOURS_LABEL)
    end

    it "titles the screen with the prancheta heading" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("h1").text).to eq("Quando eu atendo")
    end

    it "links the week and the days off, with the week as the current tab" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      week_tab, exceptions_tab, preview_tab = Nokogiri::HTML5(response.body).at_css("[data-schedule-tabs='inline']").css("a")
      expect([ week_tab.text, exceptions_tab.text, preview_tab.text ]).to eq([
        Components::Owner::ScheduleTabs::WEEK_LABEL, Components::Owner::ScheduleTabs::EXCEPTIONS_LABEL, Components::Owner::ScheduleTabs::PREVIEW_LABEL
      ])
      expect(preview_tab["href"]).to eq(owner_availability_path)
      expect(week_tab["aria-current"]).to eq("page")
      expect(exceptions_tab["aria-current"]).to be_nil
    end

    it "carries the preview pill in the mobile schedule bar" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      bar = Nokogiri::HTML5(response.body).at_css("[data-schedule-tabs='bar']")
      expect(bar.css("a").map(&:text)).to eq([
        Components::Owner::ScheduleTabs::WEEK_LABEL, Components::Owner::ScheduleTabs::EXCEPTIONS_LABEL, Components::Owner::ScheduleTabs::PREVIEW_LABEL
      ])
      expect(bar.css("a").last["href"]).to eq(owner_availability_path)
    end

    it "names the expediente and the break time fields of an open day" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "12:00" ], [ "14:00", "18:00" ] ]) }
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      labels = Nokogiri::HTML5(response.body).css("[data-day='2'] input[type='time']").map { |field| field["aria-label"] }
      expect(labels).to eq([ "Abre", "Fecha", "Início do intervalo", "Fim do intervalo" ])
    end

    it "draws the submit button in extra bold with the prancheta label" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      submit = Nokogiri::HTML5(response.body).at_css("main input[type='submit'], main button[type='submit']")
      expect(submit["value"] || submit.text).to include(Views::Owner::WorkingHours::Edit::SUBMIT_LABEL)
      expect(submit["class"].split).to include("font-extrabold")
      expect(submit["class"].split).not_to include("font-medium")
    end

    it "renders the copy and add-break controls hidden and the break block visible for the no-JS fallback" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-day='2'] [data-copy]")["class"].split).to include("hidden")
      expect(document.at_css("[data-day='2'] [data-add-break]")["class"].split).to include("hidden")
      expect(document.at_css("[data-day='2'] [data-break]")["class"].split).not_to include("hidden")
    end

    it "gives the day toggle checkbox an accessible name" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      checkbox = Nokogiri::HTML5(response.body).at_css(%(input[name="working_hours[2][active]"]))
      expect(checkbox["aria-label"]).to eq("Terça")
    end

    it "shows the Salvar minha semana button and its note" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      expect(response.body).to include(Views::Owner::WorkingHours::Edit::SUBMIT_LABEL)
      expect(response.body).to include(Views::Owner::WorkingHours::Edit::SUBMIT_NOTE)
    end

    it "groups the closed days into one line and does not repeat each day" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!((2..6).index_with { [ [ "09:00", "18:00" ] ] }) }
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      summary = document.at_css("[data-closed-days] summary")
      expect(summary.text).to include("Domingo e segunda")
      expect(summary.text).to include(Views::Owner::WorkingHours::Edit::CLOSED_SUFFIX)
      closed_labels = document.css("[data-closed-label]")
      expect(closed_labels).not_to be_empty
      expect(closed_labels.map { |label| label["class"].split }).to all(include("hidden"))
    end

    it "paints the days with brand tokens, never the landing demo tokens" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      expect(response.body).not_to include("demo-")
    end

    it "sends an anonymous visitor to the login with no hours in the response" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      host! "#{tenant.subdomain}.zubio.com.br"

      get edit_owner_working_hours_path

      expect(response).to redirect_to(new_owner_session_path)
      expect(response.body).not_to include("09:00")
    end

    it "loads the week in the same number of queries with one day or seven" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)
      one_day = count_queries { get edit_owner_working_hours_path }
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!((0..6).index_with { [ [ "09:00", "18:00" ] ] }) }

      seven_days = count_queries { get edit_owner_working_hours_path }

      expect(seven_days).to eq(one_day)
    end

    it "ignores a cancelled appointment" do
      professional = create(:professional, tenant: tenant, user: owner)
      friday = Date.current.next_week(:friday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(5 => [ [ "09:00", "18:00" ] ]) }
      service = create(:service, tenant: tenant)
      create(:appointment, :cancelled, tenant: tenant, professional: professional, service: service, starts_at: friday.in_time_zone.change(hour: 19))
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-outside-hours]")).to be_nil
    end

    it "ignores an appointment already in the past" do
      professional = create(:professional, tenant: tenant, user: owner)
      friday = Date.current.next_week(:friday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(5 => [ [ "09:00", "18:00" ] ]) }
      service = create(:service, tenant: tenant)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: friday.in_time_zone.change(hour: 19))
      sign_in_owner(owner)

      travel_to(friday + 1) { get edit_owner_working_hours_path }

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-outside-hours]")).to be_nil
    end

    it "warns on load whenever a future appointment sits outside the hours" do
      professional = create(:professional, tenant: tenant, user: owner)
      friday = Date.current.next_week(:friday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(5 => [ [ "09:00", "18:00" ] ]) }
      service = create(:service, tenant: tenant, duration_minutes: 30)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: friday.in_time_zone.change(hour: 18, min: 30))
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-outside-hours]")).to be_present
    end

    it "drops the warning once the hours cover the appointment again" do
      professional = create(:professional, tenant: tenant, user: owner)
      friday = Date.current.next_week(:friday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(5 => [ [ "09:00", "20:00" ] ]) }
      service = create(:service, tenant: tenant, duration_minutes: 30)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: friday.in_time_zone.change(hour: 18, min: 30))
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-outside-hours]")).to be_nil
    end

    it "sets the section bar under the header with horários as the current tab and drops the settings back link" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      tabs = document.at_css("[data-section-tabs]").css("a")
      expect(tabs.map(&:text)).to eq([ "Painel", "Serviços", "Horários", "Marca" ])
      expect(tabs.map { |tab| tab["href"] }).to eq([ owner_panel_path, owner_services_path, edit_owner_working_hours_path, owner_settings_path ])
      expect(tabs.select { |tab| tab["aria-current"] == "page" }.map(&:text)).to eq([ "Horários" ])
      expect(document.at_css("main a[href='#{owner_settings_path}']")).to be_nil
    end
  end

  describe "PATCH /owner/working_hours" do
    it "stores the declared day on the owner's professional" do
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "2" => { active: "1", opens_at: "09:00", closes_at: "18:00" } } }

      ranges = ActsAsTenant.with_tenant(tenant) { professional.working_hours.ordered.to_a }.map { |working_hour| [ working_hour.weekday, working_hour.opens_at.strftime("%H:%M"), working_hour.closes_at.strftime("%H:%M") ] }
      expect(response).to redirect_to(edit_owner_working_hours_path)
      expect(ranges).to eq([ [ 2, "09:00", "18:00" ] ])
    end

    it "stores a day with a break as the two rows around it" do
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "2" => { active: "1", opens_at: "09:00", closes_at: "18:00", break_starts_at: "12:00", break_ends_at: "13:00" } } }

      rows = ActsAsTenant.with_tenant(tenant) { professional.working_hours.ordered.to_a }.map { |working_hour| [ working_hour.opens_at.strftime("%H:%M"), working_hour.closes_at.strftime("%H:%M") ] }
      expect(rows).to eq([ [ "09:00", "12:00" ], [ "13:00", "18:00" ] ])
    end

    it "removes only the unchecked day" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ], 3 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "2" => { active: "1", opens_at: "09:00", closes_at: "18:00" } } }

      expect(ActsAsTenant.with_tenant(tenant) { professional.working_hours.ordered.map(&:weekday) }).to eq([ 2 ])
    end

    it "refuses an inverted expediente, flags the day and keeps the saved day intact" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "2" => { active: "1", opens_at: "09:00", closes_at: "18:00" }, "4" => { active: "1", opens_at: "18:00", closes_at: "09:00" } } }

      document = Nokogiri::HTML5(response.body)
      expect(response).to have_http_status(:unprocessable_content)
      expect(document.at_css("[data-day='4'] p.text-danger").text).to eq(WeeklySchedule::INVERTED_MESSAGE)
      expect(ActsAsTenant.with_tenant(tenant) { professional.working_hours.ordered.map(&:weekday) }).to eq([ 2 ])
    end

    it "shows the refusal alert inside the content, below the sticky header" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "3" => { active: "1", opens_at: "18:00", closes_at: "09:00" } } }

      document = Nokogiri::HTML5(response.body)
      expect(document.at_xpath("//header/following::*[@data-alert]").text).to include(Owner::WorkingHoursController::REFUSED)
      expect(document.at_xpath("//header/preceding::*[@data-alert]")).to be_nil
      expect(document.at_xpath("//header//*[@data-alert]")).to be_nil
    end

    it "refuses a break outside the expediente, flags the day and writes nothing" do
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "4" => { active: "1", opens_at: "09:00", closes_at: "18:00", break_starts_at: "17:30", break_ends_at: "18:30" } } }

      document = Nokogiri::HTML5(response.body)
      expect(response).to have_http_status(:unprocessable_content)
      expect(document.at_css("[data-day='4'] p.text-danger").text).to eq("O intervalo precisa caber entre 09:00 e 18:00. Nada foi salvo.")
      expect(ActsAsTenant.with_tenant(tenant) { professional.working_hours.to_a }).to be_empty
    end

    it "refuses a break with only its start filled, flags the break and writes nothing" do
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "4" => { active: "1", opens_at: "09:00", closes_at: "18:00", break_starts_at: "12:00", break_ends_at: "" } } }

      document = Nokogiri::HTML5(response.body)
      expect(response).to have_http_status(:unprocessable_content)
      expect(document.at_css("[data-day='4'] p.text-danger").text).to eq(WeeklySchedule::INCOMPLETE_BREAK_MESSAGE)
      expect(ActsAsTenant.with_tenant(tenant) { professional.working_hours.to_a }).to be_empty
    end

    it "draws the rejected day's error below its fields and paints the guilty break fields" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "4" => { active: "1", opens_at: "09:00", closes_at: "18:00", break_starts_at: "17:30", break_ends_at: "18:30" } } }

      document = Nokogiri::HTML5(response.body)
      rejected_day = document.at_css("[data-day='4']")
      valid_day = document.at_css("[data-day='2']")
      fields = rejected_day.at_css("[data-day-fields]")
      expect(fields.element_children.last.name).to eq("p")
      expect(rejected_day["class"].split).to include("border-danger-line", "lg:bg-danger-soft")
      expect(valid_day["class"].split).not_to include("border-danger-line", "lg:bg-danger-soft")
      expect(rejected_day.css("input[aria-invalid='true']").map { |field| field["name"] }).to eq(%w[working_hours[4][break_starts_at] working_hours[4][break_ends_at]])
      expect(rejected_day.css("input[aria-invalid='true']").map { |field| field["aria-describedby"] }.uniq).to eq([ fields.element_children.last["id"] ])
    end

    it "keeps a rejected blank closing empty on re-render instead of showing the default" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "2" => { active: "1", opens_at: "09:00", closes_at: "" } } }

      field = Nokogiri::HTML5(response.body).at_css(%(input[name="working_hours[2][closes_at]"]))
      expect(response).to have_http_status(:unprocessable_content)
      expect(field["value"].to_s).to eq("")
    end

    it "shortening the week warns about the appointment left outside, with its date and time" do
      professional = create(:professional, tenant: tenant, user: owner)
      friday = Date.current.next_week(:friday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(5 => [ [ "09:00", "19:00" ] ]) }
      service = create(:service, tenant: tenant, duration_minutes: 30)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: friday.in_time_zone.change(hour: 18, min: 30))
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "5" => { active: "1", opens_at: "09:00", closes_at: "18:00" } } }
      follow_redirect!

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-outside-hours]")).to be_present
      expect(document.text).to include(friday.strftime("%d/%m"))
      expect(document.text).to include("18:30")
    end

    it "leaves the appointment left outside still confirmed" do
      professional = create(:professional, tenant: tenant, user: owner)
      friday = Date.current.next_week(:friday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(5 => [ [ "09:00", "19:00" ] ]) }
      service = create(:service, tenant: tenant, duration_minutes: 30)
      appointment = create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: friday.in_time_zone.change(hour: 18, min: 30))
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "5" => { active: "1", opens_at: "09:00", closes_at: "18:00" } } }

      expect(ActsAsTenant.with_tenant(tenant) { appointment.reload }).to be_confirmed
    end

    it "says nothing when the change leaves every appointment inside" do
      professional = create(:professional, tenant: tenant, user: owner)
      friday = Date.current.next_week(:friday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(5 => [ [ "09:00", "19:00" ] ]) }
      service = create(:service, tenant: tenant, duration_minutes: 30)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: friday.in_time_zone.change(hour: 14))
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "5" => { active: "1", opens_at: "09:00", closes_at: "18:00" } } }
      follow_redirect!

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-outside-hours]")).to be_nil
    end

    it "warns about every appointment of a day that was unchecked" do
      professional = create(:professional, tenant: tenant, user: owner)
      friday = Date.current.next_week(:friday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(5 => [ [ "09:00", "19:00" ] ]) }
      service = create(:service, tenant: tenant)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: friday.in_time_zone.change(hour: 10))
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: friday.in_time_zone.change(hour: 14))
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: {} }
      follow_redirect!

      document = Nokogiri::HTML5(response.body)
      expect(document.text).to include("2 agendamentos ficaram fora")
    end
  end

  describe "tenant isolation" do
    it "shows the host's schedule and none of another tenant's" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      aurora_professional = create(:professional, tenant: aurora)
      ActsAsTenant.with_tenant(aurora) { aurora_professional.replace_working_hours!(5 => [ [ "08:00", "13:00" ] ]) }
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css(%(input[name="working_hours[2][active]"]))["checked"]).to be_truthy
      expect(document.at_css(%(input[name="working_hours[5][active]"]))["checked"]).to be_falsey
    end

    it "saves the host's schedule and leaves another tenant's intact" do
      professional = create(:professional, tenant: tenant, user: owner)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      aurora_professional = create(:professional, tenant: aurora)
      ActsAsTenant.with_tenant(aurora) { aurora_professional.replace_working_hours!(5 => [ [ "08:00", "13:00" ] ]) }
      sign_in_owner(owner)

      patch owner_working_hours_path, params: { working_hours: { "4" => { active: "1", opens_at: "10:00", closes_at: "16:00" } } }

      expect(response).to redirect_to(edit_owner_working_hours_path)
      expect(ActsAsTenant.with_tenant(tenant) { professional.working_hours.ordered.map(&:weekday) }).to eq([ 4 ])
      expect(ActsAsTenant.with_tenant(aurora) { aurora_professional.working_hours.ordered.map(&:weekday) }).to eq([ 5 ])
    end

    it "never shows another tenant's appointment in the warning" do
      professional = create(:professional, tenant: tenant, user: owner)
      friday = Date.current.next_week(:friday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(5 => [ [ "09:00", "18:00" ] ]) }
      service = create(:service, tenant: tenant)
      own_client = create(:client, tenant: tenant, name: "Cliente do Zé")
      create(:appointment, tenant: tenant, professional: professional, service: service, client: own_client, starts_at: friday.in_time_zone.change(hour: 19))
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      aurora_professional = create(:professional, tenant: aurora)
      ActsAsTenant.with_tenant(aurora) { aurora_professional.replace_working_hours!(5 => [ [ "09:00", "18:00" ] ]) }
      aurora_service = create(:service, tenant: aurora)
      aurora_client = create(:client, tenant: aurora, name: "Cliente da Aurora")
      create(:appointment, tenant: aurora, professional: aurora_professional, service: aurora_service, client: aurora_client, starts_at: friday.in_time_zone.change(hour: 19))
      sign_in_owner(owner)

      get edit_owner_working_hours_path

      document = Nokogiri::HTML5(response.body)
      expect(document.text).not_to include("Cliente da Aurora")
      expect(document.text).to include("Cliente do Zé")
    end
  end
end
