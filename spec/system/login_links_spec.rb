require "rails_helper"

RSpec.describe "Welcome link entrance", type: :system, js: true do
  it "shows the owner's address prefilled and fits the phone" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant, email: "ze@example.com", role: "owner")
    emulate_phone

    visit new_login_link_url(host: "zubio.com.br", email: owner.email)

    expect(find_field("E-mail").value).to eq("ze@example.com")
    expect(page).to fit_the_phone_width
  end

  it "sends the access links for the current address when confirmed" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    owner = create(:user, tenant: tenant, email: "ze@example.com", role: "owner")
    emulate_phone

    visit new_login_link_url(host: "zubio.com.br", email: owner.email)
    perform_enqueued_jobs { click_on "Enviar o link de acesso" }

    expect(page).to have_content(LoginLinksController::CONFIRMATION)
    delivery = ActionMailer::Base.deliveries.last
    expect(delivery.subject).to eq("Seus acessos no Zubio")
    expect(delivery.text_part.decoded).to include("barbearia-do-ze.zubio.com.br")
  end
end
