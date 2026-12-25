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
end
