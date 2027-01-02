require "rails_helper"

RSpec.describe "Onboarding logo framing", type: :system, js: true do
  def reach_logo_step
    tenant = create(:tenant, :onboarding)
    owner = create(:user, :with_professional, tenant: tenant)
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    tenant
  end

  it "frames a wide logo on a flat background and shows Ficou boa with it centered" do
    reach_logo_step

    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-on-white.png"), make_visible: true)

    expect(page).to have_content("Ficou boa?")
    expect(page).to have_css("img[data-logo-target='preview']:not([hidden])")
    expect(page).to have_no_css("[data-controller='logo-crop']:not([hidden])")
  end

  it "opens the cropper when the image has no flat background" do
    reach_logo_step

    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-busy.png"), make_visible: true)

    expect(page).to have_css("[data-controller='logo-crop']:not([hidden])")
  end

  it "trims a decoration that touches the border" do
    reach_logo_step

    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-corner-decoration.png"), make_visible: true)

    expect(page).to have_content("Ficou boa?")
    pixels = find("img[data-logo-target='preview']").evaluate_script(<<~JS)
      (() => {
        const canvas = document.createElement("canvas")
        canvas.width = this.naturalWidth
        canvas.height = this.naturalHeight
        canvas.getContext("2d").drawImage(this, 0, 0)
        const context = canvas.getContext("2d")
        const corner = context.getImageData(2, 2, 1, 1).data
        const center = context.getImageData(Math.floor(canvas.width / 2), Math.floor(canvas.height / 2), 1, 1).data
        return { corner: [...corner], center: [...center] }
      })()
    JS

    expect(pixels["corner"][0..2]).to all(be > 230)
    expect(pixels["center"][0..2]).not_to eq(pixels["corner"][0..2])
  end

  it "puts a light transparent logo on a dark square" do
    reach_logo_step

    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-transparent-light.png"), make_visible: true)

    expect(page).to have_content("Ficou boa?")
    frame = JSON.parse(find("[data-logo-target='frame']", visible: :all).value)
    expect(frame["bg"]).to eq("#0e1a24")
  end

  it "reduces a large phone image and accepts it" do
    reach_logo_step

    page.evaluate_async_script(<<~JS)
      const [ callback ] = arguments
      const canvas = document.createElement("canvas")
      canvas.width = 5000
      canvas.height = 5000
      const context = canvas.getContext("2d")
      context.fillStyle = "#336699"
      context.fillRect(0, 0, canvas.width, canvas.height)
      canvas.toBlob((blob) => {
        const file = new File([ blob ], "phone-photo.png", { type: "image/png" })
        const transfer = new DataTransfer()
        transfer.items.add(file)
        const input = [ ...document.querySelectorAll("input[type=file]") ].find((candidate) => candidate.accept.includes("image/png"))
        input.files = transfer.files
        input.dispatchEvent(new Event("input", { bubbles: true }))
        callback(true)
      }, "image/png")
    JS

    expect(page).to have_content("Logo enviada.")

    click_on "Continuar"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "45"
    click_on "Adicionar à lista"
    click_on "Continuar com 1 serviço"
    %w[Ter Qua Qui Sex Sáb].each { |weekday| find("label", text: weekday, exact_text: true).click }
    fill_in "working_hours_opens_at", with: "09:00"
    fill_in "working_hours_closes_at", with: "18:00"

    click_on "Publicar minha página"

    expect(page).to have_content("Sua página está no ar")
  end

  it "re-frames from Ajustar and returns to Ficou boa with the new frame" do
    reach_logo_step

    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo-on-white.png"), make_visible: true)
    expect(page).to have_content("Ficou boa?")
    frame_before = find("[data-logo-target='frame']", visible: :all).value

    click_button "Ajustar"
    expect(page).to have_css("[data-controller='logo-crop']:not([hidden])")
    find("[data-logo-crop-target='range']").click
    click_button "Usar logo"

    expect(page).to have_content("Ficou boa?")
    expect(find("[data-logo-target='frame']", visible: :all).value).not_to eq(frame_before)
  end
end
