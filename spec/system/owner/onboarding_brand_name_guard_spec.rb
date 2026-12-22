require "rails_helper"

RSpec.describe "Onboarding brand name guard", type: :system, js: true do
  it "stays on the brand name step and shows the message when the name is blank" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"

    click_on "Continuar"

    expect(page).to have_css("[data-onboarding-section='name']:not([hidden])")
    expect(page).to have_content(Tenant::NAME_REQUIRED_MESSAGE)
    expect(find_field("Nome da marca")["aria-invalid"]).to eq("true")
    expect(find_field("Nome da marca")["aria-describedby"]).to eq("tenant_name-error")
  end

  it "advances to the logo question once the name is filled" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    click_on "Começar"
    find("[data-swatch-row] [data-swatch]", match: :first).click
    click_on "Continuar"
    fill_in "Nome da marca", with: "Barbearia do Zé"

    click_on "Continuar"

    expect(page).to have_content("Tem uma logo?")
  end
end
