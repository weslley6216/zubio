require "rails_helper"

RSpec.describe "Owner schedule exceptions", type: :request do
  let(:tenant) { create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }
  let(:owner) { create(:user, tenant: tenant, name: "José Souza", email: "ze@example.com", password: "s3cr3t123") }

  describe "GET /owner/schedule_exceptions" do
    it "lists an upcoming closure with its date and a closed badge" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday))
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      expect(response).to have_http_status(:ok)
      expect(document.css("[data-exception]").size).to eq(1)
      expect(document.css("[data-exception]").first.text).to include(Date.current.next_week(:monday).strftime("%d"))
      expect(document.css("[data-exception]").first.text).to include(Views::Owner::ScheduleExceptions::Index::CLOSED_LABEL)
    end

    it "shows the window for an open day and no window for a full closure" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday))
      create(:schedule_exception, :with_alternate_hours, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:tuesday))
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      windows = document.css("[data-exception]").map { |row| row.at_css("[data-window]")&.text }
      expect(windows).to include("09:00 às 12:00")
      expect(windows).to include(nil)
    end

    it "prints the reason when present and leaves no empty slot when absent" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday), reason: "Feriado")
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:tuesday), reason: nil)
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      reasons = document.css("[data-exception]").map { |row| row.at_css("[data-reason]")&.text }
      expect(reasons).to include("Feriado")
      expect(reasons).to include(nil)
    end

    it "heads the upcoming list with its section label" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday))
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-exceptions]").text).to include(Views::Owner::ScheduleExceptions::Index::UPCOMING_LABEL)
    end

    it "leaves no detail slot on a closure without a reason" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday), reason: nil)
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      expect(document.css("[data-exception]").first.css("[data-detail] > *").size).to eq(1)
    end

    it "hides a past exception and keeps the upcoming one" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current - 1)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday))
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      expect(document.css("[data-exception]").size).to eq(1)
      expect(document.css("[data-exception]").first.text).to include(Date.current.next_week(:monday).strftime("%d"))
    end

    it "invites the first registration when nothing is upcoming, with no empty list" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-empty]")).to be_present
      expect(document.at_css("[data-exceptions]")).to be_nil
      expect(document.at_css(%(form[action="#{owner_schedule_exceptions_path}"]))).to be_present
    end

    it "starts the attendance toggle off so a new exception is a full closure by default" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css(%(input[name="schedule_exception[attends]"]))["checked"]).to be_falsey
    end

    it "marks Horários as the current section" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("nav a[aria-current='page']").text).to eq(Components::Owner::Header::WORKING_HOURS_LABEL)
    end

    it "heads the screen with the prancheta title and subtitle" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      heading = Nokogiri::HTML5(response.body).at_css("main h1")
      expect(heading.text).to eq("Dias diferentes do normal")
      expect(heading.next_element.text).to eq("Nesses dias sua agenda não oferece o horário de sempre.")
    end

    it "titles the registration card" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      form = Nokogiri::HTML5(response.body).at_css(%(form[action="#{owner_schedule_exceptions_path}"]))
      expect(form.at_css("[data-card-title]").text).to eq("Registrar exceção")
    end

    it "invites to the first date without pointing at where the form sits" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      empty_state = Nokogiri::HTML5(response.body).at_css("[data-empty] p")
      expect(empty_state.text).to eq("Registre a primeira data em que você não atende ou atende diferente.")
    end

    it "names the icon-only remove button for screen readers" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional)
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      remove_button = Nokogiri::HTML5(response.body).at_css("[data-exception] button")
      expect(remove_button["aria-label"]).to eq("Remover")
    end

    it "marks the Folgas e feriados tab as current" do
      create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      tab_bars = Nokogiri::HTML5(response.body).css("[data-schedule-tabs]")
      expect(tab_bars.map { |tab_bar| tab_bar["data-schedule-tabs"] }).to contain_exactly("bar", "inline")
      expect(tab_bars.map { |tab_bar| tab_bar.css("a[aria-current='page']").map(&:text) }).to all(eq([ "Folgas e feriados" ]))
    end

    it "sends an anonymous visitor to the login with no date in the response" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday))
      host! "#{tenant.subdomain}.zubio.com.br"

      get owner_schedule_exceptions_path

      expect(response).to redirect_to(new_owner_session_path)
      expect(response.body).not_to include(Date.current.next_week(:monday).strftime("%d"))
    end

    it "paints the reduced badge with brand tokens and the closed badge muted, never the landing demo tokens" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday))
      create(:schedule_exception, :with_alternate_hours, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:tuesday))
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      expect(response.body).to include("bg-(--theme-accent-soft)")
      expect(response.body).to include("bg-surface-3")
      expect(response.body).not_to include("demo-")
    end

    it "lists many exceptions in the same number of queries as one" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday))
      sign_in_owner(owner)
      one = count_queries { get owner_schedule_exceptions_path }
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:tuesday))
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:wednesday))

      three = count_queries { get owner_schedule_exceptions_path }

      expect(three).to eq(one)
    end

    it "warns about the appointment a full-day closure leaves outside" do
      professional = create(:professional, tenant: tenant, user: owner)
      tuesday = Date.current.next_week(:tuesday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      service = create(:service, tenant: tenant)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: tuesday.in_time_zone.change(hour: 10))
      sign_in_owner(owner)

      post owner_schedule_exceptions_path, params: { schedule_exception: { occurs_on: tuesday.iso8601 } }
      follow_redirect!

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-outside-hours]")).to be_present
      expect(document.text).to include(tuesday.strftime("%d/%m"))
      expect(document.text).to include("10:00")
    end
  end

  describe "POST /owner/schedule_exceptions" do
    it "stores a full-day closure on the owner's professional" do
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      post owner_schedule_exceptions_path, params: { schedule_exception: { occurs_on: Date.current.next_week(:monday).iso8601 } }

      stored = ActsAsTenant.with_tenant(tenant) { professional.schedule_exceptions.sole }
      expect(response).to redirect_to(owner_schedule_exceptions_path)
      expect(stored).to be_closed
      expect(stored.opens_at).to be_nil
    end

    it "stores an alternate window when the owner says they attend" do
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      post owner_schedule_exceptions_path, params: { schedule_exception: { occurs_on: Date.current.next_week(:saturday).iso8601, attends: "1", opens_at: "09:00", closes_at: "12:00" } }

      stored = ActsAsTenant.with_tenant(tenant) { professional.schedule_exceptions.sole }
      expect(stored).not_to be_closed
      expect(stored.opens_at.strftime("%H:%M")).to eq("09:00")
      expect(stored.closes_at.strftime("%H:%M")).to eq("12:00")
    end

    it "discards a submitted window when the owner does not say they attend" do
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      post owner_schedule_exceptions_path, params: { schedule_exception: { occurs_on: Date.current.next_week(:monday).iso8601, opens_at: "09:00", closes_at: "12:00" } }

      stored = ActsAsTenant.with_tenant(tenant) { professional.schedule_exceptions.sole }
      expect(stored).to be_closed
      expect(stored.opens_at).to be_nil
      expect(stored.closes_at).to be_nil
    end

    it "refuses a date already registered, flags the date and keeps a single entry" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday))
      sign_in_owner(owner)

      post owner_schedule_exceptions_path, params: { schedule_exception: { occurs_on: Date.current.next_week(:monday).iso8601 } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(Nokogiri::HTML5(response.body).at_css("#schedule_exception_occurs_on").parent.at_css(".text-danger")).to be_present
      expect(ActsAsTenant.with_tenant(tenant) { professional.schedule_exceptions.count }).to eq(1)
    end

    it "refuses an attended day with no window, flags the window and writes nothing" do
      professional = create(:professional, tenant: tenant, user: owner)
      sign_in_owner(owner)

      post owner_schedule_exceptions_path, params: { schedule_exception: { occurs_on: Date.current.next_week(:saturday).iso8601, attends: "1" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("informe o horário de atendimento")
      expect(ActsAsTenant.with_tenant(tenant) { professional.schedule_exceptions.count }).to eq(0)
    end
  end

  describe "DELETE /owner/schedule_exceptions/:id" do
    it "removes the owner's exception and drops it from the list" do
      professional = create(:professional, tenant: tenant, user: owner)
      exception = create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:tuesday))
      sign_in_owner(owner)

      delete owner_schedule_exception_path(exception)

      expect(response).to redirect_to(owner_schedule_exceptions_path)
      expect(ActsAsTenant.with_tenant(tenant) { ScheduleException.exists?(exception.id) }).to be(false)
    end
  end

  describe "tenant isolation" do
    it "lists only the host's exception" do
      professional = create(:professional, tenant: tenant, user: owner)
      create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday))
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:schedule_exception, tenant: aurora, professional: create(:professional, tenant: aurora), occurs_on: Date.current.next_week(:tuesday))
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      expect(document.css("[data-exception]").size).to eq(1)
      expect(document.at_css("[data-exception]").text).to include(Date.current.next_week(:monday).strftime("%d"))
    end

    it "never removes another tenant's exception" do
      professional = create(:professional, tenant: tenant, user: owner)
      own = create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: Date.current.next_week(:monday))
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      foreign = create(:schedule_exception, tenant: aurora, professional: create(:professional, tenant: aurora), occurs_on: Date.current.next_week(:tuesday))
      sign_in_owner(owner)

      delete owner_schedule_exception_path(foreign)

      expect(ActsAsTenant.with_tenant(aurora) { ScheduleException.exists?(foreign.id) }).to be(true)
      expect(ActsAsTenant.with_tenant(tenant) { ScheduleException.exists?(own.id) }).to be(true)
    end

    it "never shows another tenant's appointment in the warning" do
      professional = create(:professional, tenant: tenant, user: owner)
      tuesday = Date.current.next_week(:tuesday)
      ActsAsTenant.with_tenant(tenant) { professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      service = create(:service, tenant: tenant)
      own_client = create(:client, tenant: tenant, name: "Cliente do Zé")
      create(:appointment, tenant: tenant, professional: professional, service: service, client: own_client, starts_at: tuesday.in_time_zone.change(hour: 19))
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      aurora_professional = create(:professional, tenant: aurora)
      ActsAsTenant.with_tenant(aurora) { aurora_professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ]) }
      aurora_service = create(:service, tenant: aurora)
      aurora_client = create(:client, tenant: aurora, name: "Cliente da Aurora")
      create(:appointment, tenant: aurora, professional: aurora_professional, service: aurora_service, client: aurora_client, starts_at: tuesday.in_time_zone.change(hour: 19))
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      document = Nokogiri::HTML5(response.body)
      expect(document.text).not_to include("Cliente da Aurora")
      expect(document.text).to include("Cliente do Zé")
    end

    it "shows only the host tenant's appointment in the outside-hours warning" do
      other = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      other_professional = create(:professional, tenant: other)
      other_day = Date.current.next_week(:wednesday)
      ActsAsTenant.with_tenant(other) do
        other_professional.replace_working_hours!(3 => [ [ "09:00", "18:00" ] ])
        create(:appointment, tenant: other, professional: other_professional, service: create(:service, tenant: other),
          client: create(:client, tenant: other, name: "Zé Cliente"), starts_at: other_day.in_time_zone.change(hour: 10))
        create(:schedule_exception, tenant: other, professional: other_professional, occurs_on: other_day)
      end

      tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
      owner = create(:user, tenant: tenant)
      professional = create(:professional, tenant: tenant, user: owner)
      day = Date.current.next_week(:tuesday)
      ActsAsTenant.with_tenant(tenant) do
        professional.replace_working_hours!(2 => [ [ "09:00", "18:00" ] ])
        create(:appointment, tenant: tenant, professional: professional, service: create(:service, tenant: tenant),
          client: create(:client, tenant: tenant, name: "Marina Alves"), starts_at: day.in_time_zone.change(hour: 10))
        create(:schedule_exception, tenant: tenant, professional: professional, occurs_on: day)
      end
      sign_in_owner(owner)

      get owner_schedule_exceptions_path

      expect(response.body).to include("Marina Alves")
      expect(response.body).not_to include("Zé Cliente")
    end
  end
end
