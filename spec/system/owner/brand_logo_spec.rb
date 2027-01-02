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
    expect(page).to have_no_css("label", text: "Galeria")
    expect(page).to have_button("Ajustar")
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

  it "refuses a file that is not really an image and clears the field" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"
    fake = Tempfile.new([ "fake", ".png" ])
    fake.write("not an image")
    fake.rewind

    find("input[type=file]", visible: :all, match: :first).attach_file(fake.path)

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

  it "frames a replaced logo and shows it on the page and app icon samples" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    branding = create(:branding, :with_logo, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"

    attach_file("Trocar imagem", Rails.root.join("spec/fixtures/files/logo-off-center.png"), make_visible: true)
    find("img[data-logo-target='preview'][src^='blob:']")

    expect(framed_logo[:centerX]).to be_within(0.01).of(0.5)
    expect(all("[data-logo-appearance] img").map { |image| image[:src] }.uniq).to eq([ find("img[data-logo-target='preview']")[:src] ])
    expect(page).to fit_the_phone_width
    click_on "Salvar logo"
    expect(page).to have_content("Marca atualizada.")
    ActsAsTenant.with_tenant(tenant) do
      branding.reload
      expect(branding.logo.filename.to_s).to eq("logo-off-center.png")
      expect(Vips::Image.new_from_buffer(branding.logo.download, "").size).to eq([ 1024, 1024 ])
      expect(Vips::Image.new_from_buffer(branding.logo_source.download, "").size).to eq([ 600, 300 ])
    end
  end

  it "adjusts a legacy logo over the current square and keeps that square as the original" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    branding = create(:branding, :with_wide_logo, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"

    click_on "Ajustar"
    within(LogoFraming::CROPPER) do
      click_on "Aumentar"
      click_on "Usar logo"
    end
    find("img[data-logo-target='preview'][src^='blob:']")
    click_on "Salvar logo"

    expect(page).to have_content("Marca atualizada.")
    ActsAsTenant.with_tenant(tenant) do
      branding.reload
      expect(branding.logo_frame["scale"]).to be > 1
      expect(Vips::Image.new_from_buffer(branding.logo_source.download, "").size).to eq([ 800, 600 ])
    end
  end

  it "holds Ajustar and Salvar only while the new image is being prepared" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, :with_logo, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"
    page.execute_script(<<~JS)
      const decode = window.createImageBitmap
      window.createImageBitmap = (source) => new Promise((resolve) => { window.releaseImage = () => resolve(decode(source)) })
    JS

    attach_file("Trocar imagem", Rails.root.join("spec/fixtures/files/logo-off-center.png"), make_visible: true)

    expect(page).to have_button("Ajustar", disabled: true)
    expect(page).to have_button("Salvar logo", disabled: true)
    page.execute_script("window.releaseImage()")
    expect(page).to have_button("Ajustar", disabled: false)
    expect(page).to have_button("Salvar logo", disabled: false)
  end

  it "goes back to the initial" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    create(:branding, :with_logo, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"

    click_on "Remover e voltar para a inicial"
    expect(page).to have_content("Marca atualizada.")
    perform_enqueued_jobs
    page.refresh

    expect(page).to have_content("Galeria")
    expect(page).to have_no_button("Remover e voltar para a inicial")
  end

  it "says the stored logo could not be opened" do
    tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
    branding = create(:branding, :with_logo, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"
    ActsAsTenant.with_tenant(tenant) { branding.logo.blob.service.delete(branding.logo.blob.key) }
    page.driver.browser.network.clear(:cache)

    click_on "Ajustar"

    expect(page).to have_content("Não deu para abrir a logo")
  end
end
