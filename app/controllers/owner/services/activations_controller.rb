class Owner::Services::ActivationsController < Owner::BaseController
  def create
    Service.find(params[:service_id]).activate!
    redirect_to owner_services_path
  end

  def destroy
    Service.find(params[:service_id]).deactivate!
    redirect_to owner_services_path
  end
end
