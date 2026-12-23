class Client::HandoffsController < Client::BaseController
  include NavigationRequest
  include Client::GoogleNonce

  def show
    return redirect_to(establishment_path) unless trusted_navigation?

    client = Client.find_by_handoff_token(params[:token])

    if client && client.tenant_id == ActsAsTenant.current_tenant&.id
      client.consume_handoff_token!
      start_client_session(client, destination: destination)
    else
      redirect_to establishment_path
    end
  end

  private

  def trusted_navigation? = navigation? || (document_request? && consume_google_nonce(params[:nonce]))

  def destination
    return client_my_appointments_path if params[:appointments].present?

    params[:service].present? ? new_client_service_booking_path(params[:service], starts_at: params[:starts_at]) : establishment_path
  end
end
