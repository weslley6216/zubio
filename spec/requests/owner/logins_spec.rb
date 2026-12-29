require "rails_helper"

RSpec.describe "Owner login link", type: :request do
  let(:tenant) { create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }
  let(:owner) { create(:user, tenant: tenant, email: "ze@example.com", password: "s3cr3t123", role: "owner") }

  before { host! "#{tenant.subdomain}.zubio.com.br" }

  describe "GET /owner/login" do
    it "opens the owner session and lands on the panel" do
      get owner_login_path(token: owner.login_link_token)

      expect(response).to redirect_to(owner_panel_path)
    end

    it "reaches the panel without asking for the password again" do
      get owner_login_path(token: owner.login_link_token)

      follow_redirect!

      expect(response).to have_http_status(:ok)
    end

    it "keeps the current session instead of opening a new one" do
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }

      get owner_login_path(token: owner.login_link_token)

      expect(response).to redirect_to(owner_panel_path)
      expect(ActsAsTenant.with_tenant(tenant) { owner.sessions.count }).to eq(1)
    end

    it "sends an owner still onboarding to the panel, where the gate resumes setup" do
      onboarding_tenant = create(:tenant, :onboarding, subdomain: "salon-c")
      onboarding_owner = create(:user, tenant: onboarding_tenant, role: "owner")
      host! "#{onboarding_tenant.subdomain}.zubio.com.br"

      get owner_login_path(token: onboarding_owner.login_link_token)

      expect(response).to redirect_to(owner_panel_path)

      follow_redirect!

      expect(response).to redirect_to(owner_onboarding_path)
    end

    it "accepts a cross-site navigation from a webmail" do
      get owner_login_path(token: owner.login_link_token), headers: { "Sec-Fetch-Site" => "cross-site" }

      expect(response).to redirect_to(owner_panel_path)
    end

    it "accepts the same link a second time within the window" do
      token = owner.login_link_token
      get owner_login_path(token: token)

      cookies.delete(:session_id)
      get owner_login_path(token: token)

      expect(response).to redirect_to(owner_panel_path)
    end

    it "sends an expired link to the login with the email prefilled, opening no session" do
      token = travel_to(31.minutes.ago) { owner.login_link_token }

      get owner_login_path(token: token, email: owner.email)

      expect(response).to redirect_to(new_owner_session_path(email: owner.email))
      expect(ActsAsTenant.with_tenant(tenant) { owner.sessions.count }).to eq(0)
    end

    it "explains on the login form that the link expired" do
      token = travel_to(31.minutes.ago) { owner.login_link_token }

      get owner_login_path(token: token, email: owner.email)
      follow_redirect!

      expect(response.body).to include(Owner::LoginsController::REFUSED)
      expect(response.body).to include(%(value="ze@example.com"))
    end

    it "keeps the session for an expired link when already signed in" do
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }
      token = travel_to(31.minutes.ago) { owner.login_link_token }

      get owner_login_path(token: token)

      expect(response).to redirect_to(owner_panel_path)
      expect(ActsAsTenant.with_tenant(tenant) { owner.sessions.count }).to eq(1)
    end

    it "stops opening a session once the password changes" do
      token = owner.login_link_token
      ActsAsTenant.with_tenant(tenant) { owner.update!(password: "an0th3rpass", password_confirmation: "an0th3rpass") }

      get owner_login_path(token: token)

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "opens the session of the establishment whose link was tapped, not the other one the address owns" do
      create(:user, tenant: create(:tenant, subdomain: "estudio-aurora"), email: owner.email, role: "owner")

      get owner_login_path(token: owner.login_link_token)

      expect(response).to redirect_to(owner_panel_path)
      expect(ActsAsTenant.with_tenant(tenant) { owner.sessions.count }).to eq(1)
    end

    it "does not open a session with a token from another establishment" do
      other = create(:user, tenant: create(:tenant, subdomain: "salon-b"), role: "owner")

      get owner_login_path(token: other.login_link_token)

      expect(response).to redirect_to(new_owner_session_path)
      expect(ActsAsTenant.with_tenant(other.tenant) { other.sessions.count }).to eq(0)
    end

    it "accepts a token minted for the owner of the tenant in the host" do
      create(:user, tenant: create(:tenant, subdomain: "salon-b"), role: "owner")

      get owner_login_path(token: owner.login_link_token)

      expect(response).to redirect_to(owner_panel_path)
    end

    it "keeps the token out of the request log" do
      get owner_login_path(token: "a-secret-login-token")

      expect(request.filtered_path).not_to include("a-secret-login-token")
      expect(request.filtered_path).to include("[FILTERED]")
    end

    it "sends a token that arrives as a list back to the login form" do
      get owner_login_path, params: { token: [ owner.login_link_token ] }

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "drops an email that arrives as a list from the login prefill" do
      get owner_login_path, params: { token: "not-a-real-token", email: { a: "ze@example.com" } }

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "sends a malformed token back to the login form" do
      get owner_login_path(token: "not-a-real-token")

      expect(response).to redirect_to(new_owner_session_path)
    end
  end
end
