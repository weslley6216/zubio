require "rails_helper"

RSpec.describe "Owner password reset", type: :system, js: true do
  %w[light dark].each do |scheme|
    it "fits the recover-password request screen in a 390px phone, in #{scheme}" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      emulate_phone
      emulate_color_scheme(scheme)

      visit new_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br")

      expect(page).to have_content("Recuperar senha")
      expect(page).to have_content("Voltar para entrar")
      expect(page).to fit_the_phone_width
    end
  end

  it "confirms the send on its own screen with the typed email on a phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:user, tenant: tenant, email: "mary@gmail.com", password: "s3cr3t123", role: "owner")
    emulate_phone
    visit new_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br")

    fill_in "E-mail", with: "mary@gmail.com"
    click_on "Enviar o link"

    expect(page).to have_content("Confira seu e-mail")
    expect(page).to have_content("mary@gmail.com")
    expect(page).to have_button("Enviar de novo")
    expect(page).to fit_the_phone_width
  end

  %w[light dark].each do |scheme|
    it "fits the choose-new-password screen in a 390px phone, in #{scheme}" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant, email: "mary@gmail.com", password: "s3cr3t123", role: "owner")
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
      emulate_phone
      emulate_color_scheme(scheme)

      visit edit_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br", token: token)

      expect(page).to have_content("Escolher nova senha")
      expect(page).to have_content("Ao salvar, você já entra no painel.")
      expect(page).to fit_the_phone_width
    end
  end

  it "reveals the new password when the owner taps Mostrar" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant, email: "mary@gmail.com", password: "s3cr3t123", role: "owner")
    token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
    visit edit_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br", token: token)

    fill_in "Nova senha", with: "an0th3rpass"
    click_on "Mostrar"

    expect(find_field("Nova senha")[:type]).to eq("text")
    expect(page).to have_button("Ocultar")
  end

  it "outlines the request e-mail field in the brand color, as tall as the password box" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    emulate_color_scheme("light")

    visit new_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br")

    expect(computed_hex("input[type=email]", "borderTopColor")).to eq("#8E4B6B")
    expect(computed("input[type=email]", "borderTopWidth")).to eq("2px")
    expect(find_field("E-mail").evaluate_script("this.getBoundingClientRect().height")).to eq(52)
  end

  it "wraps a long typed email inside the confirmation box on a phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    long_email = "#{"contato" * 8}@estabelecimento-com-nome-comprido.com.br"
    emulate_phone
    visit new_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br")

    fill_in "E-mail", with: long_email
    click_on "Enviar o link"

    expect(page).to have_content(long_email)
    expect(page).to fit_the_phone_width
  end

  it "gives the reveal control a 44px touch target" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant, email: "mary@gmail.com", password: "s3cr3t123", role: "owner")
    token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }

    visit edit_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br", token: token)

    expect(find_button("Mostrar").evaluate_script("this.getBoundingClientRect().height")).to be >= 44
  end

  %w[light dark].each do |scheme|
    it "keeps the mail emblem visible on its circle, in #{scheme}" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
      emulate_color_scheme(scheme)
      visit new_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br")

      fill_in "E-mail", with: "mary@gmail.com"
      click_on "Enviar o link"

      expect(page).to have_content("Confira seu e-mail")
      expect(contrast_against("[data-icon='mail']", "span:has(> [data-icon='mail'])")).to be >= Branding::ColorScale::MIN_NON_TEXT_CONTRAST
    end
  end

  it "stretches the back bar across a desktop screen, lined up with the platform header" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    emulate_desktop_screen

    visit new_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br")

    expect(page).to have_button("Enviar o link")
    expect(find("header").evaluate_script("this.getBoundingClientRect().width")).to eq(1280)
    expect(find_link("Voltar para entrar").evaluate_script("this.firstElementChild.getBoundingClientRect().left")).to eq(88)
    expect(page.evaluate_script("document.documentElement.scrollWidth <= window.innerWidth")).to be(true)
  end

  it "focuses the new password the server refused" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant, email: "mary@gmail.com", password: "s3cr3t123", role: "owner")
    token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
    visit edit_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br", token: token)
    fill_in "Nova senha", with: "abc"

    click_button "Salvar nova senha"

    expect(page).to have_css("#password:focus[aria-invalid='true'][aria-describedby='password_error']")
    expect(page).to have_css("#password_error")
    expect(page).to fit_the_phone_width
  end
end
