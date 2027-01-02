require "rails_helper"

RSpec.describe Components::Owner::ScheduleTabs, type: :component do
  it "links to the week and the days off with the prancheta labels" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current: :week)))

    links = document.css("a")
    expect(links.map(&:text)).to eq([ "Minha semana", "Folgas e feriados", "Prévia" ])
    expect(links.first["href"]).to eq(Rails.application.routes.url_helpers.edit_owner_working_hours_path)
    expect(links[1]["href"]).to eq(Rails.application.routes.url_helpers.owner_schedule_exceptions_path)
    expect(links.last["href"]).to eq(Rails.application.routes.url_helpers.owner_availability_path)
  end

  it "marks the preview tab current when the preview is open" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current: :preview)))

    week_tab, exceptions_tab, preview_tab = document.css("a")
    expect(preview_tab["aria-current"]).to eq("page")
    expect(preview_tab["class"].split).to include("bg-(--theme-accent)", "text-(--theme-on-accent)")
    expect(week_tab["aria-current"]).to be_nil
    expect(exceptions_tab["aria-current"]).to be_nil
  end

  it "marks the week tab current when the week screen is open" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current: :week)))

    week_tab, exceptions_tab = document.css("a")
    expect(week_tab["aria-current"]).to eq("page")
    expect(week_tab["class"].split).to include("bg-(--theme-accent)", "text-(--theme-on-accent)")
    expect(exceptions_tab["aria-current"]).to be_nil
    expect(exceptions_tab["class"].split).to include("border", "text-ink-muted")
  end

  it "marks the days-off tab current when that screen is open" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current: :exceptions)))

    week_tab, exceptions_tab = document.css("a")
    expect(exceptions_tab["aria-current"]).to eq("page")
    expect(week_tab["aria-current"]).to be_nil
  end

  it "draws the bar variant as a full-width mobile strip with canvas resting pills" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(current: :exceptions, variant: :bar)))

    wrapper = document.at_css("[data-schedule-tabs='bar']")
    week_tab, exceptions_tab = wrapper.css("a")
    expect(wrapper["class"].split).to include("lg:hidden", "bg-surface", "border-b")
    expect(week_tab["class"].split).to include("bg-canvas")
    expect(week_tab["class"].split).not_to include("border")
    expect(exceptions_tab["class"].split).to include("bg-(--theme-accent)", "text-(--theme-on-accent)")
  end
end
