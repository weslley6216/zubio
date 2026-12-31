require "rails_helper"

RSpec.describe "Owner service routing", type: :routing do
  it "does not route a service deletion" do
    expect(delete: "/owner/services/1").not_to be_routable
  end

  it "routes a service reactivation to the activations controller" do
    expect(post: "/owner/services/1/activation").to route_to("owner/services/activations#create", service_id: "1")
  end

  it "routes a service deactivation to the activations controller" do
    expect(delete: "/owner/services/1/activation").to route_to("owner/services/activations#destroy", service_id: "1")
  end
end
