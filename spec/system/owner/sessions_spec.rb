require "rails_helper"

RSpec.describe "Owner login screen", type: :system, js: true do
  it "reveals the password and flips the button label when the owner taps Mostrar" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")

    visit new_owner_session_url(host: "#{tenant.subdomain}.zubio.com.br")
    fill_in "Senha", with: "s3cr3t123"
    click_on "Mostrar"

    expect(find_field("Senha")[:type]).to eq("text")
    expect(page).to have_button("Ocultar")
  end

  %w[light dark].each do |scheme|
    it "fits the login screen in a 390px phone, in #{scheme}" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      emulate_phone
      emulate_color_scheme(scheme)

      visit new_owner_session_url(host: "#{tenant.subdomain}.zubio.com.br")

      expect(page).to have_content("Entrar no painel")
      expect(page).to have_content(tenant.name)
      expect(page).to fit_the_phone_width
    end
  end

  it "shows the expired-link warning above the emblem on a 390px phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    emulate_phone

    visit edit_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br", token: "not-a-real-token")

    expect(page).to have_content(Owner::PasswordResetsController::REFUSED)
    expect(page).to have_content("Entrar no painel")
    expect(page).to fit_the_phone_width
  end

  it "draws the expired-link warning as the card of the login screen" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    emulate_phone

    visit edit_owner_password_reset_url(host: "#{tenant.subdomain}.zubio.com.br", token: "not-a-real-token")

    expect(computed("[data-alert]", "borderTopLeftRadius")).to eq("12px")
    expect(computed("[data-alert]", "paddingLeft")).to eq("14px")
    expect(computed("[data-alert] span", "fontSize")).to eq("13px")
    expect(computed("[data-alert] svg", "width")).to eq("18px")
  end

  it "keeps the focus ring on the e-mail field and drops it inside the branded password box" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    visit new_owner_session_url(host: "#{tenant.subdomain}.zubio.com.br")

    find_field("E-mail").click
    email_outline = computed("input[type=email]", "outlineStyle")
    find_field("Senha").click

    expect(email_outline).to eq("solid")
    expect(computed("input[type=password]", "outlineStyle")).to eq("none")
  end

  it "keeps the e-mail field at a zoom-safe size on a phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")

    visit new_owner_session_url(host: "#{tenant.subdomain}.zubio.com.br")

    expect(page).to keep_fields_zoom_safe
  end

  it "keeps the show-password toggle legible on a light phone" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant)
    emulate_color_scheme("light")
    visit new_owner_session_url(host: "#{tenant.subdomain}.zubio.com.br")

    expect(contrast_against("button[data-action='password-visibility#toggle']", "[data-surface]"))
      .to be >= Branding::ColorScale::MIN_CONTRAST
  end

  it "keeps the show-password toggle legible on a dark phone" do
    tenant = create(:tenant)
    create(:branding, tenant: tenant)
    emulate_color_scheme("dark")
    visit new_owner_session_url(host: "#{tenant.subdomain}.zubio.com.br")

    expect(contrast_against("button[data-action='password-visibility#toggle']", "[data-surface]"))
      .to be >= Branding::ColorScale::MIN_CONTRAST
  end
end
