require "rails_helper"

RSpec.describe "Google hand-off screen", type: :system, js: true do
  it "offers the manual button within the phone width when scripts are off" do
    tenant = create(:tenant, subdomain: "mary")
    service = create(:service, tenant: tenant)
    page.driver.browser.page.command("Emulation.setScriptExecutionDisabled", value: true)

    visit google_entry_url(host: Tenant::PLATFORM_HOST, tenant: tenant.subdomain, service: service.id)

    expect(page).to have_button("Continuar com o Google")
    expect(page).to fit_the_phone_width
  end
end
