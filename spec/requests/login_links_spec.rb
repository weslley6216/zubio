require "rails_helper"

RSpec.describe "Login links", type: :request do
  before { host! "zubio.com.br" }

  describe "GET /login_link/new" do
    it "renders the email form with the Zubio platform top bar" do
      get new_login_link_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(">z</span>")
      expect(response.body).to include("Zubio")
      expect(response.body).to include("Entrar")
      expect(response.body).to include(Views::LoginLinks::New::HINT)
      expect(response.body).to include(%(type="email"))
      expect(response.body).to include("Enviar o link de acesso")
    end

    it "serves the platform install manifest, not the owner Agenda app" do
      get new_login_link_path

      expect(Nokogiri::HTML5(response.body).at_css('link[rel="manifest"]')["href"]).to eq(pwa_manifest_path)
    end

    it "asks only for the email, never for a password" do
      get new_login_link_path

      expect(response.body).not_to include(%(type="password"))
    end

    it "sends the form back to the platform host when reached on a tenant subdomain" do
      host! "joes-barbershop.zubio.com.br"

      get new_login_link_path

      expect(response).to redirect_to(new_login_link_url(host: Tenant::PLATFORM_HOST))
    end

    it "prefills the e-mail field from the link" do
      get new_login_link_path, params: { email: "ana@example.com" }

      expect(response.body).to include(%(value="ana@example.com"))
    end

    it "sends nothing for a known owner's address until the form is confirmed" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:user, tenant: tenant, email: "ze@example.com", role: "owner")

      expect { get new_login_link_path, params: { email: "ze@example.com" } }
        .not_to have_enqueued_mail(OwnerMailer, :login_links)
    end

    it "prefills the address without looking the account up" do
      queries = count_queries { get new_login_link_path, params: { email: "ze@example.com" } }

      expect(response.body).to include(%(value="ze@example.com"))
      expect(queries).to eq(0)
    end

    it "escapes the e-mail so a crafted link cannot inject markup" do
      get new_login_link_path, params: { email: %(x"><script>boom</script>) }

      expect(response.body).not_to include("<script>boom</script>")
    end
  end

  describe "POST /login_link" do
    it "enqueues the login-link email for a known owner's address" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:user, tenant: tenant, email: "ze@example.com", role: "owner")

      expect { post login_link_path, params: { email: "ze@example.com" } }
        .to have_enqueued_mail(OwnerMailer, :login_links).with("ze@example.com")
    end

    it "redirects a confirmed address to the confirmation screen" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:user, tenant: tenant, email: "ze@example.com", role: "owner")

      post login_link_path, params: { email: "ze@example.com" }

      expect(response).to redirect_to(sent_login_link_path)
    end

    it "enqueues nothing for an unknown address" do
      expect { post login_link_path, params: { email: "nobody@example.com" } }
        .not_to have_enqueued_mail(OwnerMailer, :login_links)
    end

    it "enqueues nothing for a blank email" do
      expect { post login_link_path, params: { email: "" } }
        .not_to have_enqueued_mail(OwnerMailer, :login_links)
    end

    it "blocks further attempts after the rate limit is exceeded" do
      5.times { post login_link_path, params: { email: "nobody@example.com" } }

      post login_link_path, params: { email: "nobody@example.com" }

      expect(response).to redirect_to(new_login_link_path)
    end

    it "tells the visitor to try again later once the rate limit is exceeded" do
      5.times { post login_link_path, params: { email: "nobody@example.com" } }

      post login_link_path, params: { email: "nobody@example.com" }
      follow_redirect!

      expect(response.body).to include("Muitas tentativas. Tente novamente mais tarde.")
    end

    it "does not name another owner's establishment when sending a known owner's links" do
      ze_tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      ana_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:user, tenant: ze_tenant, email: "ze@example.com", role: "owner")
      create(:user, tenant: ana_tenant, email: "ana@example.com", role: "owner")

      perform_enqueued_jobs { post login_link_path, params: { email: "ze@example.com" } }

      delivery = ActionMailer::Base.deliveries.last
      expect(delivery.text_part.decoded).to include("Barbearia do Zé")
      expect(delivery.text_part.decoded).not_to include("Estúdio Aurora")
    end
  end

  describe "GET /login_link/sent" do
    it "shows a known address the confirmation with the email echoed" do
      create(:user, tenant: create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé"), email: "ze@example.com", role: "owner")

      post login_link_path, params: { email: "ze@example.com" }
      follow_redirect!

      expect(response.body).to include("Confira seu e-mail")
      expect(response.body).to include(Views::LoginLinks::Sent::CONFIRMATION)
      expect(response.body).to include(Views::LoginLinks::Sent::HINT)
      expect(response.body).to include("ze@example.com")
    end

    it "shows an unknown address the same confirmation, echoing the typed email" do
      post login_link_path, params: { email: "ninguem@example.com" }
      follow_redirect!

      expect(response.body).to include(Views::LoginLinks::Sent::CONFIRMATION)
      expect(response.body).to include("ninguem@example.com")
    end

    it "sends a direct visit without a pending email back to the request form" do
      get sent_login_link_path

      expect(response).to redirect_to(new_login_link_path)
    end
  end
end
