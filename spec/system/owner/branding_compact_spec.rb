require "rails_helper"

RSpec.describe "Owner branding on one screen", type: :system, js: true do
  it "fits each brand question on a phone screen without scrolling" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, :with_background, tenant: tenant)
    emulate_phone(width: 430, height: 800)
    sign_in_owner(create(:user, tenant: tenant))

    taller_than_screen = [ edit_owner_brand_colors_path, edit_owner_brand_name_path, edit_owner_brand_logo_path ].to_h do |path|
      visit "http://estudio-aurora.zubio.com.br#{path}"
      find_button(Views::Owner::BrandQuestions::Edit::SUBMIT_LABEL)
      [ path, page.evaluate_script("document.documentElement.scrollHeight > window.innerHeight") ]
    end

    expect(taller_than_screen).to eq(
      edit_owner_brand_colors_path => false,
      edit_owner_brand_name_path => false,
      edit_owner_brand_logo_path => false
    )
  end

  it "keeps every brand question inside the narrowest phone" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    emulate_phone(width: 320, height: 800)
    sign_in_owner(create(:user, tenant: tenant))

    scroll_width = [ edit_owner_brand_colors_path, edit_owner_brand_name_path, edit_owner_brand_logo_path ].to_h do |path|
      visit "http://estudio-aurora.zubio.com.br#{path}"
      [ path, page.evaluate_script("document.documentElement.scrollWidth") ]
    end

    expect(scroll_width).to eq(
      edit_owner_brand_colors_path => 320,
      edit_owner_brand_name_path => 320,
      edit_owner_brand_logo_path => 320
    )
  end

  it "keeps each settings swatch row on a single line on a 390px phone" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, :with_background, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))

    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_colors_path}"

    rows = page.evaluate_script(<<~JS)
      Array.from(document.querySelectorAll("[data-swatch-row]"))
        .map((row) => new Set(Array.from(row.querySelectorAll("[data-row-option]")).map((option) => Math.round(option.getBoundingClientRect().top))).size)
    JS
    expect(rows).to eq([ 1, 1 ])
    expect(page).to fit_the_phone_width
  end

  %w[light dark].each do |scheme|
    it "repaints the preview book action live as a swatch is chosen, in #{scheme}" do
      tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:branding, :with_background, tenant: tenant)
      emulate_color_scheme(scheme)
      sign_in_owner(create(:user, tenant: tenant))
      visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_colors_path}"

      within(%(fieldset[aria-label="Destaque"])) { find(%([data-row-option] [data-swatch="#F2B33D"])).click }

      expect(computed_hex("[data-preview-role='book']", "backgroundColor")).to eq("#F2B33D")
    end
  end
end
