require "rails_helper"

RSpec.describe "Landing page", type: :request do
  describe "GET / on the platform host" do
    before { host! "zubio.com.br" }

    it "renders the landing page with a call to action pointing at the signup form" do
      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("O cliente marca")
      expect(response.body).to include(%(href="#{new_signup_path}"))
    end

    it "renders the value proposition and the primary signup call to action" do
      get root_path

      expect(response.body).to include("O cliente marca")
      expect(response.body).to include("Você só atende.")
      expect(response.body).to include(%(id="hero-cta"))
    end

    it "declares the free-plan limit and the no-card promise next to the primary call to action" do
      get root_path

      expect(response.body).to include(%(id="hero-cta"))
      expect(response.body).to include("Grátis para quem atende sozinho")
      expect(response.body).to include("Sem cartão")
    end

    it "repeats the same free qualifier in the closing call to action, not only the hero" do
      get root_path

      expect(response.body.scan("Grátis para quem atende sozinho").size).to eq(2)
      expect(response.body.scan("Sem cartão").size).to eq(2)
    end

    it "points at the showcase palettes as a sheet, never inline and never in the tenant namespace" do
      get root_path

      expect(response.body).to include(%(role="group"))
      expect(response.body).to include(%(href="/showcase.css?v=#{Landing::ShowcaseBrand.stylesheet_digest}"))
      expect(response.body).not_to include("--demo-600:")
      expect(response.body).not_to include("--brand-600:")
    end

    it "explains how the product works and what it does" do
      get root_path

      expect(response.body).to include("Do cadastro ao primeiro agendamento")
      expect(response.body).to include("O que muda no seu dia")
      expect(response.body).to include("Sua agenda fica aberta 24 horas")
    end

    it "shows the product itself as credibility proof" do
      get root_path

      expect(response.body).to include("O dia inteiro em uma tela")
      expect(response.body).to include("Seu cliente vê a sua marca, não a nossa")
      expect(response.body).to include("Sempre legível")
      expect(response.body).to include("studioaurora.zubio.com.br/painel")
    end

    it "answers the buying objections and states the platform guarantees" do
      get root_path

      expect(response.body).to include("Dúvidas antes de começar")
      expect(response.body).to include("Preciso instalar alguma coisa?")
      expect(response.body).to include("Sem comissão por agendamento")
      expect(response.body).to include("Coloque sua agenda no ar hoje")
    end

    it "answers how much it costs in the frequently asked questions" do
      get root_path

      expect(response.body).to include("Quanto custa?")
    end

    it "frames the free plan as permanent and the charge as starting with a second professional" do
      get root_path

      expect(response.body).to include("O plano gratuito é permanente")
      expect(response.body).to include("não um teste")
      expect(response.body).to include("segundo profissional")
    end

    it "sells no plan comparison table and names no price in reais" do
      get root_path

      pricing_answer = response.body[/Quanto custa\?.*?<\/p>/m]

      expect(response.body).to include("Quanto custa?")
      expect(pricing_answer).not_to include("R$")
      expect(pricing_answer).not_to include("/mês")
    end

    it "keeps the section links reachable on a phone, where the inline nav is hidden" do
      get root_path

      expect(response.body).to include("Abrir menu")
      Views::Pages::Home::LINKS.each do |label, anchor|
        expect(response.body).to include(%(href="#{anchor}"))
        expect(response.body).to include(label)
      end
    end

    it "offers the theme switch on both the inline header and the phone menu" do
      get root_path

      expect(response.body.scan(%(data-action="theme#toggle")).size).to eq(2)
      expect(response.body).to include(Components::ThemeToggle::LABEL)
    end

    it "paints the institutional page with the fixed zubio scale, never the removed brand tokens" do
      get root_path

      expect(response.body).to include("bg-zubio ", "text-on-zubio")
      expect(response.body).to include("bg-zubio-100", "text-zubio-800")
      expect(response.body).to include("bg-zubio-800")
      expect(response.body).to include("text-zubio-ink")
      expect(response.body).to include("border-zubio")
      expect(response.body).not_to include("bg-brand-accent")
      expect(response.body).not_to include("text-on-brand-accent")
      expect(response.body).not_to include("bg-brand-100")
      expect(response.body).not_to include("text-brand-800")
      expect(response.body).not_to include("bg-brand-800")
      expect(response.body).not_to include("text-brand-accent")
      expect(response.body).not_to include("border-brand-accent")
    end

    it "marks the reminder channel as unreleased instead of promising it" do
      get root_path

      expect(response.body).to include("Envio por WhatsApp em breve")
      expect(response.body).not_to include("Confirmação por WhatsApp")
    end

    it "renders even when no tenant exists at all" do
      get root_path

      expect(Tenant.count).to eq(0)
      expect(response).to have_http_status(:ok)
    end

    it "never points at any tenant's brand sheet at the platform root" do
      aurora_studio = create(:tenant, subdomain: "aurora-studio")
      joes_barbershop = create(:tenant, subdomain: "joes-barbershop")
      aurora_branding = create(:branding, tenant: aurora_studio, accent_hex: "#1D4ED8")
      joes_branding = create(:branding, tenant: joes_barbershop, accent_hex: "#DC2626")

      get root_path

      expect(response.body).to include(Branding.platform_default.stylesheet_digest)
      expect(response.body).not_to include(aurora_branding.stylesheet_digest)
      expect(response.body).not_to include(joes_branding.stylesheet_digest)
    end

    it "describes the address as born from the brand name, not chosen at signup" do
      get root_path

      expect(response.body).not_to include("no cadastro")
      expect(response.body).to include("nome da sua marca")
    end

    it "offers both sign in and sign up in the header" do
      get root_path

      expect(response.body).to include("Entrar")
      expect(response.body).to include(%(href="#{new_login_link_path}"))
      expect(response.body).to include("Criar conta grátis")
      expect(response.body).to include(%(href="#{new_signup_path}"))
    end

    it "routes sign in through the login-link form, never a tenant's session screen" do
      get root_path

      expect(response.body).to include(%(href="#{new_login_link_path}"))
      expect(response.body).not_to include(new_owner_session_path)
    end
  end

  describe "GET / on the www host" do
    it "redirects permanently to the apex, which serves the landing page" do
      host! "www.zubio.com.br"

      get root_path

      expect(response).to have_http_status(:moved_permanently)
      expect(response).to redirect_to("http://zubio.com.br/")
    end

    it "preserves the query string so campaign attribution survives the redirect" do
      host! "www.zubio.com.br"

      get root_path, params: { utm_source: "instagram", utm_campaign: "launch" }

      expect(response).to have_http_status(:moved_permanently)
      expect(response.location).to start_with("http://zubio.com.br/?")
      expect(response.location).to include("utm_source=instagram")
      expect(response.location).to include("utm_campaign=launch")
    end
  end

  describe "GET / from an outdated browser" do
    let(:outdated_safari) do
      "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.3 Safari/605.1.15"
    end

    before { host! "zubio.com.br" }

    it "serves the landing page anyway" do
      get root_path, headers: { "User-Agent" => outdated_safari }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("O cliente marca")
    end

    it "still blocks the same browser on the signup form" do
      get new_signup_path, headers: { "User-Agent" => outdated_safari }

      expect(response).to have_http_status(:not_acceptable)
    end
  end
end
