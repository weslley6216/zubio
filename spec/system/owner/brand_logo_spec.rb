require "rails_helper"

RSpec.describe "Owner brand logo", type: :system, js: true do
  it "swaps the preview to the newly chosen image" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"

    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/logo.png"))

    expect(page).to have_css("img[data-logo-target='preview']:not([hidden])")
    expect(find("img[data-logo-target='preview']")[:src]).to start_with("blob:")
    expect(page).to have_css("img[data-logo-target='preview']") { |preview| preview.evaluate_script("this.naturalWidth") > 0 }
    expect(page).to have_css("[data-logo-target='placeholder'][hidden]", visible: :all)
  end

  it "clears a valid file chosen through the other picker when a later one is refused" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"
    gallery, camera = all("input[type=file]", visible: :all).to_a

    gallery.attach_file(Rails.root.join("spec/fixtures/files/logo.png"))
    camera.attach_file(Rails.root.join("spec/fixtures/files/not-an-image.txt"))

    expect(page).to have_content("não foi aceita")
    expect(page.evaluate_script("[...document.querySelectorAll('input[type=file]')].every((input) => input.files.length === 0)")).to be(true)
  end

  it "refuses an oversized file and clears the field" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"
    oversized = Tempfile.new([ "huge", ".png" ])
    oversized.write("0" * (Branding::LOGO_MAX_BYTES + 1))
    oversized.rewind

    find("input[type=file]", visible: :all, match: :first).attach_file(oversized.path)

    expect(page).to have_content("não foi aceita")
    expect(page).to have_css("img[data-logo-target='preview'][hidden]", visible: :all)
  end

  it "refuses a file whose type is not in the allowlist and clears the field" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"

    find("input[type=file]", visible: :all, match: :first).attach_file(Rails.root.join("spec/fixtures/files/not-an-image.txt"))

    expect(page).to have_content("não foi aceita")
    expect(page).to have_css("img[data-logo-target='preview'][hidden]", visible: :all)
  end

  it "tells the owner the logo is being sent" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"

    expect(page).to have_css("input[type=submit][data-turbo-submits-with='Enviando…']", visible: :all)
  end

  it "re-frames an existing logo in settings and saves" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    branding = create(:branding, :with_logo, :with_logo_source, :with_logo_frame, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"

    click_button "Ajustar"
    expect(page).to have_css("[data-controller='logo-crop']:not([hidden])")
    find("[data-logo-crop-target='range']").click
    click_button "Usar logo"

    expect { click_on "Salvar" }.to have_enqueued_job(Branding::PrecomputeVariantsJob).with(tenant.id)
    expect(page).to have_current_path(edit_owner_brand_logo_path)

    ActsAsTenant.with_tenant(tenant) do
      expect(branding.reload.logo_frame).not_to eq({ "scale" => 1.4, "x" => 0.0, "y" => 0.0, "bg" => "#ffffff" })
    end
  end

  it "adjusts a legacy logo without logo_source over the current square" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, :with_logo, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"

    click_button "Ajustar"

    expect(page).to have_css("[data-controller='logo-crop']:not([hidden])")
    expect(page).to have_no_content("não foi aceita")
  end
end
