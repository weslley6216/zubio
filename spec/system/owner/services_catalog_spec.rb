require "rails_helper"

RSpec.describe "Owner services catalog", type: :system, js: true do
  it "sets the new service action on the title line, right of it, as a 44px touch target" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas")
    emulate_phone
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    title = page.evaluate_script("document.querySelector('main h1').getBoundingClientRect().toJSON()")
    action = page.evaluate_script("document.querySelector('main h1 + a').getBoundingClientRect().toJSON()")
    expect(action["left"]).to be >= title["right"]
    expect(action["top"] + (action["height"] / 2)).to be_between(title["top"], title["bottom"])
    expect(action["height"]).to be >= 44
    expect(page).to fit_the_phone_width
  end

  it "opens the new service form when the owner taps the new action" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas")
    emulate_phone
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    find("main h1 + a").click

    expect(page).to have_current_path(new_owner_service_path)
  end

  %w[light dark].each do |scheme|
    it "paints the price pill in the light pair of the brand, in #{scheme}" do
      tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
      branding = create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
      create(:service, tenant: tenant, name: "Design de sobrancelhas", price_cents: 6_000)
      emulate_phone
      emulate_color_scheme(scheme)
      sign_in_owner(create(:user, tenant: tenant))

      visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

      roles = Branding::Theme.accent_role_variables(branding.panel_scale, surface_theme: scheme.to_sym)
      expect(computed_hex("[data-price]", "backgroundColor")).to eq(roles[/--theme-accent-soft:(#\h{6});/, 1].upcase)
      expect(computed_hex("[data-price]", "color")).to eq(roles[/--theme-accent-soft-ink:(#\h{6});/, 1].upcase)
    end
  end

  it "draws a disabled service on a dashed, faded card and an active one on a solid white card" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    create(:service, tenant: tenant, name: "Design de sobrancelhas")
    create(:service, tenant: tenant, name: "Micropigmentação", active: false)
    emulate_phone
    emulate_color_scheme("light")
    faded = Branding::PanelPalette::PRODUCT_NEUTRALS.fetch(:light).fetch("surface-2").upcase
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    expect(computed("[data-catalog] li:nth-child(1)", "borderTopStyle")).to eq("solid")
    expect(computed_hex("[data-catalog] li:nth-child(1)", "backgroundColor")).to eq("#FFFFFF")
    expect(computed("[data-catalog] li:nth-child(2)", "borderTopStyle")).to eq("dashed")
    expect(computed_hex("[data-catalog] li:nth-child(2)", "backgroundColor")).to eq(faded)
  end

  it "fits a long disabled service with both badges and a five-digit price on the narrowest phone" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, :price_hidden, tenant: tenant, name: "Micropigmentação fio a fio com retoque incluso",
      description: "Medição, limpeza, desenho, pigmentação e retoque em trinta dias", duration_minutes: 180,
      price_cents: 1_000_000, active: false)
    emulate_phone(width: 320, height: 800)
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    expect(page).to have_text("R$ 10.000,00")
    expect(page).to fit_the_phone_width
  end

  it "shows the table on the desktop and hides the cards" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas", price_cents: 6_000)
    emulate_desktop_screen(width: 1280)
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    expect(page).to have_css("[data-service-table]", visible: :visible)
    expect(page).to have_css("[data-catalog]", visible: :hidden)
  end

  it "shows the cards on the phone and hides the table, without sideways scroll" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas", price_cents: 6_000)
    emulate_phone
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    expect(page).to have_css("[data-catalog]", visible: :visible)
    expect(page).to have_css("[data-service-table]", visible: :hidden)
    expect(page).to fit_the_phone_width
  end

  %w[light dark].each do |scheme|
    it "paints the active situation pill in the brand soft pair on the desktop, in #{scheme}" do
      tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
      branding = create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
      create(:service, tenant: tenant, name: "Design de sobrancelhas", price_cents: 6_000)
      emulate_color_scheme(scheme)
      emulate_desktop_screen(width: 1280)
      sign_in_owner(create(:user, tenant: tenant))

      visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

      roles = Branding::Theme.accent_role_variables(branding.panel_scale, surface_theme: scheme.to_sym)
      expect(computed_hex("[data-service-table] [data-status]", "backgroundColor")).to eq(roles[/--theme-accent-soft:(#\h{6});/, 1].upcase)
      expect(computed_hex("[data-service-table] [data-status]", "color")).to eq(roles[/--theme-accent-soft-ink:(#\h{6});/, 1].upcase)
    end
  end

  it "keeps the section bar off the desktop, the band leads instead" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas")
    emulate_desktop_screen(width: 1280)
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    expect(page).to have_css("[data-section-tabs]", visible: :hidden)
    expect(page).to have_no_css("main a[href='#{owner_settings_path}']")
  end

  it "fits the section bar on the phone with 44px targets and no sideways scroll" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas")
    emulate_phone
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    expect(page).to have_css("[data-section-tabs]", visible: :visible)
    heights = page.evaluate_script(<<~JS)
      [...document.querySelectorAll('[data-section-tabs] a')].map((tab) => tab.getBoundingClientRect().height)
    JS
    expect(heights).to all(be >= 44)
    expect(page).to fit_the_phone_width
  end

  it "starts the content 20px under the section bar and the list 14px under the heading on the phone" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas")
    emulate_phone
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    bar = page.evaluate_script("document.querySelector('[data-section-tabs]').getBoundingClientRect().toJSON()")
    action = page.evaluate_script("document.querySelector('main h1 + a').getBoundingClientRect().toJSON()")
    list = page.evaluate_script("document.querySelector('[data-catalog]').getBoundingClientRect().toJSON()")
    expect(action["top"] - bar["bottom"]).to be_within(0.5).of(20)
    expect(list["top"] - action["bottom"]).to be_within(0.5).of(14)
  end

  it "sets the subtitle under the title on the desktop while the catalog is empty" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    emulate_desktop_screen(width: 1280)
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    title = page.evaluate_script("document.querySelector('main h1').getBoundingClientRect().toJSON()")
    subtitle = page.evaluate_script("document.querySelector('main h1 ~ p').getBoundingClientRect().toJSON()")
    expect(subtitle["top"]).to be >= title["bottom"]
    expect(subtitle["left"]).to eq(title["left"])
  end

  it "deactivates an active service inline on the phone card without opening the edit form" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    click_button "Desativar Design de sobrancelhas"

    expect(page).to have_button("Reativar Design de sobrancelhas")
    expect(page).to have_css("[data-catalog] li", text: /#{Views::Owner::Services::Index::DISABLED_LABEL}/i)
    expect(page).to have_current_path(owner_services_path)
    expect(page).to fit_the_phone_width
  end

  it "reactivates a disabled service inline on the phone card" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Micropigmentação", active: false)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    click_button "Reativar Micropigmentação"

    expect(page).to have_button("Desativar Micropigmentação")
    expect(find("[data-catalog] li")).to have_no_text(/#{Views::Owner::Services::Index::DISABLED_LABEL}/i)
    expect(page).to have_current_path(owner_services_path)
  end

  it "sets the deactivate action neutral, 44px, right of the price, on the phone card" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas", price_cents: 6_000)
    emulate_color_scheme("light")
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    price = page.evaluate_script("document.querySelector('[data-catalog] [data-price]').getBoundingClientRect().toJSON()")
    action = page.evaluate_script("document.querySelector('[data-catalog] li button').getBoundingClientRect().toJSON()")
    expect(action["left"] - price["right"]).to be_within(0.5).of(12)
    expect(action.values_at("width", "height")).to eq([ 44, 44 ])
    expect(computed_hex("[data-catalog] li button", "borderTopColor")).to eq("#E4EAEF")
    expect(computed_hex("[data-catalog] li button", "color")).to eq("#68798A")
  end

  it "draws the disabled badge in the compact size of the board on the phone card" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Micropigmentação", active: false)
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    badge = "[data-catalog] li a + span"
    expect(find(badge)).to have_text(/#{Views::Owner::Services::Index::DISABLED_LABEL}/i)
    expect(computed(badge, "fontSize")).to eq("10px")
    expect(computed(badge, "fontWeight")).to eq("800")
    expect(computed(badge, "letterSpacing")).to eq("0.4px")
    expect(computed(badge, "padding")).to eq("3px 8px")
  end

  it "shows the pencil and then a neutral action button in the desktop row" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas")
    create(:service, tenant: tenant, name: "Micropigmentação", active: false)
    emulate_color_scheme("light")
    emulate_desktop_screen(width: 1280)
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    icons = all("[data-service-table] a [data-icon], [data-service-table] button [data-icon]").map { |icon| icon["data-icon"] }
    pencil = page.evaluate_script("document.querySelector('[data-service-table] a').getBoundingClientRect().toJSON()")
    action = page.evaluate_script("document.querySelector('[data-service-table] button').getBoundingClientRect().toJSON()")
    expect(icons).to eq(%w[pen-line power pen-line rotate-ccw])
    expect(action["left"] - pencil["right"]).to be_within(0.5).of(6)
    expect(action.values_at("top", "width", "height")).to eq([ pencil["top"], 40, 40 ])
    expect(computed_hex("[data-service-table] button", "color")).to eq("#68798A")
  end

  it "deactivates a service from the desktop row" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:service, tenant: tenant, name: "Design de sobrancelhas")
    emulate_desktop_screen(width: 1280)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://mary-sombracelhas.zubio.com.br#{owner_services_path}"

    click_button "Desativar Design de sobrancelhas"

    expect(page).to have_button("Reativar Design de sobrancelhas")
    expect(page).to have_css("[data-service-table] [data-status]", text: Views::Owner::Services::Index::DISABLED_LABEL)
  end
end
