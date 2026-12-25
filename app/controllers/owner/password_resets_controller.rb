class Owner::PasswordResetsController < ApplicationController
  include Owner::SessionStart

  REFUSED = "Este link expirou. Entre com seu e-mail e senha ou peça um novo link.".freeze

  rate_limit to: 5, within: 1.hour, only: :create, name: "password_reset",
    with: -> { redirect_to new_owner_password_reset_path, alert: "Muitas tentativas. Tente novamente mais tarde." }

  def new
    render Views::Owner::PasswordResets::New.new(tenant: ActsAsTenant.current_tenant, branding: current_branding)
  end

  def create
    email = params[:email].to_s
    owner = User.owner.find_by(email: email)
    OwnerMailer.password_reset(owner.tenant_id, owner.id, owner.issue_password_reset_token!).deliver_later if owner

    redirect_to sent_owner_password_reset_path, flash: { email: email }
  end

  def sent
    return redirect_to(new_owner_password_reset_path) unless flash.key?(:email)

    render Views::Owner::PasswordResets::Sent.new(tenant: ActsAsTenant.current_tenant, branding: current_branding, email: flash[:email])
  end

  def edit
    owner = owner_from_token
    return redirect_to(new_owner_session_path, alert: REFUSED) unless owner

    render Views::Owner::PasswordResets::Edit.new(tenant: ActsAsTenant.current_tenant, branding: current_branding, user: owner, token: reset_params[:token])
  end

  def update
    owner = owner_from_token
    return redirect_to(new_owner_session_path, alert: REFUSED) unless owner

    if owner.reset_password(reset_params[:password].to_s)
      start_owner_session(owner)
    else
      render Views::Owner::PasswordResets::Edit.new(tenant: ActsAsTenant.current_tenant, branding: current_branding, user: owner, token: reset_params[:token]),
        status: :unprocessable_content
    end
  end

  private

  def owner_from_token
    user = User.find_by_password_reset_token(reset_params[:token].to_s)
    user if user&.owner? && user.tenant_id == ActsAsTenant.current_tenant&.id
  end

  def reset_params = params.permit(:token, :password)
end
