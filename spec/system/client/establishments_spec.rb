require "rails_helper"

RSpec.describe "Public establishment showcase appearance", type: :system, js: true do
  it "spans the header the full width and lays the catalog and the schedule side by side on a desktop screen" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    professional = create(:professional, tenant: tenant)
    create(:working_hour, tenant: tenant, professional: professional, weekday: Date.current.wday, opens_at: "09:00", closes_at: "18:00")
    create(:service, tenant: tenant, name: "Corte feminino")
    emulate_desktop_screen(width: 1280)

    visit "http://#{tenant.subdomain}.zubio.com.br/"
    within("turbo-frame#booking") { expect(page).to have_css("[data-slots]") }

    expect(page.evaluate_script("document.querySelector('header').getBoundingClientRect().width === window.innerWidth")).to be(true)
    expect(page.evaluate_script(<<~JS)).to be(true)
      (() => {
        const main = document.querySelector('main').getBoundingClientRect();
        const booking = document.querySelector('turbo-frame#booking').getBoundingClientRect();
        return main.left >= 0 && main.right <= booking.left && booking.right <= window.innerWidth;
      })()
    JS
  end

  it "keeps the showcase background under prefers-color-scheme dark" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    create(:service, tenant: tenant, name: "Corte")

    visit "http://#{tenant.subdomain}.zubio.com.br/"
    light_background = computed_hex("[data-page]", "backgroundColor")
    emulate_color_scheme("dark")
    visit "http://#{tenant.subdomain}.zubio.com.br/"

    expect(computed_hex("[data-page]", "backgroundColor")).to eq(light_background)
    expect(light_background).to eq("#16324A")
  end

  it "fits the phone width with every service card a touch target" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:service, tenant: tenant, name: "Corte feminino")

    visit "http://#{tenant.subdomain}.zubio.com.br/"

    expect(page).to fit_the_phone_width
    expect(page.evaluate_script("document.querySelector('[data-catalog] li').getBoundingClientRect().height")).to be >= 44
  end

  it "fills the showcase emblem with the logo cover-cropped at 52px with the canvas radius" do
    tenant = create(:tenant, subdomain: "mary-sombracelhas", name: "Mary Sombracelhas")
    create(:branding, :with_wide_logo, tenant: tenant)
    create(:service, tenant: tenant, name: "Design de sobrancelhas")

    visit "http://#{tenant.subdomain}.zubio.com.br/"

    emblem = find("[data-brand-logo]")
    expect(emblem.evaluate_script("getComputedStyle(this).objectFit")).to eq("cover")
    expect(emblem.evaluate_script("this.getBoundingClientRect().width")).to be_within(0.5).of(52)
    expect(emblem.evaluate_script("this.getBoundingClientRect().height")).to be_within(0.5).of(52)
    expect(emblem.evaluate_script("getComputedStyle(this).borderTopLeftRadius")).to eq("14px")
  end

  it "keeps a week that wraps past Sunday on one line beside the name without truncating" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 2, 3, 4, 5, 6, 0 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Corte")

    visit "http://#{tenant.subdomain}.zubio.com.br/"

    hours = find("[data-opening-hours]")
    expect(hours.text).to eq("Ter a Dom · 09:00–18:00")
    expect(hours).to fit_on_one_line
    expect(hours.evaluate_script("this.scrollWidth <= this.clientWidth")).to be(true)
    expect(page).to fit_the_phone_width
  end

  it "cuts a weekday band too wide for the showcase with an ellipsis on one line" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)
    professional = create(:professional, tenant: tenant)
    [ 0, 1, 3, 4, 5 ].each { |weekday| create(:working_hour, tenant: tenant, professional: professional, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }
    create(:service, tenant: tenant, name: "Corte")

    visit "http://#{tenant.subdomain}.zubio.com.br/"

    hours = find("[data-opening-hours]")
    expect(hours.text).to eq("Dom, Seg, Qua a Sex · 09:00–18:00")
    expect(hours).to fit_on_one_line
    expect(hours.evaluate_script("this.scrollWidth > this.clientWidth")).to be(true)
    expect(hours.evaluate_script("getComputedStyle(this).textOverflow")).to eq("ellipsis")
    expect(page).to fit_the_phone_width
  end

  it "draws the empty showcase card with the measures of its artboard" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, :with_background, tenant: tenant)

    visit "http://#{tenant.subdomain}.zubio.com.br/"

    expect(page).to have_css("main h2", text: "Nenhum serviço publicado ainda")
    expect(computed("main", "paddingTop")).to eq("20px")
    expect(computed("main h2", "fontWeight")).to eq("800")
    expect(computed("main h2", "lineHeight")).to eq("normal")
    expect(computed("main h2 + p", "lineHeight")).to eq("21px")
    expect(page).to fit_the_phone_width
  end
end
