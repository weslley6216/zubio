require "rails_helper"

RSpec.describe "Onboarding logo persistence", type: :system, js: true do
  it "keeps the chosen logo after a reload and saves it on submit" do
    tenant = create(:tenant, :onboarding)
    owner = create(:user, :with_professional, tenant: tenant)
    sign_in_owner(owner)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    attach_file("Galeria", Rails.root.join("spec/fixtures/files/logo.png"), make_visible: true)
    signed_id_field = find("[data-logo-target='signedId']", visible: :all) { |field| field.value.present? }
    signed_id = signed_id_field.value
    source_signed_id = find("[data-logo-target='sourceSignedId']", visible: :all).value
    frame = find("[data-logo-target='frame']", visible: :all).value
    expect(source_signed_id).to be_present

    page.refresh

    expect(find(%(img[data-logo-target="preview"]), visible: :all)[:src]).to include("/rails/active_storage/blobs/proxy/")
    expect(find("[data-logo-target='signedId']", visible: :all).value).to eq(signed_id)
    expect(find("[data-logo-target='sourceSignedId']", visible: :all).value).to eq(source_signed_id)
    expect(find("[data-logo-target='frame']", visible: :all).value).to eq(frame)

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
    ActsAsTenant.with_tenant(tenant) do
      expect(tenant.reload.branding.logo).to be_attached
      expect(tenant.branding.logo_source).to be_attached
    end
  end
end
