require "rails_helper"

RSpec.describe Views::Mailers::Owner::Welcome, type: :component do
  it "bands the Zubio brand with the owner's initial" do
    owner = build(:user, name: "José Carlos", email: "jose@example.com")

    html = Nokogiri::HTML5(render_phlex(described_class.new(owner: owner)))
    band = html.at_css("[data-band]")
    initial = html.at_css("[data-brand-initial]")

    expect(band["style"]).to include("background:#4F46E5")
    expect(band["style"]).to include("color:#ffffff")
    expect(initial.text).to eq("Z")
    expect(initial["style"]).to include("color:#4F46E5")
  end

  it "titles the band and subtitles it with the owner's name" do
    owner = build(:user, name: "José Carlos", email: "jose@example.com")

    html = Nokogiri::HTML5(render_phlex(described_class.new(owner: owner)))
    band = html.at_css("[data-band]")

    expect(band.css("div")[1].text).to eq("Sua conta está pronta")
    expect(band.css("div")[2].text).to eq("José Carlos")
  end

  it "greets by name and sends the button to the platform login link" do
    owner = build(:user, name: "José Carlos", email: "jose@example.com")

    html = render_phlex(described_class.new(owner: owner))
    button = Nokogiri::HTML5(html).at_css("a[data-primary-button]")

    expect(html).to include("Olá, José Carlos! Sua conta no Zubio está criada. Quando quiser voltar e continuar de onde parou, é por este link:")
    expect(button.text).to eq("Continuar de onde parei")
    expect(button["href"]).to include("zubio.com.br/login_link/new?email=jose%40example.com")
  end

  it "shows the platform host under the button, never a provisional subdomain" do
    owner = build(:user, name: "José Carlos", email: "jose@example.com")

    host_line = Nokogiri::HTML5(render_phlex(described_class.new(owner: owner))).at_css("[data-platform-host]")

    expect(host_line.text).to eq("zubio.com.br")
  end

  it "explains that the page is still hidden from clients" do
    owner = build(:user, name: "José Carlos", email: "jose@example.com")

    html = render_phlex(described_class.new(owner: owner))

    expect(html).to include("Ainda não terminou de montar sua página? Ela só aparece para as clientes depois do último passo.")
  end

  it "balances the note's lines so no word is left alone" do
    owner = build(:user, name: "José Carlos", email: "jose@example.com")

    note = Nokogiri::HTML5(render_phlex(described_class.new(owner: owner))).css("p").last

    expect(note["style"]).to include("text-wrap:pretty")
  end

  it "previews with the return message" do
    owner = build(:user, name: "José Carlos", email: "jose@example.com")

    preheader = Nokogiri::HTML5(render_phlex(described_class.new(owner: owner))).at_css("[data-preheader]")

    expect(preheader.text).to eq("Quando quiser voltar e continuar de onde parou, é por este link")
  end
end
