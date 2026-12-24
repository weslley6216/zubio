require "rails_helper"

RSpec.describe "Owner share link", type: :system, js: true do
  it "confirms the copy by swapping the button label" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
    create(:branding, tenant: tenant)
    sign_in_owner(owner)

    page.execute_script(<<~JS)
      Object.defineProperty(navigator, "clipboard", {
        configurable: true,
        value: { writeText: () => Promise.resolve() }
      })
    JS
    click_button Components::Owner::ShareLink::COPY_LABEL

    expect(page).to have_content(Components::Owner::ShareLink::COPIED_LABEL)
  end

  it "keeps the address visible and raises no error without a clipboard" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
    create(:branding, tenant: tenant)
    sign_in_owner(owner)

    click_button Components::Owner::ShareLink::COPY_LABEL

    expect(page).to have_content("estudio-aurora.zubio.com.br")
    expect(page).to have_button(Components::Owner::ShareLink::COPY_LABEL)
  end

  describe "the panel variant" do
    it "shows the actions beside the address on a 1280px desktop, with the mobile block hidden" do
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
      create(:branding, tenant: tenant)
      emulate_desktop_screen(width: 1280, height: 900)
      sign_in_owner(owner)

      mobile_rect = page.evaluate_script("document.querySelector('[data-share-panel-mobile]').getBoundingClientRect().toJSON()")
      address_rect = page.evaluate_script("document.querySelector('[data-share-panel-desktop] [data-share-address]').getBoundingClientRect().toJSON()")
      whatsapp_rect = page.evaluate_script("document.querySelector('[data-share-panel-desktop] a[href*=\"wa.me\"]').getBoundingClientRect().toJSON()")

      expect(mobile_rect["height"]).to eq(0)
      expect(whatsapp_rect["y"]).to be_within(1).of(address_rect["y"])
      expect(address_rect["x"]).to be < whatsapp_rect["x"]
      expect(page).to have_no_content(Components::Owner::ShareLink::OPEN_SHORT_LABEL)
    end

    it "shows the address, then the help, then the actions on the phone, with the desktop block hidden and no sideways scroll" do
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
      create(:branding, tenant: tenant)
      emulate_phone
      sign_in_owner(owner)

      desktop_rect = page.evaluate_script("document.querySelector('[data-share-panel-desktop]').getBoundingClientRect().toJSON()")

      expect(desktop_rect["height"]).to eq(0)
      expect(page).to have_content(Components::Owner::ShareLink::WHATSAPP_LABEL)
      expect(page).to have_content(Components::Owner::ShareLink::COPY_LABEL)
      expect(page).to fit_the_phone_width
    end
  end
end
