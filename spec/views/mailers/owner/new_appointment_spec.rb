require "rails_helper"

RSpec.describe Views::Mailers::Owner::NewAppointment, type: :component do
  it "bands the establishment's brand color with the initial" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Alves")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
    client = create(:client, tenant: tenant, name: "Ana Paula Souza", phone: "11987654321")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 9, 8, 9, 45))

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, appointment: appointment)))
    band = html.at_css("[data-band]")
    initial = html.at_css("[data-brand-initial]")

    expect(band["style"]).to include("background:#8E4B6B")
    expect(band["style"]).to include("color:#ffffff")
    expect(initial.text).to eq("M")
  end

  it "titles the band and subtitles it with the client and owner's first names" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Alves")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
    client = create(:client, tenant: tenant, name: "Ana Paula Souza", phone: "11987654321")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 9, 8, 9, 45))

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, appointment: appointment)))
    band = html.at_css("[data-band]")

    expect(band.css("div")[1].text).to eq("Novo agendamento")
    expect(band.css("div")[2].text).to eq("Ana marcou pela sua página, Mary.")
  end

  it "shows the four card lines with the appointment's details" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Alves")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
    client = create(:client, tenant: tenant, name: "Ana Paula Souza", phone: "11987654321")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 9, 8, 9, 45))

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, appointment: appointment))

    expect(html).to include("Quando")
    expect(html).to include("Serviço")
    expect(html).to include("Cliente")
    expect(html).to include("WhatsApp")
    expect(html).to include("Ter, 8 set · 09:45")
    expect(html).to include("Design de sobrancelhas")
    expect(html).to include("Ana Paula Souza")
    expect(html).to include("(11) 98765-4321")
  end

  it "opens the appointment's day on the owner agenda" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Alves")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
    client = create(:client, tenant: tenant, name: "Ana Paula Souza", phone: "11987654321")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 9, 8, 9, 45))

    button = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, appointment: appointment)))
      .at_css("a[data-primary-button]")

    expect(button.text).to eq("Abrir na agenda")
    expect(button["href"]).to include("mary-sombrancelhas.zubio.com.br/owner/appointments/#{appointment.id}")
  end

  it "calls the client on WhatsApp from the secondary button" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Alves")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
    client = create(:client, tenant: tenant, name: "Ana Paula Souza", phone: "11987654321")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 9, 8, 9, 45))

    button = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, appointment: appointment)))
      .at_css("a[data-secondary-button]")

    expect(button.text).to eq("Chamar no WhatsApp")
    expect(button["href"]).to eq(client.whatsapp_url)
  end

  it "notes that the slot is already blocked on the agenda" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Alves")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
    client = create(:client, tenant: tenant, name: "Ana Paula Souza", phone: "11987654321")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 9, 8, 9, 45))

    html = render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, appointment: appointment))

    expect(html).to include("O horário já está bloqueado na sua agenda. Para desmarcar, use o painel.")
  end

  it "explains in the footer that this is recurring, per booked slot" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Alves")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
    client = create(:client, tenant: tenant, name: "Ana Paula Souza", phone: "11987654321")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 9, 8, 9, 45))

    footer_note = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, appointment: appointment)))
      .at_css("[data-footer-note]")

    expect(footer_note.text).to eq("Você recebe este aviso a cada horário marcado na sua página.")
  end

  it "shows the establishment's logo instead of its initial when there is one" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = create(:branding, :with_logo, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Alves")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
    client = create(:client, tenant: tenant, name: "Ana Paula Souza", phone: "11987654321")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 9, 8, 9, 45))

    logo = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, appointment: appointment)))
      .at_css("img[data-brand-logo]")

    expect(logo["src"]).to start_with("https://mary-sombrancelhas.zubio.com.br/rails/active_storage/")
  end

  it "keeps another establishment's brand color and owner out" do
    ze_tenant = create(:tenant, name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
    create(:branding, tenant: ze_tenant, accent_hex: "#16324A")
    create(:user, tenant: ze_tenant, name: "Zélia Souza")

    mary_tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    mary_branding = build(:branding, tenant: mary_tenant, accent_hex: "#8E4B6B")
    mary_owner = build(:user, tenant: mary_tenant, name: "Mary Alves")
    mary_professional = create(:professional, tenant: mary_tenant)
    mary_service = create(:service, tenant: mary_tenant, name: "Design de sobrancelhas")
    mary_client = create(:client, tenant: mary_tenant, name: "Ana Paula Souza", phone: "11987654321")
    mary_appointment = create(:appointment, tenant: mary_tenant, professional: mary_professional, service: mary_service, client: mary_client,
      starts_at: Time.zone.local(2026, 9, 8, 9, 45))

    html = render_phlex(described_class.new(tenant: mary_tenant, branding: mary_branding, owner: mary_owner, appointment: mary_appointment))

    expect(html).to include("#8E4B6B")
    expect(html).to include("Mary")
    expect(html).not_to include("#16324A")
    expect(html).not_to include("Zélia")
  end

  it "previews with the service and the client's phone" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Alves")
    professional = create(:professional, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
    client = create(:client, tenant: tenant, name: "Ana Paula Souza", phone: "11987654321")
    appointment = create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
      starts_at: Time.zone.local(2026, 9, 8, 9, 45))

    preheader = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, appointment: appointment)))
      .at_css("[data-preheader]")

    expect(preheader.text).to eq("Design de sobrancelhas · (11) 98765-4321")
  end

  it "spaces the buttons, the divider and the footer as drawn" do
    tenant = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombrancelhas")
    branding = build(:branding, tenant: tenant, accent_hex: "#8E4B6B")
    owner = build(:user, tenant: tenant, name: "Mary Alves")
    appointment = create(:appointment, tenant: tenant)

    html = Nokogiri::HTML5(render_phlex(described_class.new(tenant: tenant, branding: branding, owner: owner, appointment: appointment)))
    footer_note = html.at_css("[data-footer-note]")

    expect(html.at_css("a[data-primary-button]").ancestors("table").first["style"]).to eq("margin-top:16px;")
    expect(html.at_css("a[data-secondary-button]").ancestors("table").first["style"]).to eq("margin-top:10px;")
    expect(footer_note.parent.previous_element["style"]).to include("margin-top:24px")
    expect(footer_note.next_element["style"]).to include("margin-top:12px")
  end
end
