require "rails_helper"

RSpec.describe Views::Mailers::Owner::Completed, type: :component do
  it "bands the establishment's color with dark text when it reads better" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    branding = build(:branding, :with_background, tenant: tenant)
    owner = build(:user, tenant: tenant, name: "Ana Lima")

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner)))
    band = html.at_css("[data-band]")
    initial = html.at_css("[data-brand-initial]")

    expect(band["style"]).to include("background:#F0617A")
    expect(band["style"]).to include("color:#0e1a24")
    expect(initial.text).to eq("B")
    expect(initial["style"]).to include("color:#16324A")
  end

  it "titles the band and subtitles it with the establishment's name" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    branding = build(:branding, :with_background, tenant: tenant)
    owner = build(:user, tenant: tenant, name: "Ana Lima")

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner)))
    band = html.at_css("[data-band]")

    expect(band.css("div")[1].text).to eq("Sua página está no ar")
    expect(band.css("div")[2].text).to eq("Barbearia do Zé")
  end

  it "greets by name, shows the final address and opens the page from it" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    branding = build(:branding, :with_background, tenant: tenant)
    owner = build(:user, tenant: tenant, name: "Ana Lima")

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner))
    button = Nokogiri::HTML5(html).at_css("a[data-primary-button]")

    expect(html).to include("Olá, Ana Lima! A página de Barbearia do Zé está no ar. O endereço é:")
    expect(html).to include("barbearia-do-ze.zubio.com.br")
    expect(button.text).to eq("Abrir minha página")
    expect(button["href"]).to include("barbearia-do-ze.zubio.com.br")
  end

  it "tells the owner the link is ready to share" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    branding = build(:branding, :with_background, tenant: tenant)
    owner = build(:user, tenant: tenant, name: "Ana Lima")

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner))

    expect(html).to include("Mande esse link pra quem você quiser: é por ele que seus clientes marcam horário.")
  end

  it "shows the establishment's logo instead of its initial when there is one" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    branding = create(:branding, :with_logo, :with_background, tenant: tenant)
    owner = build(:user, tenant: tenant, name: "Ana Lima")

    logo = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner))).at_css("img[data-brand-logo]")

    expect(logo["src"]).to start_with("https://barbearia-do-ze.zubio.com.br/rails/active_storage/")
  end

  it "keeps another establishment's color and name out" do
    ze_tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    ze_branding = build(:branding, :with_background, tenant: ze_tenant)
    ze_owner = build(:user, tenant: ze_tenant, name: "Ana Lima")

    mary_tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    create(:branding, tenant: mary_tenant, accent_hex: "#8E4B6B")

    html = render_phlex(described_class.new(tenant: ze_tenant, branding: ze_branding, owner: ze_owner))

    expect(html).to include("#F0617A")
    expect(html).to include("Barbearia do Zé")
    expect(html).not_to include("#8E4B6B")
    expect(html).not_to include("Mary Sombracelhas")
  end

  it "previews announcing the page is live" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    branding = build(:branding, :with_background, tenant: tenant)
    owner = build(:user, tenant: tenant, name: "Ana Lima")

    preheader = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner))).at_css("[data-preheader]")

    expect(preheader.text).to eq("A página de Barbearia do Zé está no ar")
  end
end
