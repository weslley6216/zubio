require "rails_helper"

RSpec.describe "Onboarding logo framing", type: :system, js: true do
  let(:tenant) { create(:tenant, :onboarding) }

  before do
    sign_in_owner(create(:user, :with_professional, tenant: tenant))
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
  end

  it "shows a wide logo whole and centered, without the decoration that touches the border" do
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-off-center.png"), make_visible: true)

    expect(page).to have_content("Ficou boa?")
    logo = framed_logo
    expect(logo[:side]).to eq([ 1024, 1024 ])
    expect(logo[:background]).to eq([ 255, 255, 255 ])
    expect(logo[:centerX]).to be_within(0.01).of(0.5)
    expect(logo[:centerY]).to be_within(0.01).of(0.5)
    expect(logo[:width]).to be_within(0.02).of(0.84)
    expect(logo[:height]).to be_within(0.02).of(0.42)
  end

  it "puts a light transparent logo on a dark square" do
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-transparent-light.png"), make_visible: true)

    expect(page).to have_content("Ficou boa?")
    logo = framed_logo
    expect(logo[:background]).to eq([ 14, 26, 36 ])
    expect(logo[:width]).to be > 0.5
  end

  it "opens the cropper with the whole image in the square when there is no flat background" do
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-busy.png"), make_visible: true)

    within(LogoFraming::CROPPER) do
      image = find("[data-logo-crop-target='window'] img") { |candidate| candidate.evaluate_script("this.naturalWidth > 0") }
      sizes = image.evaluate_script("[ this.getBoundingClientRect().width, this.parentElement.getBoundingClientRect().width ]")
      expect(sizes.first).to be_within(1).of(sizes.last)
      expect(page).to fit_the_phone_width
    end
  end

  it "keeps asking for a logo when the first image is given up in the cropper" do
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-busy.png"), make_visible: true)
    within(LogoFraming::CROPPER) { click_on "Cancelar" }

    expect(page).to have_no_css(LogoFraming::CROPPER)
    expect(page).to have_content("Tem uma logo?")
    expect(find("[data-logo-target='signedId']", visible: :all).value).to be_blank
  end

  it "keeps the uploaded logo when a replacement is given up in the cropper" do
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-blue.png"), make_visible: true)
    find("[data-upload-state='done']")
    signed_id = find("[data-logo-target='signedId']", visible: :all).value

    attach_file("Trocar imagem", Rails.root.join("spec/fixtures/files/logo-busy.png"), make_visible: true)
    within(LogoFraming::CROPPER) { click_on "Cancelar" }

    expect(page).to have_content("Ficou boa?")
    expect(find("[data-logo-target='signedId']", visible: :all).value).to eq(signed_id)
  end

  it "keeps the uploaded logo when the upload of an adjustment fails" do
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-off-center.png"), make_visible: true)
    find("[data-upload-state='done']")
    fields = all("[data-logo-target='signedId'], [data-logo-target='sourceSignedId'], [data-logo-target='frame']", visible: :all)
    values = fields.map(&:value)
    page.driver.browser.on(:request) { |request| request.abort }
    page.driver.browser.network.intercept(pattern: "*direct_uploads*")

    click_on "Ajustar"
    click_on "Aumentar"
    click_on "Usar logo"

    expect(page).to have_content("Não deu para enviar a logo")
    expect(page).to have_content("Ficou boa?")
    expect(fields.map(&:value)).to eq(values)
    expect(framed_logo[:width]).to be_within(0.02).of(0.84)
  end

  it "shows the logo on the page card while it is still uploading" do
    page.driver.browser.on(:request) { |request| request }
    page.driver.browser.network.intercept(pattern: "*direct_uploads*")

    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-off-center.png"), make_visible: true)

    find("[data-upload-state='uploading']")
    expect(find("[data-logo-card] img")[:src]).to start_with("blob:")
  end

  it "reduces a phone photo over the size limit and accepts it" do
    photo = Tempfile.new([ "phone-photo", ".png" ])
    noise = Vips::Image.gaussnoise(2200, 2200, mean: 128, sigma: 60).cast(:uchar)
    noise.bandjoin([ noise.rot90, noise.rot180 ]).copy(interpretation: :srgb).write_to_file(photo.path)

    attach_file("Galeria", photo.path, make_visible: true)
    find("[data-upload-state='done']")

    source = ActiveStorage::Blob.find_signed(find("[data-logo-target='sourceSignedId']", visible: :all).value)
    expect(photo.size).to be > Branding::LOGO_MAX_BYTES
    expect(source.byte_size).to be <= Branding::LOGO_MAX_BYTES
  end

  it "moves the logo with one finger and returns to Ficou boa with the new position" do
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-off-center.png"), make_visible: true)
    find("[data-upload-state='done']")
    click_on "Ajustar"
    x, y = crop_window_center

    touch("touchStart", [ x, y ])
    touch("touchMove", [ x, y + 40 ])
    touch("touchEnd")
    click_on "Usar logo"

    expect(page).to have_no_css(LogoFraming::CROPPER)
    expect(page).to have_content("Ficou boa?")
    expect(JSON.parse(find("[data-logo-target='frame']", visible: :all).value)["y"]).to be_within(0.02).of(0.3)
    find("[data-upload-state='done']")
  end

  it "grows the logo with two fingers" do
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-off-center.png"), make_visible: true)
    find("[data-upload-state='done']")
    scale = JSON.parse(find("[data-logo-target='frame']", visible: :all).value)["scale"]
    click_on "Ajustar"
    x, y = crop_window_center

    touch("touchStart", [ x - 40, y ], [ x + 40, y ])
    touch("touchMove", [ x - 60, y ], [ x + 60, y ])
    touch("touchEnd")
    click_on "Usar logo"

    expect(page).to have_no_css(LogoFraming::CROPPER)
    expect(JSON.parse(find("[data-logo-target='frame']", visible: :all).value)["scale"]).to be_within(0.05).of(scale * 1.5)
  end

  it "adjusts the original again after a reload, without a new upload of it" do
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-off-center.png"), make_visible: true)
    find("[data-upload-state='done']")
    source_signed_id = find("[data-logo-target='sourceSignedId']", visible: :all).value
    page.refresh

    click_on "Ajustar"
    within(LogoFraming::CROPPER) do
      expect(page).to have_css("[data-logo-crop-target='window'] img") { |image| image.evaluate_script("this.naturalWidth") == 600 }
      click_on "Usar logo"
    end

    expect(page).to have_no_css(LogoFraming::CROPPER)
    find("[data-upload-state='done']")
    expect(find("[data-logo-target='sourceSignedId']", visible: :all).value).to eq(source_signed_id)
  end
end
