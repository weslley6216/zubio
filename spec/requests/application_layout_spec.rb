require "rails_helper"

RSpec.describe "Application layout branding", type: :request do
  before do
    Rails.application.routes.draw do
      get "/layout_probe", to: "layout_probe#show"
      get "manifest.webmanifest" => "pwa#manifest", as: :pwa_manifest
      get "owner/manifest.webmanifest" => "pwa#owner_manifest", as: :owner_pwa_manifest
      get "owner/app-icon" => "pwa#owner_icon", as: :owner_app_icon
      get "startup-image" => "pwa#startup_image", as: :startup_image
      get "owner/startup-image" => "pwa#owner_startup_image", as: :owner_startup_image
      get "branding.css" => "stylesheets#branding", as: :branding_stylesheet
    end
  end

  after { Rails.application.reload_routes! }

  it "applies a stored theme choice before the stylesheet, so the page never flashes the other one" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include(%(localStorage.getItem("theme")))
    expect(response.body.index("localStorage.getItem")).to be < response.body.index(%(rel="stylesheet"))
  end

  it "points at the tenant's brand as a sheet the browser fetches, never as inline style" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    branding = create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include(%(href="/branding.css?v=#{branding.stylesheet_digest}"))
    expect(response.body).not_to include("<style")
  end

  it "marks the brand sheet as dynamic, which is what makes a Turbo visit swap it" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include(%(<link rel="stylesheet" href="/branding.css))
    expect(response.body).to include(%(data-turbo-track="dynamic"))
  end

  it "points a tenant at its own brand sheet and not at another tenant's" do
    tenant = create(:tenant, subdomain: "salon-a")
    other_tenant = create(:tenant, subdomain: "salon-b")
    branding = create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    other_branding = create(:branding, tenant: other_tenant, accent_hex: "#DC2626")
    host! "salon-a.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include(branding.stylesheet_digest)
    expect(response.body).not_to include(other_branding.stylesheet_digest)
  end

  it "falls back to the platform default sheet when the tenant has no branding" do
    create(:tenant, subdomain: "no-branding-yet")
    host! "no-branding-yet.zubio.com.br"

    get "/layout_probe"

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(%(href="/branding.css?v=#{Branding.platform_default.stylesheet_digest}"))
  end

  it "never points at a sheet built from a accent_hex that fails validation" do
    tenant = create(:tenant, subdomain: "attacker")
    build(:branding, tenant: tenant, accent_hex: "#4F46E5; } body { display:none } .x {").save
    host! "attacker.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include(%(href="/branding.css?v=#{Branding.platform_default.stylesheet_digest}"))
    expect(response.body).not_to include("display:none")
  end

  it "includes a theme-color meta tag matching the tenant's brand" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include('<meta name="theme-color" content="#4F46E5">')
  end

  it "renders a single HTML document, with no Rails layout wrapping the Phlex view" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant)
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    expect(response.body.scan("<html").size).to eq(1)
    expect(response.body).to start_with("<!doctype html>")
  end

  it "links to the tenant's manifest" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant)
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include('<link rel="manifest" href="/manifest.webmanifest" data-turbo-track="reload">')
  end

  it "paints every page on the application surface, without each view opting in" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant)
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include(%(<html lang="pt-BR" class="bg-canvas text-ink [color-scheme:light_dark]">))
  end

  it "marks the document for the panel theme and splits theme-color by scheme when the view opts in" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant, accent_hex: "#B58128")
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe", params: { panel: "true" }

    document = Nokogiri::HTML5(response.body)
    expect(document.at_css("body[data-panel]")).to be_present
    theme_colors = document.css('meta[name="theme-color"]')
    expect(theme_colors.map { |meta| meta["media"] }).to contain_exactly("(prefers-color-scheme: light)", "(prefers-color-scheme: dark)")
    expect(theme_colors.map { |meta| meta["content"] }).to contain_exactly("#ffffff", "#141e27")
  end

  it "leaves the document without the panel theme and with a single theme-color when the view does not opt in" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    document = Nokogiri::HTML5(response.body)
    expect(document.at_css("body[data-panel]")).to be_nil
    expect(document.css('meta[name="theme-color"]').size).to eq(1)
  end

  it "points the tab icon and apple-touch-icon at the platform icons when the tenant has no logo" do
    tenant = create(:tenant, subdomain: "no-logo-icons")
    create(:branding, tenant: tenant)
    host! "no-logo-icons.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include('<link rel="apple-touch-icon" href="/icon.png">')
    expect(response.body).to include('<link rel="icon" href="/icon.png" type="image/png">')
    expect(response.body).to include('<link rel="icon" href="/icon.svg" type="image/svg+xml">')
  end

  it "announces nothing to share when a view passes no social metadata, leaving the head as before" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant, accent_hex: "#4F46E5")
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include('<meta name="theme-color" content="#4F46E5">')
    expect(Nokogiri::HTML5(response.body).css('meta[property^="og:"]')).to be_empty
  end

  it "keeps the page zoomable, pinning neither the scale nor the pinch gesture" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant)
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    viewport = Nokogiri::HTML5(response.body).at_css('meta[name="viewport"]')["content"]
    expect(viewport).to eq("width=device-width, initial-scale=1")
  end

  it "links the panel to the owner manifest and titles the app Agenda" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, :with_logo, tenant: tenant)
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe", params: { panel: "true" }

    expect(response.body).to include('<link rel="manifest" href="/owner/manifest.webmanifest" data-turbo-track="reload">')
    expect(response.body).to include('<meta name="apple-mobile-web-app-title" content="Agenda">')
  end

  it "points the panel icons at the badged owner icon when there is a logo" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, :with_logo, tenant: tenant)
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe", params: { panel: "true" }

    head = Nokogiri::HTML5(response.body).at_css("head")
    expect(head.at_css('link[rel="icon"]')["href"]).to start_with("/owner/app-icon")
    expect(head.at_css('link[rel="apple-touch-icon"]')["href"]).to start_with("/owner/app-icon")
  end

  it "keeps a logoless panel on the platform icons" do
    tenant = create(:tenant, subdomain: "no-logo-panel")
    create(:branding, tenant: tenant)
    host! "no-logo-panel.zubio.com.br"

    get "/layout_probe", params: { panel: "true" }

    expect(response.body).to include('<link rel="apple-touch-icon" href="/icon.png">')
    expect(response.body).to include('<link rel="icon" href="/icon.png" type="image/png">')
  end

  it "gives a page outside the panel the Agenda identity when it belongs to the owner, keeping its own look" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, :with_logo, tenant: tenant)
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe", params: { owner_app: "true" }

    head = Nokogiri::HTML5(response.body).at_css("head")
    expect(head.at_css('link[rel="manifest"]')["href"]).to eq("/owner/manifest.webmanifest")
    expect(head.at_css('meta[name="apple-mobile-web-app-title"]')["content"]).to eq("Agenda")
    expect(head.at_css('link[rel="apple-touch-icon"]')["href"]).to start_with("/owner/app-icon")
    expect(head.css('link[rel="apple-touch-startup-image"]').map { |link| link["href"] }).to all(start_with("/owner/startup-image"))
    expect(Nokogiri::HTML5(response.body).at_css("body")["data-panel"]).to be_nil
  end

  it "reloads the whole page when a visit crosses to the other app, so Safari installs the manifest on screen" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant)
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    expect(Nokogiri::HTML5(response.body).at_css('link[rel="manifest"]')["data-turbo-track"]).to eq("reload")
  end

  it "leaves non-panel pages on the client manifest and title" do
    tenant = create(:tenant, subdomain: "joes-barbershop")
    create(:branding, tenant: tenant)
    host! "joes-barbershop.zubio.com.br"

    get "/layout_probe"

    expect(response.body).to include('<link rel="manifest" href="/manifest.webmanifest" data-turbo-track="reload">')
    expect(response.body).not_to include("apple-mobile-web-app-title")
  end

  describe "panel apple-touch-icon tenant isolation" do
    it "resolves the panel apple-touch-icon to the tenant's own logo" do
      earlier_tenant = create(:tenant, subdomain: "earlier-panel")
      own_tenant = create(:tenant, subdomain: "own-panel")
      create(:branding, :with_logo, tenant: earlier_tenant)
      own_branding = create(:branding, :with_logo, tenant: own_tenant)
      host! "own-panel.zubio.com.br"

      get "/layout_probe", params: { panel: "true" }

      href = Nokogiri::HTML5(response.body).at_css('link[rel="apple-touch-icon"]')["href"]
      expect(href).to include("v=#{own_branding.owner_icon_digest}")
    end

    it "never resolves the panel apple-touch-icon to another tenant's logo" do
      tenant_a = create(:tenant, subdomain: "tenant-a-panel")
      tenant_b = create(:tenant, subdomain: "tenant-b-panel")
      create(:branding, :with_logo, tenant: tenant_a)
      other_branding = create(:branding, :with_logo, tenant: tenant_b)
      host! "tenant-a-panel.zubio.com.br"

      get "/layout_probe", params: { panel: "true" }

      href = Nokogiri::HTML5(response.body).at_css('link[rel="apple-touch-icon"]')["href"]
      expect(href).not_to include("v=#{other_branding.owner_icon_digest}")
    end
  end
end
