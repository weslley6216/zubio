require "rails_helper"

RSpec.describe "Owner session", type: :request do
  let(:tenant) { create(:tenant, subdomain: "joes-barbershop") }

  before { host! "#{tenant.subdomain}.zubio.com.br" }

  describe "GET /owner/session/new" do
    it "installs as the Agenda app, not as the client app" do
      get new_owner_session_path

      expect(Nokogiri::HTML5(response.body).at_css('link[rel="manifest"]')["href"]).to eq(owner_pwa_manifest_path)
    end

    it "renders the login form" do
      get new_owner_session_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Entrar")
    end

    it "prefills the email that arrived from the login link" do
      get new_owner_session_path(email: "ze@example.com")

      expect(response.body).to include(%(value="ze@example.com"))
    end

    it "links to the password reset form" do
      get new_owner_session_path

      expect(response.body).to include(%(href="#{new_owner_password_reset_path}"))
      expect(response.body).to include("Esqueci minha senha")
    end

    it "renders the alert message outlined in the danger color after an invalid login attempt" do
      create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")

      post owner_session_path, params: { email: "owner@example.com", password: "wrong" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("E-mail ou senha inválidos.")
      expect(response.body).to include(%(class="#{Components::Alert::VARIANTS.dig(:card, :frame)} border-danger"))
      expect(response.body).to include("text-danger")
    end

    it "renders the refused-login alert above the brand emblem, inside the content column" do
      create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")

      post owner_session_path, params: { email: "owner@example.com", password: "wrong" }

      document = Nokogiri::HTML5(response.body)
      alert = document.at_xpath("//*[@data-alert]")
      expect(alert.ancestors.map { |node| node["class"] }).to include(Components::Owner::AuthFrame::CONTENT_CLASS)
      expect(document.at_xpath("//*[@data-alert]/following::*[@data-brand-initial]")).to be_present
    end

    it "renders no platform chrome on the tenant's own host" do
      branding = create(:branding, tenant: tenant, accent_hex: "#4F46E5")

      get new_owner_session_path

      expect(response.body).to include(%(href="/branding.css?v=#{branding.stylesheet_digest}"))
      expect(response.body).not_to include(%(aria-label="Trocar o tema"))
    end

    it "renders the brand of the tenant in the host and nothing of another tenant" do
      other_tenant = create(:tenant, subdomain: "salon-b", name: "Barbearia do Zé")
      branding = create(:branding, tenant: tenant, accent_hex: "#4F46E5")
      other_branding = create(:branding, tenant: other_tenant, accent_hex: "#DC2626")

      get new_owner_session_path

      expect(response.body).to include(branding.stylesheet_digest)
      expect(response.body).to include(tenant.name)
      expect(response.body).not_to include(other_branding.stylesheet_digest)
      expect(response.body).not_to include("Barbearia do Zé")
    end

    it "renders the brand mark, the panel title and the establishment name" do
      mary = create(:tenant, name: "Mary Sombracelhas", subdomain: "mary-sombracelhas")
      create(:branding, tenant: mary, accent_hex: "#8E4B6B")
      host! "mary-sombracelhas.zubio.com.br"

      get new_owner_session_path

      expect(response.body).to include("data-brand-initial")
      expect(response.body).to include(">M<")
      expect(response.body).to include("Entrar no painel")
      expect(response.body).to include("Mary Sombracelhas")
    end

    it "shows the logo in place of the initial when a logo is attached" do
      create(:branding, :with_logo, tenant: tenant)

      get new_owner_session_path

      expect(response.body).to include("<img")
      expect(response.body).not_to include("data-brand-initial")
    end

    it "keeps the password masked and the reveal button hidden without JavaScript" do
      get new_owner_session_path

      document = Nokogiri::HTML5(response.body)
      password_field = document.at_css("input[type='password']")
      toggle_button = document.at_css("button[data-password-visibility-target='toggle']")

      expect(password_field).not_to be_nil
      expect(toggle_button.has_attribute?("hidden")).to be(true)
    end

    it "links out to the platform login form for someone on the wrong establishment" do
      get new_owner_session_path

      document = Nokogiri::HTML5(response.body)
      link = document.at_css("a[href='#{new_login_link_url(host: Tenant::PLATFORM_HOST)}']")

      expect(response.body).to include("Não é este estabelecimento?")
      expect(link.text).to eq("zubio.com.br")
    end
  end

  describe "POST /owner/session" do
    it "creates a Session row for the owner on a correct login" do
      owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")

      expect { post owner_session_path, params: { email: owner.email, password: "s3cr3t123" } }
        .to change { ActsAsTenant.with_tenant(tenant) { owner.sessions.count } }.by(1)

      expect(response).to redirect_to(owner_panel_path)
    end

    it "sets a permanent, httponly, lax session cookie" do
      create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")

      post owner_session_path, params: { email: "owner@example.com", password: "s3cr3t123" }

      set_cookie = response.headers["Set-Cookie"].to_s
      expect(set_cookie).to match(/session_id=/)
      expect(set_cookie.downcase).to include("httponly")
      expect(set_cookie.downcase).to include("samesite=lax")
      expect(set_cookie).to match(/expires=/i)
    end

    it "does not create a session with an incorrect password" do
      create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")

      expect { post owner_session_path, params: { email: "owner@example.com", password: "wrong" } }
        .not_to change { ActsAsTenant.without_tenant { Session.count } }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "does not authenticate credentials belonging to another tenant" do
      other_tenant = create(:tenant, subdomain: "other-salon")
      create(:user, tenant: other_tenant, email: "owner@example.com", password: "s3cr3t123")

      expect { post owner_session_path, params: { email: "owner@example.com", password: "s3cr3t123" } }
        .not_to change { ActsAsTenant.without_tenant { Session.count } }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "re-renders the login form with the typed email kept and the password cleared after a wrong password" do
      create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")

      post owner_session_path, params: { email: "owner@example.com", password: "wrong" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("E-mail ou senha inválidos.")
      expect(response.body).to include(%(value="owner@example.com"))
      expect(response.body).not_to include(%(value="wrong"))
    end

    it "does not leak another tenant's data when the same email fails on this host" do
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      branding = create(:branding, tenant: tenant, accent_hex: "#4F46E5")
      other_branding = create(:branding, tenant: other_tenant, accent_hex: "#DC2626")
      create(:user, tenant: other_tenant, email: "owner@example.com", password: "s3cr3t123")
      create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")

      post owner_session_path, params: { email: "owner@example.com", password: "wrong" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(branding.stylesheet_digest)
      expect(response.body).not_to include(other_branding.stylesheet_digest)
    end

    it "blocks further attempts after the rate limit is exceeded" do
      create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")

      10.times { post owner_session_path, params: { email: "owner@example.com", password: "wrong" } }
      post owner_session_path, params: { email: "owner@example.com", password: "wrong" }

      expect(response).to redirect_to(new_owner_session_path)
      expect(flash[:alert]).to eq("Muitas tentativas. Tente de novo em alguns minutos.")
    end
  end

  describe "resuming a session" do
    it "stays logged in on a later request with the same cookie" do
      owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }

      get owner_appointments_path

      expect(response).not_to redirect_to(new_owner_session_path)
    end

    it "does not authenticate a session cookie from another establishment" do
      other_tenant = create(:tenant, subdomain: "other-salon")
      owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }
      stale_cookie = cookies[:session_id]

      host! "#{other_tenant.subdomain}.zubio.com.br"
      cookies[:session_id] = stale_cookie

      get owner_appointments_path

      expect(response).to redirect_to(new_owner_session_path)
    end
  end

  describe "DELETE /owner/session" do
    it "ends the session and requires login again for a protected route" do
      owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }

      delete owner_session_path
      get owner_appointments_path

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "destroys the Session row of the device that logged out" do
      owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }

      delete owner_session_path

      expect(ActsAsTenant.with_tenant(tenant) { owner.sessions.count }).to eq(0)
    end

    it "refuses the cookie of the device that logged out, server-side" do
      owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }
      stale_cookie = cookies[:session_id]
      delete owner_session_path
      cookies[:session_id] = stale_cookie

      get owner_appointments_path

      expect(response).to redirect_to(new_owner_session_path)
    end

    it "keeps the Session row of the other device when only one of them logs out" do
      owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }

      delete owner_session_path

      expect(ActsAsTenant.with_tenant(tenant) { owner.sessions.count }).to eq(1)
    end

    it "leaves the other device logged in when only one of them logs out" do
      owner = create(:user, tenant: tenant, email: "owner@example.com", password: "s3cr3t123")
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }
      other_device_cookie = cookies[:session_id]
      post owner_session_path, params: { email: owner.email, password: "s3cr3t123" }
      delete owner_session_path
      cookies[:session_id] = other_device_cookie

      get owner_appointments_path

      expect(response).not_to redirect_to(new_owner_session_path)
    end
  end
end
