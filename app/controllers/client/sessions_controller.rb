class Client::SessionsController < Client::BaseController
  def new
    render Views::Client::Sessions::New.new(tenant: ActsAsTenant.current_tenant, branding: current_branding)
  end

  def destroy
    reset_client_session
    redirect_to establishment_path
  end
end
