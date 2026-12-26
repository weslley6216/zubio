require "rails_helper"

RSpec.describe "Welcome link entrance", type: :system, js: true do
  it "shows the owner's address prefilled with the platform bar and fits the phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant, email: "ze@example.com", role: "owner")
    emulate_phone

    visit new_login_link_url(host: "zubio.com.br", email: owner.email)

    expect(page).to have_content("Zubio")
    expect(page).to have_content("Entrar")
    expect(page).not_to have_content("Voltar para entrar")
    expect(find_field("E-mail").value).to eq("ze@example.com")
    expect(page).to fit_the_phone_width
  end

  it "confirms the send on its own screen with the email and mails the access links" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant, email: "ze@example.com", role: "owner")
    emulate_phone
    visit new_login_link_url(host: "zubio.com.br", email: owner.email)

    perform_enqueued_jobs { click_on "Enviar o link de acesso" }

    expect(page).to have_content("Confira seu e-mail")
    expect(page).to have_content(Views::LoginLinks::Sent::CONFIRMATION)
    expect(page).to have_content("ze@example.com")
    expect(page).to have_content(Views::LoginLinks::Sent::HINT)
    expect(page).to fit_the_phone_width
    delivery = ActionMailer::Base.deliveries.last
    expect(delivery.subject).to eq("Seus acessos no Zubio")
    expect(delivery.text_part.decoded).to include("barbearia-do-ze.zubio.com.br")
  end

  it "rests the request screen on a phone with no scroll below it" do
    emulate_phone(width: 390, height: 800)

    visit new_login_link_url(host: Tenant::PLATFORM_HOST)

    expect(page).to have_button("Enviar o link de acesso")
    expect(page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight")).to be(false)
  end

  it "rests the confirmation screen on a phone with no scroll below it" do
    emulate_phone(width: 390, height: 800)
    visit new_login_link_url(host: Tenant::PLATFORM_HOST, email: "nobody@example.com")

    click_on "Enviar o link de acesso"

    expect(page).to have_content(Views::LoginLinks::Sent::HINT)
    expect(page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight")).to be(false)
  end
end
