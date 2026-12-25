require "rails_helper"

RSpec.describe "Owner panel", type: :system, js: true do
  it "shows the share link and the today card side by side, aligned at the top, on a 1280px desktop" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    owner = create(:user, :with_professional, tenant: tenant)
    emulate_desktop_screen(width: 1280, height: 900)
    sign_in_owner(owner)

    share_rect = page.evaluate_script("document.querySelector('[data-controller=\"clipboard\"]').getBoundingClientRect().toJSON()")
    today_rect = page.evaluate_script("document.querySelector('[data-today-card]').getBoundingClientRect().toJSON()")

    expect(share_rect["x"]).to be < today_rect["x"]
    expect(share_rect["y"].round).to eq(today_rect["y"].round)
  end

  it "opens today's agenda from Ver agenda completa" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    owner = create(:user, :with_professional, tenant: tenant)
    emulate_desktop_screen(width: 1280, height: 900)
    sign_in_owner(owner)

    click_on Components::Owner::TodayCard::AGENDA_LINK_LABEL

    expect(page).to have_css("[data-day-selector]")
    expect(page).to have_current_path(owner_appointments_path(day: Date.current.iso8601))
  end

  it "shows a single column without the today card, with no sideways scroll, on the phone" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    owner = create(:user, :with_professional, tenant: tenant)
    emulate_phone
    sign_in_owner(owner)

    expect(page).to have_css("[data-controller='clipboard']")
    expect(page).to have_no_css("[data-today-card]")
    expect(page).to fit_the_phone_width
  end

  %w[light dark].each do |scheme|
    it "keeps the link icon and the agenda link legible over the cards in #{scheme}" do
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
      emulate_desktop_screen(width: 1280, height: 900)
      emulate_color_scheme(scheme)

      sign_in_owner(create(:user, :with_professional, tenant: tenant))

      expect(contrast_against("main svg[data-icon='link']", "main [data-controller='clipboard']")).to be >= Branding::ColorScale::MIN_NON_TEXT_CONTRAST
      expect(contrast_against("[data-today-card] a", "[data-today-card]")).to be >= Branding::ColorScale::MIN_CONTRAST
    end
  end
end
