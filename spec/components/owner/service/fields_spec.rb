require "rails_helper"

RSpec.describe Components::Owner::Service::Fields, type: :component do
  it "drops the description and the long hints in the onboarding variant" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    html = described_class.new(service: service, onboarding: true).call

    expect(html).to include(described_class::NAME_LABEL)
    expect(html).not_to include(described_class::DESCRIPTION_LABEL)
    expect(html).not_to include("sob consulta")
  end

  it "brings name, duration and price in the catalog variant" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    html = described_class.new(service: service).call

    expect(html).to include(described_class::NAME_LABEL)
    expect(html).to include(described_class::DESCRIPTION_LABEL)
    expect(html).to include("sob consulta")
  end

  it "drops the name attribute and marks draft targets in the onboarding variant, so the client reads it instead of the form submitting it" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    html = described_class.new(service: service, onboarding: true).call

    expect(html).not_to include(%(name="service[name]"))
    expect(html).to include(%(data-onboarding-target="serviceName"))
    expect(html).to include(%(data-onboarding-target="serviceDuration"))
    expect(html).to include(%(data-onboarding-target="servicePrice"))
  end

  it "keeps the name attribute in the catalog variant" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    html = described_class.new(service: service).call

    expect(html).to include(%(name="service[name]"))
  end

  it "lays duration and price side by side in the onboarding variant, like the canvas card" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    document = Nokogiri::HTML5.fragment(described_class.new(service: service, onboarding: true).call)

    row = document.at_css(%([data-onboarding-target="serviceDuration"])).ancestors("[data-fields-row]").first
    expect(row).not_to be_nil
    expect(row.at_css(%([data-onboarding-target="servicePrice"]))).not_to be_nil
  end

  it "stacks duration and price in the catalog variant" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    document = Nokogiri::HTML5.fragment(described_class.new(service: service).call)

    expect(document.at_css("[data-fields-row]")).to be_nil
  end

  it "shows the short visible labels in the onboarding variant" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    document = Nokogiri::HTML5.fragment(described_class.new(service: service, onboarding: true).call)
    name_label = document.at_css(%(label[for="service_name"]))
    duration_label = document.at_css(%(label[for="service_duration_minutes"]))
    price_label = document.at_css(%(label[for="service_price"]))

    expect(name_label["class"]).not_to include("sr-only")
    expect(duration_label.text).to eq("Duração")
    expect(price_label.text).to eq("Preço")
  end

  it "keeps the min suffix and R$ prefix and drops the onboarding placeholders" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    document = Nokogiri::HTML5.fragment(described_class.new(service: service, onboarding: true).call)
    duration_input = document.at_css("#service_duration_minutes")
    price_input = document.at_css("#service_price")

    expect(document.text).to include("min")
    expect(document.text).to include("R$")
    expect(document.at_css("#service_name")["placeholder"]).to be_nil
    expect(duration_input["placeholder"]).to be_nil
    expect(price_input["placeholder"]).to be_nil
    expect(duration_input["type"]).to eq("text")
    expect(duration_input["inputmode"]).to eq("numeric")
    expect(duration_input["min"]).to be_nil
    expect(duration_input["max"]).to be_nil
    expect(duration_input["step"]).to be_nil
  end

  it "marks the service name autocomplete off in the onboarding variant" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    document = Nokogiri::HTML5.fragment(described_class.new(service: service, onboarding: true).call)

    expect(document.at_css("#service_name")["autocomplete"]).to eq("off")
  end

  it "renders a hidden duration error carrying the guidance message" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    document = Nokogiri::HTML5.fragment(described_class.new(service: service, onboarding: true).call)
    error = document.at_css(%([data-onboarding-target="serviceDurationError"]))

    expect(error["hidden"]).not_to be_nil
    expect(error.text).to eq(::Service::DURATION_GUIDANCE_MESSAGE)
  end

  it "sizes the onboarding fields to 48px with a 10px radius" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    document = Nokogiri::HTML5.fragment(described_class.new(service: service, onboarding: true).call)

    expect(document.at_css("#service_name")["class"]).to include("h-12")
    expect(document.at_css("#service_name")["class"]).to include("rounded-[10px]")
  end

  it "keeps visible labels and no placeholders in the catalog variant" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    document = Nokogiri::HTML5.fragment(described_class.new(service: service).call)
    name_label = document.at_css(%(label[for="service_name"]))

    expect(name_label["class"]).not_to include("sr-only")
    expect(document.at_css("#service_name")["placeholder"]).to be_nil
  end

  it "brings the show-price toggle checked by default in the catalog variant" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    html = described_class.new(service: service).call

    expect(html).to include(described_class::SHOW_PRICE_LABEL)
    expect(html).to include(%(name="service[show_price]"))
    expect(html).to include(%(type="checkbox" name="service[show_price]" value="1" checked))
  end

  it "leaves the toggle unchecked for a service whose price is hidden" do
    hidden = ActsAsTenant.with_tenant(Tenant.new) { Service.new(show_price: false) }

    html = described_class.new(service: hidden).call

    expect(html).to include(%(type="checkbox" name="service[show_price]" value="1"))
    expect(html).not_to include(%(value="1" checked))
  end

  it "drops the show-price toggle in the onboarding variant" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new }

    html = described_class.new(service: service, onboarding: true).call

    expect(html).to include(described_class::NAME_LABEL)
    expect(html).not_to include(described_class::SHOW_PRICE_LABEL)
    expect(html).not_to include(%(name="service[show_price]"))
  end

  it "points a refused description at its own error" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new(description: "a" * (Service::DESCRIPTION_MAX_LENGTH + 1)).tap(&:valid?) }

    document = Nokogiri::HTML5.fragment(described_class.new(service: service).call)

    field = document.at_css("#service_description")
    expect(field["aria-invalid"]).to eq("true")
    expect(document.at_css("##{field["aria-describedby"]}").text).to eq(Service::DESCRIPTION_TOO_LONG_MESSAGE)
  end

  it "never repeats an id when the onboarding variant carries refused fields" do
    service = ActsAsTenant.with_tenant(Tenant.new) { Service.new.tap(&:valid?) }

    document = Nokogiri::HTML5.fragment(described_class.new(service: service, onboarding: true).call)

    ids = document.css("[id]").map { |element| element["id"] }
    expect(ids).to include("service_name", "service_name_error")
    expect(ids).to eq(ids.uniq)
  end
end
