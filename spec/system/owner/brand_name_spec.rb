require "rails_helper"

RSpec.describe "Owner brand name", type: :system, js: true do
  it "focuses the name the server refused" do
    tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://barbearia-do-ze.zubio.com.br#{edit_owner_brand_name_path}"
    fill_in "Nome da marca", with: "   "

    click_button "Salvar"

    expect(page).to have_css("#tenant_name:focus[aria-invalid='true'][aria-describedby='tenant_name_error']")
    expect(page).to have_css("#tenant_name_error")
    expect(page).to fit_the_phone_width
  end
end
