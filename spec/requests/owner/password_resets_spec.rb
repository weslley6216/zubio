require "rails_helper"

RSpec.describe "Owner password reset", type: :request do
  let(:tenant) { create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }
  let(:owner) { create(:user, tenant: tenant, email: "ze@example.com", password: "s3cr3t123", role: "owner") }

  before { host! "#{tenant.subdomain}.zubio.com.br" }

  describe "GET /owner/password_reset/new" do
    it "installs as the Agenda app, not as the client app" do
      get new_owner_password_reset_path

      expect(Nokogiri::HTML5(response.body).at_css('link[rel="manifest"]')["href"]).to eq(owner_pwa_manifest_path)
    end

    it "renders the email form on the establishment host" do
      get new_owner_password_reset_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(%(type="email"))
      expect(response.body).to include("Recuperar senha")
    end

    it "asks only for the email, never for a password" do
      get new_owner_password_reset_path

      expect(response.body).not_to include(%(type="password"))
    end

    it "renders the brand emblem, the back link and the request copy" do
      get new_owner_password_reset_path

      expect(response.body).to include("data-brand-initial")
      expect(response.body).to include("Recuperar senha")
      expect(response.body).to include("Informe o e-mail da sua conta.")
      expect(response.body).to include(%(href="#{new_owner_session_path}"))
      expect(response.body).to include("Voltar para entrar")
    end
  end

  describe "POST /owner/password_reset" do
    it "enqueues the reset email for a known owner's address" do
      owner

      expect { post owner_password_reset_path, params: { email: "ze@example.com" } }
        .to have_enqueued_mail(OwnerMailer, :password_reset).with(tenant.id, owner.id)
    end

    it "enqueues the reset email when the address arrives in another case" do
      owner

      expect { post owner_password_reset_path, params: { email: "ZE@example.com" } }
        .to have_enqueued_mail(OwnerMailer, :password_reset)
    end

    it "redirects a known address to the confirmation screen" do
      owner

      post owner_password_reset_path, params: { email: "ze@example.com" }

      expect(response).to redirect_to(sent_owner_password_reset_path)
    end

    it "shows a known address the confirmation with the email echoed" do
      owner

      post owner_password_reset_path, params: { email: "ze@example.com" }
      follow_redirect!

      expect(response.body).to include(Views::Owner::PasswordResets::Sent::CONFIRMATION)
      expect(response.body).to include("ze@example.com")
    end

    it "enqueues nothing for an unknown address" do
      expect { post owner_password_reset_path, params: { email: "ninguem@example.com" } }
        .not_to have_enqueued_mail(OwnerMailer, :password_reset)
    end

    it "redirects an unknown address to the confirmation screen" do
      post owner_password_reset_path, params: { email: "ninguem@example.com" }

      expect(response).to redirect_to(sent_owner_password_reset_path)
    end

    it "shows an unknown address the same confirmation, echoing the typed email" do
      post owner_password_reset_path, params: { email: "ninguem@example.com" }
      follow_redirect!

      expect(response.body).to include(Views::Owner::PasswordResets::Sent::CONFIRMATION)
      expect(response.body).to include("ninguem@example.com")
    end

    it "enqueues nothing for a blank email" do
      expect { post owner_password_reset_path, params: { email: "" } }
        .not_to have_enqueued_mail(OwnerMailer, :password_reset)
    end

    it "enqueues nothing for a user of the establishment who is not an owner" do
      create(:user, tenant: tenant, email: "barbeiro@example.com", role: "professional")

      expect { post owner_password_reset_path, params: { email: "barbeiro@example.com" } }
        .not_to have_enqueued_mail(OwnerMailer, :password_reset)
    end

    it "sends the email only to the owner of the establishment in the host" do
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:user, tenant: aurora, email: "ana@example.com", role: "owner")

      expect { post owner_password_reset_path, params: { email: "ana@example.com" } }
        .not_to have_enqueued_mail(OwnerMailer, :password_reset)
    end

    it "blocks further attempts after the rate limit is exceeded" do
      5.times { post owner_password_reset_path, params: { email: "ninguem@example.com" } }

      post owner_password_reset_path, params: { email: "ninguem@example.com" }
      follow_redirect!

      expect(response.body).to include("Muitas tentativas. Tente novamente mais tarde.")
    end
  end

  describe "GET /owner/password_reset/sent" do
    it "installs as the Agenda app, not as the client app" do
      post owner_password_reset_path, params: { email: "ze@example.com" }
      follow_redirect!

      expect(Nokogiri::HTML5(response.body).at_css('link[rel="manifest"]')["href"]).to eq(owner_pwa_manifest_path)
    end

    it "shows the confirmation copy, the validity notice, the resend button and the typed email" do
      post owner_password_reset_path, params: { email: "ze@example.com" }
      follow_redirect!

      expect(response.body).to include("Confira seu e-mail")
      expect(response.body).to include(Views::Owner::PasswordResets::Sent::CONFIRMATION)
      expect(response.body).to include("ze@example.com")
      expect(response.body).to include("O link vale por 2 horas")
      expect(response.body).to include("Enviar de novo")
    end

    it "sends a direct visit without a pending email back to the request form" do
      get sent_owner_password_reset_path

      expect(response).to redirect_to(new_owner_password_reset_path)
    end
  end

  describe "GET /owner/password_reset/edit" do
    it "installs as the Agenda app, not as the client app" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }

      get edit_owner_password_reset_path(token: token)

      expect(Nokogiri::HTML5(response.body).at_css('link[rel="manifest"]')["href"]).to eq(owner_pwa_manifest_path)
    end

    it "opens the new password form from the emailed link" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }

      get edit_owner_password_reset_path(token: token)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(%(type="password"))
      expect(response.body).to include("Escolher nova senha")
    end

    it "carries the token into the form that sets the new password" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }

      get edit_owner_password_reset_path(token: token)

      expect(response.body).to include(%(value="#{token}"))
    end

    it "asks for the new password only once" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }

      get edit_owner_password_reset_path(token: token)

      expect(response.body.scan(%(type="password")).size).to eq(1)
    end

    it "sends a link already used back to the login form" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
      patch owner_password_reset_path, params: { token: token, password: "an0th3rpass" }

      get edit_owner_password_reset_path(token: token)

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "warns on the login form that the link expired" do
      get edit_owner_password_reset_path(token: "not-a-real-token")
      follow_redirect!

      expect(response.body).to include(Owner::PasswordResetsController::REFUSED)
    end

    it "sends an expired link back to the login form" do
      token = ActsAsTenant.with_tenant(tenant) { travel_to(3.hours.ago) { owner.issue_password_reset_token! } }

      get edit_owner_password_reset_path(token: token)

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "sends the link of an earlier request back to the login form once a newer one was sent" do
      first_token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
      perform_enqueued_jobs { post owner_password_reset_path, params: { email: "ze@example.com" } }

      get edit_owner_password_reset_path(token: first_token)

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "sends a malformed token back to the login form" do
      get edit_owner_password_reset_path(token: "not-a-real-token")

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "sends a missing token back to the login form" do
      get edit_owner_password_reset_path

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "sends a token that arrives as a list back to the login form" do
      get edit_owner_password_reset_path, params: { token: [ "not-a-real-token" ] }

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "refuses a token minted for a user who is not an owner" do
      professional = create(:user, tenant: tenant, role: "professional")
      token = ActsAsTenant.with_tenant(tenant) { professional.issue_password_reset_token! }

      get edit_owner_password_reset_path(token: token)

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "refuses a token minted for the owner of another establishment" do
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      aurora_owner = create(:user, tenant: aurora, role: "owner")
      token = ActsAsTenant.with_tenant(aurora) { aurora_owner.issue_password_reset_token! }

      get edit_owner_password_reset_path(token: token)

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "shows the minimum-length hint, the reveal control, the auto sign-in note and the establishment name" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }

      get edit_owner_password_reset_path(token: token)

      expect(response.body).to include("Mínimo de 8 caracteres")
      expect(response.body).to include("Mostrar")
      expect(response.body).to include("Ao salvar, você já entra no painel.")
      expect(response.body).to include(tenant.name)
    end
  end

  describe "PATCH /owner/password_reset" do
    it "opens the owner session and lands on the panel" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }

      patch owner_password_reset_path, params: { token: token, password: "an0th3rpass" }

      expect(response).to redirect_to(owner_panel_path)
    end

    it "reaches the panel without asking for the password again" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
      patch owner_password_reset_path, params: { token: token, password: "an0th3rpass" }

      follow_redirect!

      expect(response).to have_http_status(:ok)
    end

    it "lets the onboarding gate send an owner still onboarding to setup" do
      onboarding_tenant = create(:tenant, :onboarding, subdomain: "salon-c")
      onboarding_owner = create(:user, tenant: onboarding_tenant, role: "owner")
      token = ActsAsTenant.with_tenant(onboarding_tenant) { onboarding_owner.issue_password_reset_token! }
      host! "#{onboarding_tenant.subdomain}.zubio.com.br"
      patch owner_password_reset_path, params: { token: token, password: "an0th3rpass" }

      follow_redirect!

      expect(response).to redirect_to(owner_onboarding_path)
    end

    it "lets the owner sign in with the new password" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
      patch owner_password_reset_path, params: { token: token, password: "an0th3rpass" }

      post owner_session_path, params: { email: "ze@example.com", password: "an0th3rpass" }

      expect(response).to redirect_to(owner_panel_path)
    end

    it "refuses the previous password after the change" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
      patch owner_password_reset_path, params: { token: token, password: "an0th3rpass" }

      post owner_session_path, params: { email: "ze@example.com", password: "s3cr3t123" }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "logs out the other devices of the owner once the password changes" do
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }
      other_device_cookie = cookies[:session_id]
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
      patch owner_password_reset_path, params: { token: token, password: "an0th3rpass" }
      cookies[:session_id] = other_device_cookie

      get owner_appointments_path

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "keeps the other devices of the owner logged in when the new password is refused" do
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
      patch owner_password_reset_path, params: { token: token, password: "short" }

      get owner_appointments_path

      expect(response).not_to redirect_to(new_owner_session_path)
    end

    it "keeps the owner on the form with the error next to the field when the password is too short" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }

      patch owner_password_reset_path, params: { token: token, password: "short" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Crie uma senha com pelo menos 8 caracteres.")
      expect(response.body).to include(%(value="#{token}"))
    end

    it "keeps the previous password when the new one is too short" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
      patch owner_password_reset_path, params: { token: token, password: "short" }

      post owner_session_path, params: { email: "ze@example.com", password: "s3cr3t123" }

      expect(response).to redirect_to(owner_panel_path)
    end

    it "keeps the link usable after a password that is too short" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }
      patch owner_password_reset_path, params: { token: token, password: "short" }

      patch owner_password_reset_path, params: { token: token, password: "an0th3rpass" }

      expect(response).to redirect_to(owner_panel_path)
    end

    it "refuses a blank password without opening a session" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }

      patch owner_password_reset_path, params: { token: token, password: "" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(session[:user_id]).to be_nil
    end

    it "refuses a password that arrives as a list without opening a session" do
      token = ActsAsTenant.with_tenant(tenant) { owner.issue_password_reset_token! }

      patch owner_password_reset_path, params: { token: token, password: [ "an0th3rpass" ] }

      expect(response).to have_http_status(:unprocessable_content)
      expect(session[:user_id]).to be_nil
    end

    it "sends an expired link back to the login form and keeps the previous password" do
      token = ActsAsTenant.with_tenant(tenant) { travel_to(3.hours.ago) { owner.issue_password_reset_token! } }
      patch owner_password_reset_path, params: { token: token, password: "an0th3rpass" }

      expect(response).to redirect_to(new_owner_session_path)
      expect(ActsAsTenant.with_tenant(tenant) { owner.reload.authenticate("s3cr3t123") }).to eq(owner)
    end

    it "does not open a session in another establishment with its owner's token" do
      aurora = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      aurora_owner = create(:user, tenant: aurora, password: "s3cr3t123", role: "owner")
      token = ActsAsTenant.with_tenant(aurora) { aurora_owner.issue_password_reset_token! }

      patch owner_password_reset_path, params: { token: token, password: "an0th3rpass" }

      expect(response).to redirect_to(new_owner_session_path)
      expect(ActsAsTenant.with_tenant(aurora) { aurora_owner.reload.authenticate("s3cr3t123") }).to eq(aurora_owner)
    end
  end
end
