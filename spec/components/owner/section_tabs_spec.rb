require "rails_helper"

RSpec.describe Components::Owner::SectionTabs, type: :component do
  it "lists the four tabs with the board labels and destinations" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current_section: :services)))

    routes = Rails.application.routes.url_helpers
    links = document.css("a")
    expect(links.map(&:text)).to eq([ "Painel", "Serviços", "Horários", "Marca" ])
    expect(links.map { |link| link["href"] }).to eq([ routes.owner_panel_path, routes.owner_services_path, routes.edit_owner_working_hours_path, routes.owner_settings_path ])
  end

  it "marks the current section tab with the brand color and the underline" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current_section: :services)))

    panel_tab, services_tab, working_hours_tab, brand_tab = document.css("a")
    expect(services_tab["aria-current"]).to eq("page")
    expect(services_tab["class"].split).to include("text-(--theme-accent-ink)", "border-b-2", "border-(--theme-accent)", "font-extrabold")
    expect([ panel_tab, working_hours_tab, brand_tab ].map { |tab| tab["aria-current"] }).to all(be_nil)
    expect([ panel_tab, working_hours_tab, brand_tab ].map { |tab| tab["class"].split }).to all(include("text-ink-muted"))
  end

  it "marks Horários current when the working hours screen is open" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current_section: :working_hours)))

    panel_tab, services_tab, working_hours_tab, brand_tab = document.css("a")
    expect(working_hours_tab["aria-current"]).to eq("page")
    expect([ panel_tab, services_tab, brand_tab ].map { |tab| tab["aria-current"] }).to all(be_nil)
  end

  it "marks Painel current and leaves the other tabs resting when the panel is open" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current_section: :panel)))

    panel_tab, services_tab, working_hours_tab, brand_tab = document.css("a")
    expect(panel_tab["aria-current"]).to eq("page")
    expect([ services_tab, working_hours_tab, brand_tab ].map { |tab| tab["aria-current"] }).to all(be_nil)
  end

  it "gives the first, current and resting tabs the side paddings of the board" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current_section: :services)))

    paddings = document.css("a").map { |tab| tab["class"].split.grep(/\Apx-/) }
    expect(paddings).to eq([ %w[px-1], %w[px-3], %w[px-2], %w[px-2] ])
  end

  it "dresses the mobile bar with the surface background, the border and hides on desktop" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current_section: :services)))

    wrapper = document.at_css("[data-section-tabs]")
    expect(wrapper["class"].split).to include("lg:hidden", "bg-surface", "border-b", "border-line", "px-5")
  end
end
