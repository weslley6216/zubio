require "rails_helper"

RSpec.describe "Owner service form", type: :system, js: true do
  it "fits the new service form on the phone screen" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://estudio-aurora.zubio.com.br#{new_owner_service_path}"

    expect(page).to fit_the_phone_width
  end

  it "keeps every service field at a zoom-safe size on a phone" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://estudio-aurora.zubio.com.br#{new_owner_service_path}"

    expect(page).to keep_fields_zoom_safe
  end

  it "focuses the first field the server refused in the catalog form" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{new_owner_service_path}"
    fill_in "Nome", with: ""
    fill_in "Duração (minutos)", with: "7"

    click_button "Cadastrar serviço"

    expect(page.evaluate_script("document.activeElement.id")).to eq("service_name")
    expect(page).to have_css("#service_name[aria-invalid='true']")
  end
end
