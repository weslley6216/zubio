require "rails_helper"

RSpec.describe Components::Owner::ServiceSelect, type: :component do
  it "lists each service with its duration and selects the current one" do
    tenant = create(:tenant)
    design = create(:service, tenant: tenant, name: "Design", duration_minutes: 45)
    touch_up = create(:service, tenant: tenant, name: "Touch-up", duration_minutes: 30)

    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(services: [ design, touch_up ], selected: touch_up)))

    expect(document.css("select[name='service_id'] option").map(&:text)).to eq([ "Design · 45 min", "Touch-up · 30 min" ])
    expect(document.css("option[selected]").map { |option| option["value"] }).to eq([ touch_up.id.to_s ])
  end
end
