require "rails_helper"

RSpec.describe "Owner logo cropper", type: :system, js: true do
  it "opens the cropper from Ajustar, changes the frame, and applies it with Usar logo" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, :with_logo, :with_logo_source, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"

    click_button "Ajustar"
    expect(page).to have_css("[data-controller='logo-crop']:not([hidden])")
    previous_frame = find("[data-logo-target='frame']", visible: :all).value
    find("[data-logo-crop-target='range']").click
    click_button "Usar logo"

    expect(page).to have_css("[data-controller='logo-crop'][hidden]", visible: :all)
    expect(find("[data-logo-target='frame']", visible: :all).value).not_to eq(previous_frame)
  end

  it "leaves the previous frame in place when Cancelar is tapped" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, :with_logo, :with_logo_source, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"

    click_button "Ajustar"
    previous_frame = find("[data-logo-target='frame']", visible: :all).value
    find("[data-logo-crop-target='range']").click
    click_button "Cancelar"

    expect(page).to have_css("[data-controller='logo-crop'][hidden]", visible: :all)
    expect(find("[data-logo-target='frame']", visible: :all).value).to eq(previous_frame)
  end
end
