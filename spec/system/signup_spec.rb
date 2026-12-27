require "rails_helper"

RSpec.describe "Signup", type: :system, js: true do
  it "keeps the typed password hidden" do
    visit new_signup_url(host: Tenant::PLATFORM_HOST)

    fill_in "Senha", with: "s3cr3t123"

    expect(find_field("Senha")[:type]).to eq("password")
  end

  it "shows the typed password when the visitor asks for it" do
    visit new_signup_url(host: Tenant::PLATFORM_HOST)
    fill_in "Senha", with: "s3cr3t123"

    click_on "Mostrar"

    expect(find_field("Senha")[:type]).to eq("text")
  end

  it "creates the account from a name, an email and a password and opens the onboarding" do
    visit new_signup_url(host: Tenant::PLATFORM_HOST)
    fill_in "Seu nome", with: "Ana Lima"
    fill_in "E-mail", with: "ana@example.com"
    fill_in "Senha", with: "s3cr3t123"

    click_on "Criar conta"

    expect(page).to have_content("Vamos montar a sua página de agendamentos")
  end

  it "fits a 390px phone" do
    visit new_signup_url(host: Tenant::PLATFORM_HOST)

    expect(page).to fit_the_phone_width
  end

  it "rests on a phone with no scroll below it" do
    emulate_phone(width: 390, height: 800)

    visit new_signup_url(host: Tenant::PLATFORM_HOST)

    expect(page).to have_button("Criar conta")
    expect(page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight")).to be(false)
  end

  it "takes a visitor who already has an account to the platform entrance" do
    visit new_signup_url(host: Tenant::PLATFORM_HOST)

    click_on "Entrar"

    expect(page).to have_button("Enviar o link de acesso")
  end

  it "keeps the show-password toggle legible on a light phone" do
    emulate_color_scheme("light")
    visit new_signup_url(host: Tenant::PLATFORM_HOST)

    expect(contrast_against("button[data-action='password-visibility#toggle']", "[data-surface]"))
      .to be >= Branding::ColorScale::MIN_CONTRAST
  end

  it "keeps the show-password toggle legible on a dark phone" do
    emulate_color_scheme("dark")
    visit new_signup_url(host: Tenant::PLATFORM_HOST)

    expect(contrast_against("button[data-action='password-visibility#toggle']", "[data-surface]"))
      .to be >= Branding::ColorScale::MIN_CONTRAST
  end
end
