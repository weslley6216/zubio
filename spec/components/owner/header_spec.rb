require "rails_helper"

RSpec.describe Components::Owner::Header, type: :component do
  let(:tenant) { build(:tenant, name: "Mary Sombracelhas") }
  let(:branding) { build(:branding, tenant: tenant) }

  it "lists the desktop destinations in order and marks the current one" do
    html = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :services))

    document = Nokogiri::HTML5.fragment(html)
    band_links = document.css("[data-owner-band] nav a")
    expect(band_links.map(&:text)).to eq(%w[Agenda Serviços Horários Clientes])
    services_tab = document.at_css("[data-owner-band] nav a[href='/owner/services']")
    expect(services_tab["aria-current"]).to eq("page")
    expect(services_tab["class"]).to eq("#{Components::Owner::Header::TAB_CLASS} #{Components::Owner::Header::TAB_CURRENT_CLASS}")
    pill = document.at_css("[data-owner-band] a[href='/owner/settings']")
    expect(pill.text).to include(Components::Owner::Header::SETTINGS_LABEL)
  end

  it "marks the settings pill with the panel mark" do
    html = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :settings))

    document = Nokogiri::HTML5.fragment(html)
    pill = document.at_css("[data-owner-band] a[href='/owner/settings']")

    expect(pill["aria-current"]).to eq("page")
    expect(pill["class"]).to eq("#{Components::Owner::Header::PILL_CLASS} #{Components::Owner::Header::PILL_CURRENT_CLASS}")
  end

  it "marks the header element so it can be measured" do
    html = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :services))

    document = Nokogiri::HTML5.fragment(html)
    expect(document.at_css("header[data-owner-header]")).to be_present
  end

  it "marks nothing when the section is not in the band" do
    html = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :none))

    document = Nokogiri::HTML5.fragment(html)
    expect(document.css("[data-owner-band] a[aria-current='page']")).to be_empty
  end

  it "keeps serviços and horários out of the phone menu" do
    html = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :clients))

    document = Nokogiri::HTML5.fragment(html)
    menu_links = document.css("details a")
    expect(menu_links.map { |link| link["href"] }).to contain_exactly("/owner/appointments", "/owner/clients", "/owner/settings")
  end

  it "offers Minha agenda as the first item of the phone menu, with the calendar icon" do
    html = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :clients))

    document = Nokogiri::HTML5.fragment(html)
    first_item = document.at_css("details a")
    expect(first_item.text).to eq(Components::Owner::Header::AGENDA_MENU_LABEL)
    expect(first_item["href"]).to eq("/owner/appointments")
    expect(first_item.at_css("[data-icon='calendar']")).to be_present
  end

  it "marks Minha agenda current when the agenda screen is open" do
    html = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :agenda))

    document = Nokogiri::HTML5.fragment(html)
    agenda_item = document.at_css("details a[href='/owner/appointments']")
    expect(agenda_item["aria-current"]).to eq("page")
  end

  it "points the desktop and mobile identity at the panel and marks both current there" do
    html = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :panel))

    document = Nokogiri::HTML5.fragment(html)
    identity_links = document.css("a[href='/owner/panel']")

    expect(identity_links.size).to eq(2)
    expect(identity_links.map { |link| link["aria-current"] }).to all(eq("page"))
  end

  it "leaves the identity resting and marks the agenda tab current when viewing the agenda" do
    html = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :agenda))

    document = Nokogiri::HTML5.fragment(html)
    identity_links = document.css("a[href='/owner/panel']")
    agenda_tab = document.at_css("[data-owner-band] nav a[href='/owner/appointments']")

    expect(identity_links.map { |link| link["aria-current"] }).to all(be_nil)
    expect(agenda_tab["aria-current"]).to eq("page")
  end

  it "wraps the band identity in the soft brand chip only on the panel" do
    on_panel = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :panel))
    on_agenda = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :agenda))

    identities = [ on_panel, on_agenda ].map { |html| Nokogiri::HTML5.fragment(html).at_css("[data-owner-band] > a")["class"] }

    expect(identities.first).to include(Components::Owner::Header::IDENTITY_CURRENT_CLASS)
    expect(identities.last).not_to include("bg-(--theme-accent-soft)")
  end

  it "carries the theme toggle in the band" do
    html = render_phlex(described_class.new(tenant: tenant, branding: branding, current_section: :services))

    document = Nokogiri::HTML5.fragment(html)
    expect(document.at_css("[data-owner-band] [data-action='theme#toggle']")).to be_present
  end
end
