require "rails_helper"

RSpec.describe "Owner install invite timing", type: :system, js: true do
  let(:tenant) { create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora") }
  let(:dashboard_url) { "http://#{tenant.subdomain}.zubio.com.br#{owner_appointments_path}" }

  it "holds the invite on the first visit with an empty agenda" do
    owner = create(:user, tenant: tenant, name: "Ana Lima")
    create(:branding, tenant: tenant)
    emulate_android

    sign_in_owner(owner)
    offer_native_install
    page.evaluate_async_script("setTimeout(arguments[0], 0)")

    expect(page).to have_css("[data-controller='pwa-install'][hidden]", visible: :all)
  end

  it "shows the invite on the second visit" do
    owner = create(:user, tenant: tenant, name: "Ana Lima")
    create(:branding, tenant: tenant)
    emulate_android
    sign_in_owner(owner)
    visit dashboard_url
    offer_native_install

    visit dashboard_url
    wait_until { fire_before_install_prompt; page.has_css?("[data-pwa-install-target='action']:not([hidden])", wait: 0) }

    expect(page).to have_css("[data-controller='pwa-install']:not([hidden])")
  end

  it "shows the invite once an appointment exists, even on the first visit" do
    owner = create(:user, :with_professional, tenant: tenant, name: "Ana Lima")
    create(:branding, tenant: tenant)
    service = create(:service, tenant: tenant)
    client = create(:client, tenant: tenant)
    ActsAsTenant.with_tenant(tenant) do
      create(:appointment, tenant: tenant, professional: owner.professional, service: service, client: client, starts_at: Time.current.change(hour: 9))
    end
    emulate_android
    sign_in_owner(owner)

    visit dashboard_url
    wait_until { fire_before_install_prompt; page.has_css?("[data-pwa-install-target='action']:not([hidden])", wait: 0) }

    expect(page).to have_css("[data-controller='pwa-install']:not([hidden])")
  end
end
