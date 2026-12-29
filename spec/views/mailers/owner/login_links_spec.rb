require "rails_helper"

RSpec.describe Views::Mailers::Owner::LoginLinks, type: :component do
  it "bands the Zubio brand and subtitles it with the queried address" do
    mary_tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    create(:branding, tenant: mary_tenant, accent_hex: "#8E4B6B")
    mary = build(:user, tenant: mary_tenant, email: "mary@gmail.com")

    html = Nokogiri::HTML5(render_phlex(described_class.new(targets: [ mary ], email: "mary@gmail.com")))
    band = html.at_css("[data-band]")
    initial = html.at_css("[data-brand-initial]")

    expect(band["style"]).to include("background:#4F46E5")
    expect(initial.text).to eq("Z")
    expect(band.css("div")[1].text).to eq("Seus acessos")
    expect(band.css("div")[2].text).to eq("mary@gmail.com")
  end

  it "lists one row per establishment, each with its own color, name, host and entrance" do
    ze_tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    create(:branding, :with_background, tenant: ze_tenant)
    ze = create(:user, tenant: ze_tenant, email: "ze@gmail.com")

    mary_tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    create(:branding, tenant: mary_tenant, accent_hex: "#8E4B6B")
    mary = create(:user, tenant: mary_tenant, email: "ze@gmail.com")

    html = Nokogiri::HTML5(render_phlex(described_class.new(targets: [ ze, mary ], email: "ze@gmail.com")))
    initials = html.css("[data-row-initial]")
    buttons = html.css("a[data-row-button]")

    expect(initials.map(&:text)).to eq([ "B", "M" ])
    expect(initials.first["style"]).to include("background:#F0617A")
    expect(initials.last["style"]).to include("background:#8E4B6B")
    expect(html.to_s).to include("Barbearia do Zé")
    expect(html.to_s).to include("barbearia-do-ze.zubio.com.br")
    expect(html.to_s).to include("Mary Sombracelhas")
    expect(html.to_s).to include("mary-sombrancelhas.zubio.com.br")
    expect(buttons.map(&:text).uniq).to eq([ "Entrar" ])
    expect(buttons.first["href"]).to match(%r{//barbearia-do-ze\.zubio\.com\.br/owner/login\?email=ze%40gmail\.com&token=.+})
    expect(buttons.last["href"]).to match(%r{//mary-sombrancelhas\.zubio\.com\.br/owner/login\?email=ze%40gmail\.com&token=.+})
  end

  it "lets a long host break instead of running under the entrance button" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, email: "mary@gmail.com")

    host = Nokogiri::HTML5(render_phlex(described_class.new(targets: [ owner ], email: "mary@gmail.com")))
      .css("div").find { |node| node.text == "mary-sombrancelhas.zubio.com.br" }

    expect(host["style"]).to include("word-break:break-word")
  end

  it "spaces the host from the name and leaves the text all the width the button does not use" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    create(:branding, :with_background, tenant: tenant)
    owner = build(:user, tenant: tenant, email: "ze@gmail.com")

    html = Nokogiri::HTML5(render_phlex(described_class.new(targets: [ owner ], email: "ze@gmail.com")))
    host = html.css("div").find { |node| node.text == "barbearia-do-ze.zubio.com.br" }
    action_cell = html.at_css("a[data-row-button]").parent

    expect(host["style"]).to include("margin-top:2px")
    expect(action_cell["style"]).to include("width:81px")
  end

  it "gives the entrance link a real 44px touch target" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    create(:branding, :with_background, tenant: tenant)
    owner = build(:user, tenant: tenant, email: "ze@gmail.com")

    button = Nokogiri::HTML5(render_phlex(described_class.new(targets: [ owner ], email: "ze@gmail.com")))
      .at_css("a[data-row-button]")

    expect(button["style"]).to include("display:inline-block")
    expect(button["style"]).to include("min-height:44px")
    expect(button["style"]).to include("line-height:44px")
  end

  it "shows an establishment's logo instead of its initial when there is one" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    create(:branding, :with_logo, tenant: tenant, accent_hex: "#B5123E")
    owner = build(:user, tenant: tenant, email: "ze@gmail.com")

    logo = Nokogiri::HTML5(render_phlex(described_class.new(targets: [ owner ], email: "ze@gmail.com"))).at_css("img[data-row-logo]")

    expect(logo["src"]).to start_with("https://barbearia-do-ze.zubio.com.br/rails/active_storage/")
  end

  it "labels a still-nameless establishment by its host, with the Zubio initial" do
    tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
    owner = build(:user, tenant: tenant, email: "ze@gmail.com")

    html = Nokogiri::HTML5(render_phlex(described_class.new(targets: [ owner ], email: "ze@gmail.com")))
    initial = html.at_css("[data-row-initial]")

    expect(initial.text).to eq("Z")
    expect(html.to_s).to include("abc123def456.zubio.com.br")
  end

  it "explains that each button enters the panel without a password, and previews the search" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, email: "mary@gmail.com")

    html = Nokogiri::HTML5(render_phlex(described_class.new(targets: [ owner ], email: "mary@gmail.com")))

    expect(html.to_s).to include("Cada botão entra direto no painel, sem pedir senha. Os links valem por 30 minutos. Não encaminhe este e-mail.")
    expect(html.at_css("[data-preheader]").text).to eq("Encontramos estas contas para o seu e-mail")
  end

  it "names only the queried address's establishments, never another owner's" do
    ze_tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    create(:branding, :with_background, tenant: ze_tenant)
    ze = build(:user, tenant: ze_tenant, email: "ze@gmail.com")

    html = Nokogiri::HTML5(render_phlex(described_class.new(targets: [ ze ], email: "ze@gmail.com"))).to_s

    expect(html).to include("Barbearia do Zé")
    expect(html).not_to include("Mary Sombracelhas")
    expect(html).not_to include("#8E4B6B")
  end
end
