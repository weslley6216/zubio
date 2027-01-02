require "rails_helper"

RSpec.describe "Owner logo cropper", type: :system, js: true do
  let(:tenant) { create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora") }

  before do
    create(:branding, :with_logo, :with_logo_source, :with_logo_frame, tenant: tenant)
    sign_in_owner(create(:user, tenant: tenant))
    visit "http://estudio-aurora.zubio.com.br#{edit_owner_brand_logo_path}"
  end

  it "applies the size chosen on the bar with Usar logo" do
    click_on "Ajustar"
    find_field("Tamanho da logo").click
    click_on "Usar logo"

    expect(page).to have_no_css(LogoFraming::CROPPER)
    find("img[data-logo-target='preview'][src^='blob:']")
    expect(JSON.parse(find("[data-logo-target='frame']", visible: :all).value)["scale"]).to be_within(0.2).of(Math.sqrt(8))
  end

  it "leaves the previous frame in place with Cancelar" do
    previous_frame = find("[data-logo-target='frame']", visible: :all).value
    click_on "Ajustar"
    find_field("Tamanho da logo").click

    click_on "Cancelar"

    expect(page).to have_no_css(LogoFraming::CROPPER)
    expect(find("[data-logo-target='frame']", visible: :all).value).to eq(previous_frame)
    expect(find("img[data-logo-target='preview']")[:src]).not_to start_with("blob:")
  end

  it "moves the logo with the arrow keys, never out of the square" do
    click_on "Ajustar"
    stage = find("[data-logo-crop-target='stage']")

    stage.send_keys(*([ :down ] * 120))
    click_on "Usar logo"

    expect(page).to have_no_css(LogoFraming::CROPPER)
    find("img[data-logo-target='preview'][src^='blob:']")
    expect(JSON.parse(find("[data-logo-target='frame']", visible: :all).value)["y"]).to be_within(0.001).of(0.75)
  end

  it "fills the phone, with every control at least 44px tall" do
    click_on "Ajustar"

    box = find(LogoFraming::CROPPER).evaluate_script("[ this.offsetWidth, this.offsetHeight ]")
    heights = all("#{LogoFraming::CROPPER} button").map { |button| button.evaluate_script("this.offsetHeight") }
    expect(box).to eq([ Phone::WIDTH, Phone::HEIGHT ])
    expect(heights).to all(be >= 44)
    expect(page).to fit_the_phone_width
  end

  it "is a light 400px window with a close button on the desktop" do
    emulate_desktop_screen
    click_on "Ajustar"

    expect(find(LogoFraming::CROPPER).evaluate_script("this.offsetWidth")).to eq(400)
    expect(computed_hex(LogoFraming::CROPPER, "backgroundColor")).to eq("#FFFFFF")
    click_on "Fechar"
    expect(page).to have_no_css(LogoFraming::CROPPER)
  end
end
