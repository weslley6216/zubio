require "rails_helper"

RSpec.describe "Landing page appearance", type: :system, js: true do
  it "loads the platform typeface" do
    visit "http://zubio.com.br/"

    expect(page).to have_css("[data-landing-root]")
    expect(computed("body", "fontFamily")).to include("Plus Jakarta Sans")
    expect(page.evaluate_script(%(document.fonts.check('1em "Plus Jakarta Sans"')))).to be true
  end

  it "paints the light surface tokens under a light color scheme" do
    emulate_color_scheme("light")

    visit "http://zubio.com.br/"

    expect(computed("html", "backgroundColor")).to eq("rgb(244, 246, 248)")
    expect(computed("html", "colorScheme")).to eq("light dark")
  end

  it "paints the dark surface tokens under a dark color scheme" do
    emulate_color_scheme("dark")

    visit "http://zubio.com.br/"

    expect(computed("html", "backgroundColor")).to eq("rgb(11, 17, 23)")
  end

  it "paints the previewed establishment in its own brand color, not a broken token" do
    visit "http://zubio.com.br/"

    expect(computed("[data-demo-bar]", "backgroundColor")).to eq("rgb(90, 63, 224)")
  end

  it "paints each identity swatch from the stylesheet, with no style attribute on the element" do
    visit "http://zubio.com.br/"

    expect(computed('[data-demo-swatch="salao"]', "backgroundColor")).to eq("rgb(90, 63, 224)")
    expect(page).to have_no_css("[data-demo-swatch][style]", visible: :all)
  end

  %w[light dark].each do |scheme|
    it "keeps the previewed establishment readable, in #{scheme}" do
      emulate_color_scheme(scheme)

      visit "http://zubio.com.br/"

      expect(opaque?("[data-demo-bar]")).to be true
      expect(contrast_ratio("[data-demo-bar]")).to be >= Branding::ColorScale::MIN_CONTRAST
    end
  end

  it "keeps the whole signup call to action inside the first screen on a small phone" do
    emulate_phone(width: 375, height: 667)

    visit "http://zubio.com.br/"

    bottom_edge = page.evaluate_script("document.getElementById('hero-cta').getBoundingClientRect().bottom")
    expect(bottom_edge).to be <= 667
  end

  %w[light dark].each do |scheme|
    it "keeps the indigo highlights readable over the page, in #{scheme}" do
      emulate_color_scheme(scheme)

      visit "http://zubio.com.br/"

      expect(contrast_against("h1 span.text-zubio-ink", "html")).to be >= Branding::ColorScale::MIN_CONTRAST
      expect(contrast_against("#como span.text-zubio-ink", "html")).to be >= Branding::ColorScale::MIN_CONTRAST
    end
  end

  %w[light dark].each do |scheme|
    it "keeps the free plan qualifier readable over the page, in #{scheme}" do
      emulate_color_scheme(scheme)

      visit "http://zubio.com.br/"

      expect(page).to have_css("#hero-free-qualifier", text: "Sem cartão.")
      expect(contrast_against("#hero-free-qualifier", "html")).to be >= Branding::ColorScale::MIN_CONTRAST
    end
  end

  it "draws a branded focus ring for whoever navigates by keyboard" do
    emulate_color_scheme("light")
    visit "http://zubio.com.br/"

    find("body").send_keys(:tab)

    expect(page.evaluate_script(%(document.activeElement.matches("a, button, summary")))).to be true
    expect(page.evaluate_script("getComputedStyle(document.activeElement).outlineColor")).to eq("rgb(79, 70, 229)")
  end

  it "gives every FAQ question a target a thumb can hit" do
    visit "http://zubio.com.br/"

    heights = page.evaluate_script(%(Array.from(document.querySelectorAll("#faq summary")).map((element) => element.getBoundingClientRect().height)))
    expect(heights.size).to eq(Views::Pages::Home::Faq::QUESTIONS.size)
    expect(heights.min).to be >= 44
  end

  it "points the cursor at every control, which the framework reset does not do for buttons" do
    visit "http://zubio.com.br/"

    cursors = page.evaluate_script(%(Array.from(document.querySelectorAll("button, summary")).map((element) => getComputedStyle(element).cursor)))
    expect(cursors).not_to be_empty
    expect(cursors.uniq).to eq([ "pointer" ])
  end

  it "repaints the page in the other theme when the visitor asks for it" do
    emulate_color_scheme("dark")
    visit "http://zubio.com.br/"
    find("header summary").click

    click_button Components::ThemeToggle::LABEL

    expect(computed("html", "backgroundColor")).to eq("rgb(244, 246, 248)")
  end

  it "keeps the chosen theme on the next visit, against the system preference" do
    emulate_color_scheme("dark")
    visit "http://zubio.com.br/"
    find("header summary").click
    click_button Components::ThemeToggle::LABEL

    visit "http://zubio.com.br/"

    expect(page.evaluate_script("document.documentElement.dataset.theme")).to eq("light")
    expect(computed("html", "backgroundColor")).to eq("rgb(244, 246, 248)")
  end

  it "never pushes the page sideways on a small phone" do
    emulate_phone(width: 375, height: 667)

    visit "http://zubio.com.br/"

    overflow = page.evaluate_script("document.documentElement.scrollWidth - document.documentElement.clientWidth")
    expect(overflow).to be <= 0
  end

  it "shows every appointment description in full on a small phone" do
    emulate_phone(width: 375, height: 667)

    visit "http://zubio.com.br/"

    details = page.all("[data-agenda-detail]", visible: :all)
    expect(details.size).to eq(Views::Pages::Home::DashboardPreview::APPOINTMENTS.size)
    expect(page.evaluate_script(%(Array.from(document.querySelectorAll("[data-agenda-detail]")).some((element) => element.scrollWidth > element.clientWidth)))).to be false
  end

  it "previews the salon by default" do
    visit "http://zubio.com.br/"

    expect(page).to have_css('[data-demo-brand="salao"]')
    expect(page).to have_content("Studio Aurora")
  end

  it "swaps the previewed establishment when another identity is picked" do
    visit "http://zubio.com.br/"

    click_on "Barbearia"

    expect(page).to have_css('[data-demo-brand="barbearia"]')
    expect(page).to have_content("Barbearia Norte")
    expect(page).to have_css('button[aria-pressed="true"]', text: "Barbearia")
  end

  it "keeps the showcase colors when the visitor comes back from the signup screen through the header" do
    visit "http://zubio.com.br#{new_signup_path}"
    find("h1", text: "Criar sua conta")

    within("header") { click_on "Zubio" }

    expect(page).to have_css("[data-demo-bar]")
    expect(computed("[data-demo-bar]", "backgroundColor")).to eq("rgb(90, 63, 224)")
  end
end
