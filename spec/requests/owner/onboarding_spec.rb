require "rails_helper"

RSpec.describe "Owner onboarding", type: :request do
  let(:answers) do
    {
      tenant: { name: "Barbearia do Zé" },
      branding: { accent_hex: "#2F6FED" },
      services: [ { name: "Corte", duration_minutes: "45", price: "90,00" } ],
      working_hours: { weekdays: %w[2 3], opens_at: "09:00", closes_at: "18:00" }
    }
  end

  describe "GET /owner/onboarding" do
    it "installs as the Agenda app, not as the client app" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      expect(Nokogiri::HTML5(response.body).at_css('link[rel="manifest"]')["href"]).to eq(owner_pwa_manifest_path)
    end

    it "renders welcome and the five questions in one document, only welcome visible" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      expect(response.body).to include(Components::Owner::BrandQuestion::Colors::TITLE)
      expect(response.body).to include(Components::Owner::BrandQuestion::Name::TITLE)
      expect(response.body).to include(Components::Owner::BrandQuestion::Logo::TITLE)
      expect(response.body).to include(%(data-onboarding-open-value="welcome"))
      expect(response.body).to include(%(data-onboarding-section="working_hours"))
    end

    it "carries no draft, so another device starts fresh with an empty name field" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      expect(response.body).to include(%(name="tenant[name]"))
      expect(response.body).not_to include(%(name="tenant[name]" value=))
    end

    it "redirects an owner who already finished to the panel" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      expect(response).to redirect_to(owner_panel_path)
    end

    it "redirects an anonymous visitor to login" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      host! "#{tenant.subdomain}.zubio.com.br"

      get owner_onboarding_path

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "does not show another tenant's brand or services" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:service, tenant: other_tenant, name: "Massagem")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      expect(response.body).not_to include("Estúdio Aurora")
      expect(response.body).not_to include("Massagem")
    end

    it "lists three welcome groups with the Zubio emblem and the estimated time" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      expect(response.body).to include("Sua marca: nome, logo e cor")
      expect(response.body).to include("O que você cobra")
      expect(response.body).to include("Quando você atende")
      expect(response.body).to include(">z</span>")
      expect(response.body).to include("Leva menos de três minutos")
    end

    it "shows the derived address card with the emblem and the typed name on the name question" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      expect(response.body).to include(%(data-brand-address-target="name"))
      expect(response.body).to include(%(data-brand-address-target="address"))
    end

    it "offers gallery, camera and skipping without a logo, explaining the initial on the logo question" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      expect(response.body).to include(Components::Owner::BrandQuestion::Logo::GALLERY_LABEL)
      expect(response.body).to include(Components::Owner::BrandQuestion::Logo::CAMERA_LABEL)
      expect(response.body).to include(Views::Owner::Onboarding::Document::SKIP_LABEL)
      expect(response.body).to include(Components::Owner::BrandQuestion::Logo::NO_LOGO_TEXT)
    end

    it "explains the sob consulta hint on the services question" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      expect(response.body).to include("sob consulta")
    end

    it "renders the onboarding root as the repaint scope in the T1 starting colors" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      root = Nokogiri::HTML5(response.body).at_css(%([data-controller~="onboarding"]))
      expect(root["data-preview-bg"]).to eq(Branding::Palette::STARTING.fetch(:background_hex))
      expect(root["data-preview-accent"]).to eq(Branding::Palette::STARTING.fetch(:accent_hex))
    end

    it "opens the colors question with the starting pair already selected" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      expect(response.body).to include(%(value="#{Branding::Palette::STARTING.fetch(:background_hex)}" checked))
      expect(response.body).to include(%(value="#{Branding::Palette::STARTING.fetch(:accent_hex)}" checked))
    end

    it "fills the schedule with the 09:00 to 18:00 starting point on the first visit" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("#working_hours_opens_at")["value"]).to eq("09:00")
      expect(document.at_css("#working_hours_closes_at")["value"]).to eq("18:00")
    end

    it "sizes the services and days titles and paces the welcome by 14px" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      document = Nokogiri::HTML5(response.body)
      services_title = document.css("h1").find { |node| node.text.include?(Views::Owner::Onboarding::Document::SERVICES_TITLE) }
      hours_title = document.css("h1").find { |node| node.text.include?(Views::Owner::Onboarding::Document::HOURS_TITLE) }
      welcome_stack = document.at_css("[data-welcome-stack]")
      expect(services_title["class"]).to include("text-[26px]")
      expect(hours_title["class"]).to include("text-[26px]")
      expect(welcome_stack["class"]).to include("gap-3.5")
    end

    it "styles the new service label with the shared section-label token in the neutral ink" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      get owner_onboarding_path

      label = Nokogiri::HTML5(response.body).css("span").find { |node| node.text == Views::Owner::Onboarding::Document::NEW_SERVICE_LABEL }
      expect(label["class"]).to include(Components::Form::Styles::SECTION_LABEL)
      expect(label["class"]).to include("text-ink-subtle")
    end

    it "scopes the brand roles to the preview and paints the platform questions (welcome, name, logo, colors) in the Zubio color" do
      sign_in_owner(create(:user, :with_professional, tenant: create(:tenant, :onboarding)))

      get owner_onboarding_path

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css("[data-controller~='onboarding']").key?("data-preview-brand")).to be(false)
      expect(document.at_css("[data-onboarding-section='welcome'] button")["class"].split).to include("bg-zubio")
      %w[name logo colors].each do |section|
        primary = document.at_css("[data-onboarding-section='#{section}'] button[data-action=\"onboarding#next\"]")
        expect(primary["class"].split).to include("bg-zubio")
      end
      services_primary = document.at_css("[data-onboarding-section='services'] button[data-action=\"onboarding#next\"]")
      expect(services_primary["class"].split).not_to include("bg-zubio")
      working_hours_primary = document.at_css("[data-onboarding-section='working_hours'] button[data-submit-lock-target='button']")
      expect(working_hours_primary["class"].split).not_to include("bg-zubio")
    end

    it "opens on its own accent, never on another tenant's" do
      other_tenant = create(:tenant, :onboarding)
      create(:branding, tenant: other_tenant, accent_hex: "#0F766E")
      tenant = create(:tenant, :onboarding)
      create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
      sign_in_owner(create(:user, :with_professional, tenant: tenant))

      get owner_onboarding_path

      accents = Nokogiri::HTML5(response.body).css("[data-preview-accent]").map { |node| node["data-preview-accent"] }
      expect(accents).to include("#8E4B6B")
      expect(accents).not_to include("#0F766E")
    end
  end

  describe "POST /owner/onboarding" do
    it "refuses two services with the same name in one submit and reopens services" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(
        services: [ { name: "Corte", duration_minutes: "45", price: "90,00" }, { name: "Corte", duration_minutes: "30", price: "50,00" } ]
      )

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="services"))
      expect(response.body).to include(Service::NAME_TAKEN_MESSAGE)
      ActsAsTenant.with_tenant(tenant) { expect(Service.count).to eq(0) }
    end

    it "carries the uploaded logo back on refill: fills the signed id, shows the preview and drops the no-logo card" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))
      blob = ActiveStorage::Blob.create_and_upload!(
        io: File.open(Rails.root.join("spec/fixtures/files/logo.png")),
        filename: "logo.png",
        content_type: "image/png"
      )

      post owner_onboarding_path, params: answers.merge(tenant: { name: "" }, branding: { accent_hex: "#2F6FED", logo: blob.signed_id })

      document = Nokogiri::HTML5(response.body)
      expect(response).to have_http_status(:unprocessable_content)
      expect(document.at_css(%(input[name="branding[logo]"]))["value"]).to eq(blob.signed_id)
      expect(document.at_css(%(img[data-logo-target="preview"]))["src"]).to be_present
      expect(response.body).not_to include(Components::Owner::BrandQuestion::Logo::NO_LOGO_TEXT)
    end

    it "refuses a logo that reuses another establishment's blob, reopening logo and leaving that blob attached only to its own tenant" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      foreign_blob = create(:branding, :with_logo, tenant: other_tenant).logo.blob

      post owner_onboarding_path, params: answers.merge(branding: { accent_hex: "#2F6FED", logo: foreign_blob.signed_id })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="logo"))
      expect(response.body).to include(Branding::FOREIGN_BLOB_MESSAGE)
      expect(ActiveStorage::Attachment.where(blob: foreign_blob).count).to eq(1)
      ActsAsTenant.with_tenant(other_tenant) { expect(other_tenant.branding.logo.blob).to eq(foreign_blob) }
    end

    it "reopens the logo question without the original when only the original is refused" do
      sign_in_owner(create(:user, :with_professional, tenant: create(:tenant, :onboarding)))
      other_tenant = create(:tenant)
      foreign_blob = create(:branding, :with_logo_source, tenant: other_tenant).logo_source.blob

      post owner_onboarding_path, params: answers.merge(branding: { accent_hex: "#2F6FED", logo_source: foreign_blob.signed_id, logo_frame: '{"scale":2}' })

      document = Nokogiri::HTML5(response.body)
      expect(response.body).to include(%(data-onboarding-open-value="logo"))
      expect(response.body).to include(Branding::FOREIGN_BLOB_MESSAGE)
      expect(document.at_css(%(input[name="branding[logo_source]"]))["value"]).to be_blank
      expect(document.at_css(%(input[name="branding[logo_frame]"]))["value"]).to eq("{}")
    end

    it "drops the refused logo from the reopened page, back to the no-logo state" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      foreign_blob = create(:branding, :with_logo, tenant: other_tenant).logo.blob

      post owner_onboarding_path, params: answers.merge(branding: { accent_hex: "#2F6FED", logo: foreign_blob.signed_id })

      document = Nokogiri::HTML5(response.body)
      expect(document.at_css(%(input[name="branding[logo]"]))["value"]).to be_blank
      expect(document.at_css(%(img[data-logo-target="preview"]))["src"]).to be_blank
      expect(document.css("img[data-brand-logo][src*='active_storage']")).to be_empty
      expect(response.body).to include(Components::Owner::BrandQuestion::Logo::NO_LOGO_TEXT)
      expect(response.body).not_to include(foreign_blob.signed_id)
    end

    it "opens the first failing section and still carries a later section's error" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(
        branding: { accent_hex: "not-a-hex" },
        services: [ { name: "Corte", duration_minutes: "", price: "90,00" } ]
      )

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="colors"))
      expect(response.body).to include(Service::DURATION_NOT_WHOLE_MESSAGE)
      ActsAsTenant.with_tenant(tenant) { expect(Service.count).to eq(0) }
    end

    it "carries back the marked days, hours and lunch values when another section fails" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(
        tenant: { name: "" },
        working_hours: { weekdays: %w[2 3 4 5 6], opens_at: "09:00", closes_at: "18:00", break_starts_at: "12:00", break_ends_at: "14:00" }
      )

      document = Nokogiri::HTML5(response.body)
      checked = document.css(%(input[name="working_hours[weekdays][]"][checked])).map { |node| node["value"] }
      expect(checked).to contain_exactly("2", "3", "4", "5", "6")
      expect(document.at_css("#working_hours_opens_at")["value"]).to eq("09:00")
      expect(document.at_css("#working_hours_break_starts_at")["value"]).to eq("12:00")
    end

    it "keeps the brand name and colours intact when only the schedule is refused" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(
        working_hours: { weekdays: %w[2], opens_at: "18:00", closes_at: "09:00" }
      )

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="working_hours"))
      expect(response.body).to include(%(value="Barbearia do Zé"))
    end

    it "refuses a schedule with no weekday and reopens working_hours" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(working_hours: { weekdays: [], opens_at: "09:00", closes_at: "18:00" })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="working_hours"))
      expect(response.body).to include(Onboarding::Schedule::NO_WEEKDAY_MESSAGE)
      expect(tenant.reload.onboarding_completed?).to be(false)
    end

    it "refuses an inverted lunch break with a re-render instead of a crash" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(
        working_hours: { weekdays: %w[2], opens_at: "09:00", closes_at: "18:00", break_starts_at: "14:00", break_ends_at: "12:00" }
      )

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="working_hours"))
      expect(response.body).to include(Onboarding::Schedule::BREAK_INVERTED_MESSAGE)
      expect(tenant.reload.onboarding_completed?).to be(false)
    end

    it "refuses a marked day without a closing time, flagging the range" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(working_hours: { weekdays: %w[2 3 4 5 6], opens_at: "09:00", closes_at: "" })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="working_hours"))
      expect(response.body).to include("informe o horário de fechamento")
      expect(tenant.reload.onboarding_completed?).to be(false)
    end

    it "writes everything, enqueues the completion email and hands off to the derived host" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      expect { post owner_onboarding_path, params: answers }
        .to have_enqueued_mail(OwnerMailer, :completed)

      expect(tenant.reload).to have_attributes(name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
      expect(tenant.onboarding_completed?).to be(true)
      expect(response.location).to start_with(owner_handoff_url(subdomain: "barbearia-do-ze"))
      expect(response.location).to include("token=")
    end

    it "hands out the suffixed address when the derived one collides, untouched neighbour" do
      create(:tenant, subdomain: "barbearia-do-ze")
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers

      expect(tenant.reload.subdomain).to eq("barbearia-do-ze-2")
      expect(Tenant.find_by(subdomain: "barbearia-do-ze")).to be_present
    end

    it "refuses an unreadable price, writes nothing and reopens the services section filled" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(services: [ { name: "Corte", duration_minutes: "45", price: "abc" } ])

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(Service::PRICE_UNREADABLE_MESSAGE)
      expect(response.body).to include(%(data-onboarding-open-value="services"))
      expect(tenant.reload).to have_attributes(name: nil)
      expect(tenant.onboarding_completed?).to be(false)
      ActsAsTenant.with_tenant(tenant) { expect(Service.count).to eq(0) }
    end

    it "states a service without a duration in Portuguese, with no attribute name in English" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(services: [ { name: "Corte", duration_minutes: "", price: "90,00" } ])

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(Service::DURATION_NOT_WHOLE_MESSAGE)
      expect(response.body).not_to include("Duration minutes")
    end

    it "shows a submitted service with its formatted duration and price, with the new-service card below, when a later section fails" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:service, tenant: other_tenant, name: "Massagem")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(
        services: [ { name: "Corte na máquina", duration_minutes: "30", price: "45,00" } ],
        working_hours: { weekdays: %w[2], opens_at: "18:00", closes_at: "09:00" }
      )

      expect(response.body).to include("Corte na máquina")
      expect(response.body).to include("30 min")
      expect(response.body).to include(Service::Price.label(4_500))
      expect(response.body).to include(Views::Owner::Onboarding::Document::NEW_SERVICE_LABEL)
      expect(response.body).not_to include("Massagem")
      expect(response.body).not_to include("Estúdio Aurora")
    end

    it "does not write to another tenant" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      other_tenant = create(:tenant, :onboarding, subdomain: "other123abc456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers

      expect(other_tenant.reload).to have_attributes(name: nil)
      ActsAsTenant.with_tenant(other_tenant) { expect(Service.count).to eq(0) }
    end

    it "refuses a blank brand name and reopens the name section" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(tenant: { name: "" })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="name"))
      expect(tenant.reload.onboarding_completed?).to be(false)
    end

    it "refuses an unreadable brand color and reopens the colors section" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(branding: { accent_hex: "not-a-hex" })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="colors"))
      expect(tenant.reload.onboarding_completed?).to be(false)
    end

    it "opens the first errored question in the new order on a refused submit" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(tenant: { name: "" }, branding: { accent_hex: "not-a-hex" })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="name"))
      expect(response.body).not_to include(%(data-onboarding-open-value="colors"))
    end

    it "writes the T1 starting pair when the colors question is submitted untouched" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(
        branding: { background_hex: Branding::Palette::STARTING.fetch(:background_hex), accent_hex: Branding::Palette::STARTING.fetch(:accent_hex) }
      )

      expect(tenant.reload.onboarding_completed?).to be(true)
      ActsAsTenant.with_tenant(tenant) do
        expect(tenant.branding.background_hex).to eq(Branding::Palette::STARTING.fetch(:background_hex))
        expect(tenant.branding.accent_hex).to eq(Branding::Palette::STARTING.fetch(:accent_hex))
      end
    end

    it "refuses an accent that does not stand out on the chosen background and reopens the colors section" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(
        branding: { background_hex: "#16324A", accent_hex: "custom", accent_hex_custom: "#1E3A55" }
      )

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="colors"))
      expect(response.body).to include(Branding::STANDS_OUT_MESSAGE)
      expect(tenant.reload.onboarding_completed?).to be(false)
    end

    it "refuses an unsupported logo file and reopens the logo section" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))
      pdf = Rack::Test::UploadedFile.new(StringIO.new("%PDF-1.4 fake pdf content"), "application/pdf", original_filename: "logo.pdf")

      post owner_onboarding_path, params: answers.merge(branding: { accent_hex: "#2F6FED", logo: pdf })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="logo"))
      expect(tenant.reload.onboarding_completed?).to be(false)
    end

    it "refuses a logo whose bytes are not an image and reopens the logo section" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))
      fake_png = Rack::Test::UploadedFile.new(StringIO.new("not an image"), "image/png", original_filename: "logo.png")

      post owner_onboarding_path, params: answers.merge(branding: { accent_hex: "#2F6FED", logo: fake_png })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="logo"))
      expect(tenant.reload.onboarding_completed?).to be(false)
    end

    it "refuses a direct-upload signed id pointing to non-image bytes and reopens the logo section" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))
      blob = ActiveStorage::Blob.create_and_upload!(
        io: StringIO.new("not an image"),
        filename: "logo.png",
        content_type: "image/png",
        identify: false
      )

      post owner_onboarding_path, params: answers.merge(branding: { accent_hex: "#2F6FED", logo: blob.signed_id })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="logo"))
      expect(tenant.reload.onboarding_completed?).to be(false)
    end

    it "refuses a logo over the pixel ceiling by signed id and reopens the logo section" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))
      edge = Branding::LOGO_MAX_PIXELS + 1
      blob = ActiveStorage::Blob.create_and_upload!(
        io: StringIO.new(Vips::Image.black(edge, edge).pngsave_buffer),
        filename: "huge.png",
        content_type: "image/png"
      )

      post owner_onboarding_path, params: answers.merge(branding: { accent_hex: "#2F6FED", logo: blob.signed_id })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="logo"))
      expect(tenant.reload.onboarding_completed?).to be(false)
      ActsAsTenant.with_tenant(tenant) { expect(Service.count).to eq(0) }
    end

    it "completes onboarding with a direct-upload signed id pointing to a real PNG" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))
      blob = ActiveStorage::Blob.create_and_upload!(
        io: File.open(Rails.root.join("spec/fixtures/files/logo.png")),
        filename: "logo.png",
        content_type: "image/png"
      )

      post owner_onboarding_path, params: answers.merge(branding: { accent_hex: "#2F6FED", logo: blob.signed_id })

      expect(tenant.reload.onboarding_completed?).to be(true)
    end

    it "refuses a schedule that closes before it opens and reopens the working_hours section" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      sign_in_owner(create(:user, :with_professional, tenant: tenant, name: "Ana Lima"))

      post owner_onboarding_path, params: answers.merge(working_hours: { weekdays: %w[2], opens_at: "18:00", closes_at: "09:00" })

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(%(data-onboarding-open-value="working_hours"))
      expect(tenant.reload.onboarding_completed?).to be(false)
    end
  end
end
