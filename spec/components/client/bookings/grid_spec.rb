require "rails_helper"

RSpec.describe Components::Client::Bookings::Grid, type: :component do
  it "renders the real grid under a frame-content marker" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant)
    slot = Time.zone.local(2026, 9, 8, 9, 0)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [ slot ], taken_slots: [], reason: :bookable, selected_slot: nil)) }
    fragment = Nokogiri::HTML5.fragment(html)

    expect(fragment.at_css("[data-frame-content] [data-slots]")).not_to be_nil
  end

  it "renders a hidden skeleton of eight slots with the resting tokens" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [], taken_slots: [], reason: :bookable, selected_slot: nil)) }
    fragment = Nokogiri::HTML5.fragment(html)

    skeleton = fragment.at_css("[data-skeleton][aria-hidden='true']")
    expect(skeleton).not_to be_nil
    expect(skeleton["class"]).to include("grid-rows-[repeat(auto-fill,46px)]")
    pieces = skeleton.css("> *")
    expect(pieces.size).to eq(8)
    pieces.each do |piece|
      expect(piece["class"]).to include("rounded-[10px]")
      expect(piece["class"]).to include("bg-line-strong")
      expect(piece["class"]).to include("motion-safe:animate-pulse")
    end
  end

  it "paints the selected slot with the accent and a ring fallback, free slots with the card chip" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant)
    slot = Time.zone.local(2026, 9, 8, 9, 0)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [ slot ], taken_slots: [], reason: :bookable, selected_slot: slot)) }

    expect(html).to include("(--theme-accent)")
    expect(html).to include("(--theme-card-chip)")
    expect(html).to include("(--theme-selected-ring,transparent)")
    expect(html).not_to include("bg-brand-600")
  end

  it "shows the no-slots reason card in theme" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [], taken_slots: [], reason: :fully_booked, selected_slot: nil)) }

    expect(html).to include("(--theme-card)")
    expect(html).to include(Components::Client::Bookings::Grid::FULLY_BOOKED_MESSAGE)
  end

  it "wires the revalidation reconcile on the frame" do
    travel_to Time.zone.local(2026, 9, 8, 7, 0)
    tenant = create(:tenant)
    slot = Time.zone.local(2026, 9, 8, 9, 0)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [ slot ], taken_slots: [], reason: :bookable, selected_slot: nil)) }
    fragment = Nokogiri::HTML5.fragment(html)

    expect(fragment.at_css("turbo-frame#booking-grid")["data-action"]).to eq("frame-cache:revalidated->slot-selector#reconcile")
  end

  it "usa a mensagem sobreposta para o dia de folga e mantém o default" do
    tenant = create(:tenant)
    override = described_class::REASON_MESSAGES.merge(day_off: "Esse dia está fechado.")

    off = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [], taken_slots: [], reason: :day_off, selected_slot: nil, reason_messages: override)) }
    closed = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [], taken_slots: [], reason: :no_working_day, selected_slot: nil, reason_messages: override)) }

    expect(off).to include("Esse dia está fechado.")
    expect(closed).to include(described_class::NO_SERVICE_MESSAGE)
  end

  it "mantém a mensagem padrão do dia de folga sem override" do
    tenant = create(:tenant)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [], taken_slots: [], reason: :day_off, selected_slot: nil)) }

    expect(html).to include(described_class::NO_SERVICE_MESSAGE)
  end

  it "draws a tab for each period naming its free count, when the day has more than one" do
    tenant = create(:tenant)
    morning = [ Time.zone.local(2026, 12, 16, 9, 0), Time.zone.local(2026, 12, 16, 9, 40), Time.zone.local(2026, 12, 16, 10, 20), Time.zone.local(2026, 12, 16, 11, 0) ]
    afternoon = (0...7).map { |index| Time.zone.local(2026, 12, 16, 12, 0) + index * 40.minutes }

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: morning + afternoon, taken_slots: [], reason: :bookable, selected_slot: nil)) }
    fragment = Nokogiri::HTML5.fragment(html)

    tabs = fragment.css("[data-period-tabs] [data-period-tab]")
    expect(tabs.map(&:text)).to eq([ "Manhã · 4", "Tarde · 7" ])
  end

  it "keeps the open period's section visible and hides the other" do
    tenant = create(:tenant)
    morning = Time.zone.local(2026, 12, 16, 9, 0)
    afternoon = Time.zone.local(2026, 12, 16, 14, 0)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [ morning, afternoon ], taken_slots: [], reason: :bookable, selected_slot: nil)) }
    fragment = Nokogiri::HTML5.fragment(html)

    expect(fragment.at_css("[data-period][data-period-key='morning']")).not_to have_attribute("hidden")
    expect(fragment.at_css("[data-period][data-period-key='afternoon']")).to have_attribute("hidden")
  end

  it "opens the period of the selected slot instead of the first one" do
    tenant = create(:tenant)
    morning = Time.zone.local(2026, 12, 16, 9, 0)
    afternoon = Time.zone.local(2026, 12, 16, 14, 0)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [ morning, afternoon ], taken_slots: [], reason: :bookable, selected_slot: afternoon)) }
    fragment = Nokogiri::HTML5.fragment(html)

    expect(fragment.at_css("[data-period][data-period-key='afternoon']")).not_to have_attribute("hidden")
    expect(fragment.at_css("[data-period][data-period-key='morning']")).to have_attribute("hidden")
  end

  it "draws no tabs bar when the day has a single period" do
    tenant = create(:tenant)
    slot = Time.zone.local(2026, 12, 16, 9, 0)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [ slot ], taken_slots: [], reason: :bookable, selected_slot: nil)) }
    fragment = Nokogiri::HTML5.fragment(html)

    expect(fragment.at_css("[data-period-tabs]")).to be_nil
  end

  it "drops a period with no free slot from the grid" do
    tenant = create(:tenant)
    morning_free = Time.zone.local(2026, 12, 16, 9, 0)
    evening_taken = Time.zone.local(2026, 12, 16, 19, 0)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [ morning_free ], taken_slots: [ evening_taken ], reason: :bookable, selected_slot: nil)) }
    fragment = Nokogiri::HTML5.fragment(html)

    expect(fragment.css("[data-period]").map { |node| node["data-period-key"] }).to eq([ "morning" ])
  end

  it "keeps a period that has at least one free slot, even with a taken slot in it" do
    tenant = create(:tenant)
    evening_free = Time.zone.local(2026, 12, 16, 19, 0)
    evening_taken = Time.zone.local(2026, 12, 16, 20, 0)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [ evening_free ], taken_slots: [ evening_taken ], reason: :bookable, selected_slot: nil)) }
    fragment = Nokogiri::HTML5.fragment(html)

    expect(fragment.css("[data-period]").map { |node| node["data-period-key"] }).to eq([ "evening" ])
  end

  it "flattens each period into the desktop grid and hides the tabs bar there" do
    tenant = create(:tenant)
    morning = Time.zone.local(2026, 12, 16, 9, 0)
    afternoon = Time.zone.local(2026, 12, 16, 14, 0)

    html = ActsAsTenant.with_tenant(tenant) { render_phlex(described_class.new(slots: [ morning, afternoon ], taken_slots: [], reason: :bookable, selected_slot: nil)) }
    fragment = Nokogiri::HTML5.fragment(html)

    expect(fragment.at_css("[data-period-tabs]")["class"]).to include("lg:hidden")
    fragment.css("[data-period]").each { |node| expect(node["class"]).to include("lg:contents") }
  end
end
