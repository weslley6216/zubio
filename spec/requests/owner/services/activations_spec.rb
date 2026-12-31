require "rails_helper"

RSpec.describe "Owner service activation", type: :request do
  let(:tenant) { create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora") }
  let(:owner) { create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123") }

  it "deactivates the service and redirects to the catalog" do
    service = create(:service, tenant: tenant)
    sign_in_owner(owner)

    delete owner_service_activation_path(service)

    expect(response).to redirect_to(owner_services_path)
    expect(ActsAsTenant.with_tenant(tenant) { service.reload }).not_to be_active
  end

  it "drops the deactivated service from the client's active catalog" do
    create(:branding, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Coloração completa")
    create(:service, tenant: tenant, name: "Corte feminino")
    sign_in_owner(owner)

    delete owner_service_activation_path(service)

    get root_path
    catalog = Nokogiri::HTML5(response.body).at_css("[data-catalog]").text
    expect(catalog).to include("Corte feminino")
    expect(catalog).not_to include("Coloração completa")
  end

  it "keeps the deactivated service listed and marked in the owner catalog" do
    create(:branding, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Coloração completa")
    sign_in_owner(owner)

    delete owner_service_activation_path(service)

    get owner_services_path
    catalog = Nokogiri::HTML5(response.body).at_css("[data-catalog]").text
    expect(catalog).to include("Coloração completa", Views::Owner::Services::Index::DISABLED_LABEL)
  end

  it "reactivates the service and returns it to the client's active catalog" do
    create(:branding, tenant: tenant)
    service = create(:service, tenant: tenant, name: "Coloração completa", active: false)
    sign_in_owner(owner)

    post owner_service_activation_path(service)

    expect(response).to redirect_to(owner_services_path)
    get root_path
    expect(Nokogiri::HTML5(response.body).at_css("[data-catalog]").text).to include("Coloração completa")
  end

  it "keeps an already inactive service inactive on a repeated deactivation" do
    service = create(:service, tenant: tenant, active: false)
    sign_in_owner(owner)

    delete owner_service_activation_path(service)

    expect(response).to redirect_to(owner_services_path)
    expect(ActsAsTenant.with_tenant(tenant) { service.reload }).not_to be_active
  end

  it "answers not found for another establishment's service and keeps it active" do
    ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    ze_service = create(:service, tenant: ze)
    sign_in_owner(owner)

    delete owner_service_activation_path(ze_service)

    expect(response).to have_http_status(:not_found)
    expect(ActsAsTenant.with_tenant(ze) { ze_service.reload }).to be_active
  end

  it "answers not found when reactivating another establishment's service and keeps it inactive" do
    ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
    ze_service = create(:service, tenant: ze, active: false)
    sign_in_owner(owner)

    post owner_service_activation_path(ze_service)

    expect(response).to have_http_status(:not_found)
    expect(ActsAsTenant.with_tenant(ze) { ze_service.reload }).not_to be_active
  end

  it "sends an anonymous visitor to the login and keeps the service active" do
    service = create(:service, tenant: tenant)
    host! "#{tenant.subdomain}.zubio.com.br"

    delete owner_service_activation_path(service)

    expect(response).to redirect_to(new_owner_session_path)
    expect(ActsAsTenant.with_tenant(tenant) { service.reload }).to be_active
  end
end
