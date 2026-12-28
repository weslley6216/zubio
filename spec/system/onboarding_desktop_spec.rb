require "rails_helper"

RSpec.describe "Onboarding journey at 1440px", type: :system, js: true do
  it "aceita a logo arrastada para a area de upload no desktop" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    drop_file(%([data-action*="logo#drop"]), Rails.root.join("spec/fixtures/files/logo.png"), content_type: "image/png")

    expect(page).to have_css("[data-logo-target='preview']", visible: :visible)
  end

  it "recusa no drop uma imagem fora da allowlist" do
    owner = create(:user, :with_professional, name: "Ana Lima", tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440, height: 900)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"

    drop_file(%([data-action*="logo#drop"]), Rails.root.join("spec/fixtures/files/not-an-image.txt"), content_type: "text/plain")

    expect(page).to have_css("[data-logo-target='state']", text: "Essa imagem não foi aceita")
    expect(page).to have_css("[data-logo-target='preview']", visible: :hidden)
  end
end
