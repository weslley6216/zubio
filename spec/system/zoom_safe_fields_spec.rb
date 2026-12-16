require "rails_helper"

RSpec.describe "Zoom-safe field convention", type: :system, js: true do
  before do
    Rails.application.routes.draw do
      get "/field_zoom_probe", to: "field_zoom_probe#show"
      get "manifest.webmanifest" => "pwa#manifest", as: :pwa_manifest
      get "startup-image" => "pwa#startup_image", as: :startup_image
      get "branding.css" => "stylesheets#branding", as: :branding_stylesheet
    end
  end

  after { Rails.application.reload_routes! }

  it "passes a page whose only field uses text-base" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant)

    visit "http://joes-barbershop.zubio.com.br/field_zoom_probe"

    expect(page).to keep_fields_zoom_safe
  end

  it "flags a page that carries a field below 16px" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant)

    visit "http://joes-barbershop.zubio.com.br/field_zoom_probe?risky=1"

    expect(page).not_to keep_fields_zoom_safe
  end
end
