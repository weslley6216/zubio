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

    it "keeps the card inside the page margins on a 360px phone" do
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:branding, tenant: tenant)
      emulate_phone(width: 360, height: 800)

      sign_in_owner(create(:user, tenant: tenant))

      card_rect = page.evaluate_script("document.querySelector('main [data-controller=\"clipboard\"]').getBoundingClientRect().toJSON()")
      expect(card_rect["left"]).to eq(20)
      expect(card_rect["right"]).to eq(340)
    end

    it "stretches the address up to the actions on the desktop, whatever its length" do
      tenant = create(:tenant, subdomain: "bar", name: "Bar")
      create(:branding, tenant: tenant)
      emulate_desktop_screen(width: 1280, height: 900)

      sign_in_owner(create(:user, tenant: tenant))

      row_right = page.evaluate_script("document.querySelector('[data-share-panel-desktop]').getBoundingClientRect().right")
      whatsapp_right = page.evaluate_script("document.querySelector('[data-share-panel-desktop] a[href*=\"wa.me\"]').getBoundingClientRect().right")
      expect(whatsapp_right).to be_within(1).of(row_right)
    end

    it "breaks a long address at the hyphen on the desktop, not in the middle of the domain" do
      tenant = create(:tenant, subdomain: "mary-sombrancelhas", name: "Mary Sombracelhas")
      create(:branding, tenant: tenant)
      emulate_desktop_screen(width: 1280, height: 900)

      sign_in_owner(create(:user, tenant: tenant))

      domain_lines = page.evaluate_script(<<~JS)
        (() => {
          const address = document.querySelector("[data-share-panel-desktop] [data-share-address]").firstChild
          const range = document.createRange()
          range.setStart(address, address.data.indexOf("zubio.com.br"))
          range.setEnd(address, address.data.length)
          return range.getClientRects().length
        })()
      JS
      expect(domain_lines).to eq(1)
    end
  end
end
