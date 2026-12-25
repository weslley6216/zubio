require "rails_helper"

RSpec.describe "Owner panel brand", type: :system, js: true do
  before do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    emulate_phone
  end

  it "dresses the agenda in the brand accent" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#B58128")
    sign_in_owner(create(:user, tenant: tenant))

    expect(computed_hex("[data-owner-header]", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("[data-panel-subtitle]", "color")).to eq("#68798A")
    expect(computed_hex("[data-brand-initial]", "backgroundColor")).to eq("#B58128")
    expect(computed_hex("[data-brand-initial]", "color")).to eq("#0E1A24")
    expect(computed_hex("html", "backgroundColor")).to eq("#F4F6F8")
  end

  it "keeps the bar on the neutral surface in dark" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#B58128")
    emulate_color_scheme("dark")
    sign_in_owner(create(:user, tenant: tenant))

    expect(computed_hex("[data-owner-header]", "backgroundColor")).to eq("#141E27")
    expect(computed("[data-owner-header]", "borderBottomWidth")).to eq("3px")
    expect(computed_hex("[data-owner-header]", "borderBottomColor")).to eq("#B58128")
    expect(computed_hex("html", "backgroundColor")).to eq("#0B1117")
  end

  it "keeps the pure accent on the day and the action, with a lighter emblem, in dark" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#B58128")
    emulate_color_scheme("dark")
    sign_in_owner(create(:user, :with_professional, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{owner_appointments_path}"

    expect(computed_hex("a[aria-current='date']", "backgroundColor")).to eq("#B58128")
    expect(computed_hex("a[href='#{new_owner_appointment_path}']", "backgroundColor")).to eq("#B58128")
    expect(computed_hex("[data-brand-initial]", "backgroundColor")).to eq("#E0B771")
    expect(page).to fit_the_phone_width
  end

  it "never lightens the action of a deep accent in dark" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    emulate_color_scheme("dark")
    sign_in_owner(create(:user, :with_professional, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{owner_appointments_path}"

    expect(computed_hex("a[aria-current='date']", "backgroundColor")).to eq("#8E4B6B")
    expect(computed_hex("a[aria-current='date']", "color")).to eq("#FFFFFF")
    expect(computed_hex("[data-owner-header]", "borderBottomColor")).to eq("#C38EA7")
  end

  it "dresses the agenda in the chosen color" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#F0617A", background_hex: "#16324A", panel_color: "#1D4ED8")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_appointments_path}"

    expect(computed_hex("[data-owner-header]", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("a[aria-current='date']", "backgroundColor")).to eq("#1D4ED8")
    expect(computed_hex("a[href='#{new_owner_appointment_path}']", "backgroundColor")).to eq("#1D4ED8")
    expect(computed_hex("html", "backgroundColor")).to eq("#F4F6F8")
  end

  it "acts in the raw coral on the light panel" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, panel_color: "#F0617A")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_appointments_path}"

    expect(computed_hex("[data-owner-header]", "borderBottomColor")).to eq("#F0617A")
    expect(computed_hex("a[aria-current='date']", "backgroundColor")).to eq("#F0617A")
    expect(computed_hex("a[href='#{new_owner_appointment_path}']", "backgroundColor")).to eq("#F0617A")
    expect(computed_hex("a[href='#{new_owner_appointment_path}']", "color")).to eq("#0E1A24")
  end

  it "stretches the new appointment button across the phone and not across the desktop" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#B58128")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_appointments_path}"
    width = "document.querySelector(\"a[href='#{new_owner_appointment_path}']\").getBoundingClientRect().width"

    phone_width = page.evaluate_script(width)
    emulate_desktop_screen(width: 1440)
    visit "http://estudio-aurora.zubio.com.br#{owner_appointments_path}"

    expect(phone_width).to eq(350)
    expect(page.evaluate_script(width)).to be < 250
  end

  it "acts in the tone that stands out" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, panel_color: "#F9C5D9")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_appointments_path}"

    expect(computed_hex("[data-owner-header]", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("[data-owner-header]", "color")).to eq("#0E1A24")
    expect(computed_hex("a[aria-current='date']", "backgroundColor")).to eq("#C21457")
    expect(computed_hex("a[href='#{new_owner_appointment_path}']", "backgroundColor")).to eq("#C21457")
  end

  it "paints the desktop band" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#B58128")
    emulate_desktop_screen(width: 1440)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://#{tenant.subdomain}.zubio.com.br#{owner_appointments_path}"

    expect(opaque?("[data-owner-band]")).to be false
    expect(computed_hex("[data-owner-header]", "backgroundColor")).to eq("#FFFFFF")
    expect(computed("nav a[aria-current='page']", "fontWeight")).to eq("700")
    expect(computed("nav a[aria-current='page']", "borderBottomWidth")).to eq("3px")
    expect(computed_hex("nav a[aria-current='page']", "borderBottomColor")).to eq("#0E1A24")
    expect(computed("nav a:not([aria-current='page'])", "fontWeight")).to eq("700")
    expect(computed_hex("nav a:not([aria-current='page'])", "color")).to eq("#68798A")
  end

  it "keeps the open phone menu legible" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, panel_color: "#1D4ED8")
    sign_in_owner(create(:user, tenant: tenant))

    find("[data-owner-menu] summary").click
    background = Branding::ColorScale.new(computed_hex("[data-owner-menu] > div", "backgroundColor"))

    all("[data-owner-menu] > div a, [data-owner-menu] > div button").each do |item|
      color = "#" + item.evaluate_script("getComputedStyle(this).color").scan(/\d+/).first(3).map { |channel| channel.to_i.to_s(16).rjust(2, "0") }.join
      foreground = Branding::ColorScale.new(color)

      expect(foreground.contrast_against(background)).to be >= Branding::ColorScale::MIN_CONTRAST
    end
  end

  it "shows the keyboard focus on the bar" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#B58128")
    sign_in_owner(create(:user, tenant: tenant))

    page.execute_script("document.querySelector('[data-owner-menu] summary').focus()")

    outline = page.evaluate_script("getComputedStyle(document.activeElement).outlineColor")

    expect(outline).to eq(computed("[data-owner-header]", "color"))
    expect(outline).not_to eq(computed("[data-owner-header]", "backgroundColor"))
  end

  it "keeps the panel color off the client's page" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, :with_background, tenant: tenant, panel_color: "#1D4ED8")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Corte", duration_minutes: 60)
    tuesday = Date.current.next_week(:tuesday)
    create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "11:00")

    visit "http://estudio-aurora.zubio.com.br#{new_client_service_booking_path(service, day: tuesday.iso8601)}"

    expect(computed_hex("[data-page]", "backgroundColor")).to eq("#16324A")
    expect(computed_hex("a[aria-current='date']", "backgroundColor")).to eq("#F0617A")
    leaked = page.evaluate_script(<<~JS)
      Array.from(document.querySelectorAll("*")).some((element) => {
        const style = getComputedStyle(element);
        return [style.color, style.backgroundColor, style.borderTopColor].includes("rgb(29, 78, 216)");
      })
    JS
    expect(leaked).to be false
  end

  it "leaves the onboarding undressed, and dresses the agenda once it is done" do
    tenant = create(:tenant, :onboarding, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#B58128")
    owner = create(:user, tenant: tenant)
    sign_in_owner(owner)

    expect(page).to have_no_css("body[data-panel]")

    tenant.update!(name: "Estúdio Aurora", onboarding_completed_at: Time.current)
    visit "http://estudio-aurora.zubio.com.br#{owner_appointments_path}"

    expect(page).to have_css("body[data-panel]")
  end

  it "dresses the agenda the owner lands on right after signing in" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#B58128")

    sign_in_owner(create(:user, tenant: tenant))

    expect(page).to have_css("[data-owner-header]")
    expect(computed_hex("[data-owner-header]", "backgroundColor")).to eq("#FFFFFF")
    expect(computed_hex("html", "backgroundColor")).to eq("#F4F6F8")
  end

  it "undresses the login page the owner lands on right after signing out" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#B58128")
    sign_in_owner(create(:user, tenant: tenant))

    find("[data-owner-menu] summary").click
    click_on Components::Owner::Header::SIGN_OUT_LABEL

    expect(page).to have_button("Entrar")
    expect(computed_hex("html", "backgroundColor")).to eq(Branding::PanelPalette::PRODUCT_NEUTRALS.fetch(:light).fetch("canvas").upcase)
  end

  it "fits the agenda to the phone width in light and dark" do
    tenant = create(:tenant, subdomain: "estudio-aurora")
    create(:branding, tenant: tenant, accent_hex: "#B58128")
    sign_in_owner(create(:user, tenant: tenant))

    expect(page).to fit_the_phone_width

    emulate_color_scheme("dark")
    visit "http://estudio-aurora.zubio.com.br#{owner_appointments_path}"

    expect(page).to fit_the_phone_width
  end
end
