require "rails_helper"

RSpec.describe Views::Mailers::Client::BookingReceipt, type: :component do
  it "follows the theme band, card and accent (E1·tema)" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    branding = build(:branding, :with_background, tenant: tenant)
    professional = create(:professional, tenant: tenant, display_name: "Zé Cortes")
    service = create(:service, tenant: tenant, name: "Corte + barba", duration_minutes: 70, price_cents: 7_000)
    client = create(:client, tenant: tenant, name: "Rafael Lima")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 17, 10, 0))

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment))
    band = Nokogiri::HTML5(html).at_css("[data-band]")
    initial = Nokogiri::HTML5(html).at_css("[data-brand-initial]")

    expect(html).to include("background:#16324A")
    expect(band["style"]).to include("color:#ffffff")
    expect(html).to include("background:#e7f0f8")
    expect(html).to include("color:#3e4953")
    expect(html).to include("color:#0e1a24")
    expect(html).to include("background:#cdd6df")
    expect(html).to include("background:#F0617A")
    expect(initial["style"]).to include("color:#16324A")
    expect(html).to include("1h10 · termina 11:10")
  end

  it "paints the button accent on a themeless brand" do
    tenant = create(:tenant, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = build(:branding, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment))
    band = Nokogiri::HTML5(html).at_css("[data-band]")

    expect(html).to include("background:#B5123E")
    expect(html).to include("color:#ffffff")
    expect(band["style"]).to include("background:#f8fafb")
    expect(band["style"]).not_to include("background:#B5123E")
  end

  it "switches to dark text on a light brand" do
    tenant = create(:tenant, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = build(:branding, tenant: tenant, accent_hex: "#F2C94C")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    band = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment))).at_css("[data-band]").to_html

    expect(band).to include("color:#0e1a24")
    expect(band).not_to include("color:#ffffff")
  end

  it "shows the four details with the screen's texts" do
    tenant = create(:tenant, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = build(:branding, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment))

    expect(html).to include("Quando")
    expect(html).to include("Serviço")
    expect(html).to include("Duração")
    expect(html).to include("Valor")
    expect(html).to include("Ter, 10 nov · 09:45")
    expect(html).to include("Design de sobrancelhas")
    expect(html).to include("45 min · termina 10:30")
    expect(html).to include("R$ 60,00")
    expect(html).to include("Horário confirmado")
    expect(html).to include("Mary já está sabendo, Ana.")
    expect(html).not_to include("A Mary já está sabendo")
    expect(Nokogiri::HTML5(html).at_css("html")["lang"]).to eq("pt-BR")
  end

  it "greets without an article before a masculine professional's name" do
    tenant = create(:tenant, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = build(:branding, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Kauê Souza")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Rafael Lima")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment))

    expect(html).to include("Kauê já está sabendo, Rafael.")
    expect(html).not_to include("A Kauê")
  end

  it "links the button to the appointment on the establishment's host" do
    tenant = create(:tenant, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = build(:branding, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    link = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment))).at_css("a[data-receipt-link]")

    expect(link.text).to eq("Ver ou desmarcar")
    expect(link["href"]).to include("barbearia-2k.zubio.com.br/a/#{appointment.cancel_token}")
  end

  it "explains what the button does" do
    tenant = create(:tenant, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = build(:branding, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment))

    expect(html).to include(Views::Mailers::Client::BookingReceipt::BUTTON_NOTE)
    expect(html.index(Views::Mailers::Client::BookingReceipt::BUTTON_NOTE)).to be > html.index("data-receipt-link")
  end

  it "previews with the date, time and service" do
    tenant = create(:tenant, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = build(:branding, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment)))
    preheader = html.at_css("[data-preheader]")

    expect(preheader["style"]).to include("display:none")
    expect(preheader.text).to include("Ter, 10 nov · 09:45 · Design de sobrancelhas")
    expect(html.at_css("body").elements.first).to eq(preheader)
  end

  it "follows the verified custom domain" do
    tenant = create(:tenant, :with_verified_custom_domain, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = build(:branding, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment)))

    expect(html.at_css("a[data-receipt-link]")["href"]).to include("barbeariadoze.com.br/a/")
    expect(html.at_css("a[data-signature-link]").text).to eq("barbeariadoze.com.br")
  end

  it "shows the logo once, at the top" do
    tenant = create(:tenant, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = create(:branding, :with_logo, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    logos = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment))).css("img[data-brand-logo]")

    expect(logos.size).to eq(1)
    expect(logos.first["src"]).to start_with("https://barbearia-2k.zubio.com.br/rails/active_storage/")
    expect(logos.first["alt"]).to eq("Barbearia 2K")
  end

  it "shows the initial once when there is no logo" do
    tenant = create(:tenant, name: "Titiko Crochê", subdomain: "titiko-croche")
    branding = build(:branding, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment)))

    expect(html.css("img")).to be_empty
    expect(html.css("[data-brand-initial]").map(&:text)).to eq([ "T" ])
  end

  it "signs with the name, the page and the Zubio note" do
    tenant = create(:tenant, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = build(:branding, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment))

    expect(Nokogiri::HTML5(html).at_css("a[data-signature-link]").text).to eq("barbearia-2k.zubio.com.br")
    expect(html).to include("Barbearia 2K")
    expect(html).to include("Agendado pelo Zubio")
  end

  it "rules the signature off across the whole width" do
    tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    branding = build(:branding, :with_background, tenant: tenant)
    appointment = create(:appointment, tenant: tenant, professional: create(:professional, tenant: tenant),
      service: create(:service, tenant: tenant), client: create(:client, tenant: tenant))

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment)))
    signature = html.at_css("[data-signature]")

    expect(signature["style"]).to include("border-top:1px solid #374f63")
    expect(signature.ancestors("table").first["width"]).to eq("100%")
    expect(signature.at_css("[data-signature-link]").text).to eq("barbearia-do-ze.zubio.com.br")
  end

  it "keeps another establishment's background out" do
    ze = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    create(:branding, :with_background, tenant: ze)

    mary = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: mary, background_hex: "#F6EEF2", accent_hex: "#8E4B6B")
    professional = create(:professional, tenant: mary, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: mary, name: "Design de sobrancelhas", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: mary, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: mary, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    html = render_phlex(described_class.new(tenant: mary, branding: branding, appointment: appointment))

    expect(html).not_to include("#16324A")
    expect(html).to include("#F6EEF2")
  end

  it "escapes what the establishment typed" do
    tenant = create(:tenant, name: "Barbearia 2K", subdomain: "barbearia-2k")
    branding = build(:branding, tenant: tenant, accent_hex: "#B5123E")
    professional = create(:professional, tenant: tenant, display_name: "Mary Sombracelhas")
    service = create(:service, tenant: tenant, name: "Corte <b>premium</b>", duration_minutes: 45, price_cents: 6_000)
    client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 11, 10, 9, 45))

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, appointment: appointment))

    expect(html).to include("Corte &lt;b&gt;premium&lt;/b&gt;")
  end
end
