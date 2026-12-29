class Owner::LoginsController < ApplicationController
  include Owner::SessionStart
  include Owner::CurrentOwner

  REFUSED = "Este link expirou. Entre com seu e-mail e senha ou peça um novo link.".freeze

  def show
    return redirect_to(owner_panel_path) if current_owner

    user = User.find_by_login_link_token(params[:token])

    if user&.owner? && user.tenant_id == ActsAsTenant.current_tenant&.id
      start_owner_session(user)
    else
      redirect_to new_owner_session_path(email: params[:email]), alert: REFUSED
    end
  end
end
