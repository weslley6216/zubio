require "rails_helper"

RSpec.describe Views::Mailers::Owner::PasswordReset, type: :component do
  it "bands the establishment's color with its initial" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Sombracelhas")

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, token: "reset-token")))
    band = html.at_css("[data-band]")
    initial = html.at_css("[data-brand-initial]")

    expect(band["style"]).to include("background:#8E4B6B")
    expect(band["style"]).to include("color:#ffffff")
    expect(initial.text).to eq("M")
    expect(initial["style"]).to include("color:#8E4B6B")
  end

  it "titles the band and subtitles it with the establishment's name" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Sombracelhas")

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, token: "reset-token")))
    band = html.at_css("[data-band]")

    expect(band.css("div")[1].text).to eq("Recuperar senha")
    expect(band.css("div")[2].text).to eq("Mary Sombracelhas")
  end

  it "asks to choose a new password within two hours, from the owner's token" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Sombracelhas")

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, token: "reset-token"))
    button = Nokogiri::HTML5(html).at_css("a[data-primary-button]")

    expect(html).to include("Recebemos um pedido para trocar a senha da sua conta. Para escolher uma senha nova, abra este link em até 2 horas.")
    expect(button.text).to eq("Escolher nova senha")
    expect(button["style"]).to include("font-weight:700")
    expect(button["href"]).to include("mary-sombrancelhas.zubio.com.br/owner/password_reset/edit?token=reset-token")
  end

  it "warns that only the latest link works and the password stays if it wasn't the owner" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Sombracelhas")

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, token: "reset-token"))

    expect(html).to include("Se você pediu mais de uma vez, só o link mais recente funciona. Se não foi você, ignore este e-mail: sua senha continua a mesma.")
  end

  it "previews the two-hour window" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Sombracelhas")

    preheader = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, token: "reset-token"))).at_css("[data-preheader]")

    expect(preheader.text).to eq("Para escolher uma senha nova, abra este link em até 2 horas")
  end

  it "shows the establishment's logo instead of its initial when there is one" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = create(:branding, :with_logo, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Sombracelhas")

    logo = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, token: "reset-token")))
      .at_css("img[data-brand-logo]")

    expect(logo["src"]).to start_with("https://mary-sombrancelhas.zubio.com.br/rails/active_storage/")
  end

  it "bands the Zubio brand and subtitles with the host when the establishment still has no name" do
    tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
    branding = Branding.platform_default
    owner = build(:user, tenant: tenant, name: "Ana Lima")

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, token: "reset-token")))
    band = html.at_css("[data-band]")
    initial = html.at_css("[data-brand-initial]")

    expect(band["style"]).to include("background:#4F46E5")
    expect(initial.text).to eq("Z")
    expect(band.css("div")[2].text).to eq("abc123def456.zubio.com.br")
  end
end
