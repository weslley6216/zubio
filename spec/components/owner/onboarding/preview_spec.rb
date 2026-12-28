require "rails_helper"

RSpec.describe Components::Owner::Onboarding::Preview, type: :component do
  let(:tenant) { build(:tenant, name: "Barbearia do Zé") }

  it "pinta o painel da pagina com a identidade e dois cartoes representativos" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant), live: true)))

    expect(document.at_css("[data-brand-name]").text).to eq(tenant.name)
    expect(document.css("span").map(&:text).count(described_class::PREVIEW_SERVICE_NAME)).to eq(2)
    expect(document.at_css("[data-preview-role='book']").text).to eq(described_class::PREVIEW_BOOK)
    expect(document.at_css("[data-color-swatch-target='preview']")).not_to be_nil
  end

  it "nao carrega o alvo de sincronizacao ao vivo quando e so representativa" do
    html = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, :with_background, tenant: tenant)))

    expect(html).not_to include("data-color-swatch-target")
  end
end
