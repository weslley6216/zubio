require "rails_helper"

RSpec.describe Components::InstallInvite, type: :component do
  it "is born hidden at the root and in both variants" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    fragment = Nokogiri::HTML5.fragment(html)
    expect(fragment.at_css("[data-controller='pwa-install']")["hidden"]).not_to be_nil
    expect(fragment.at_css("[data-pwa-install-target='action']")["hidden"]).not_to be_nil
    expect(fragment.at_css("[data-pwa-install-target='instructions']")["hidden"]).not_to be_nil
  end

  it "falls back to the establishment initial on the brand color when there is no icon" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    initial = Nokogiri::HTML5.fragment(html).at_css("[data-brand-initial]")
    expect(initial.text).to eq("B")
    expect(initial["class"]).to include("bg-(--theme-accent)", "text-(--theme-on-accent)")
    expect(html).not_to include("<img")
  end

  it "shows the establishment icon with the name as its alt when an icon is given" do
    branding = create(:branding, :with_logo)

    html = render_phlex(described_class.for_owner(name: "Estúdio Aurora", icon: branding.invite_icon, initial: "E"))

    image = Nokogiri::HTML5.fragment(html).at_css("img")
    expect(image["src"]).to include("/rails/active_storage/representations/proxy/")
    expect(image["alt"]).to eq("Estúdio Aurora")
  end

  it "offers the install action and a defer in the action card" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    action = Nokogiri::HTML5.fragment(html).at_css("[data-pwa-install-target='action']")
    expect(action.text).to include(described_class::INSTALL_LABEL, described_class::OWNER_DISMISS)
    expect(action.at_css("[data-action='pwa-install#install']")).not_to be_nil
  end

  it "gives an iPhone the three manual steps and never offers to install there" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    instructions = Nokogiri::HTML5.fragment(html).at_css("[data-pwa-install-target='instructions']")
    expect(instructions.text).to include("Compartilhar", "Ver Mais", "Adicionar à Tela de Início", "Adicionar")
    expect(instructions.text).not_to include(described_class::INSTALL_LABEL)
  end

  it "never promises a number of taps" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    expect(html).not_to include("dois toques")
    expect(html).not_to include("São dois toques")
  end

  it "offers both Depois and Já instalei on the iPhone card" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    instructions = Nokogiri::HTML5.fragment(html).at_css("[data-pwa-install-target='instructions']")
    dismissers = instructions.css("[data-action*='pwa-install#dismiss']")
    forever = instructions.css("[data-pwa-install-forever-param]")

    expect(dismissers.map(&:text)).to contain_exactly(described_class::OWNER_DISMISS, described_class::INSTALLED_LABEL)
    expect(forever.map(&:text)).to contain_exactly(described_class::INSTALLED_LABEL)
  end

  it "subtitles the owner invite with the canvas copy" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    expect(html).to include("Abre direto nos atendimentos do dia.")
    expect(html).not_to include("com sua marca e sem navegador")
  end

  it "shows the badged owner icon from a url when given one" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: "/owner/app-icon?size=192&purpose=any&v=abc123", initial: "B"))

    image = Nokogiri::HTML5.fragment(html).at_css("img")
    expect(image["src"]).to eq("/owner/app-icon?size=192&purpose=any&v=abc123")
  end

  it "wires both the defer and the already-installed buttons to dismiss" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))
    fragment = Nokogiri::HTML5.fragment(html)

    action_dismissers = fragment.at_css("[data-pwa-install-target='action']").css("[data-action*='pwa-install#dismiss']")
    instructions_dismissers = fragment.at_css("[data-pwa-install-target='instructions']").css("[data-action*='pwa-install#dismiss']")

    expect(action_dismissers.map(&:text)).to contain_exactly(described_class::OWNER_DISMISS)
    expect(instructions_dismissers.map(&:text)).to contain_exactly(described_class::OWNER_DISMISS, described_class::INSTALLED_LABEL)
  end

  it "dresses the card in theme tokens so it reads in light and dark" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    fragment = Nokogiri::HTML5.fragment(html)
    expect(fragment.at_css("[data-pwa-install-target='action']")["class"]).to include("bg-surface", "border-line")
    expect(fragment.at_css("[data-pwa-install-target='instructions'] [class*='bg-surface-2']")).not_to be_nil
  end

  it "keeps the install card raised while the iPhone card stays flat, each on its own prancheta" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    fragment = Nokogiri::HTML5.fragment(html)
    expect(fragment.at_css("[data-pwa-install-target='action']")["class"]).to include("gap-4", "rounded-[18px]", "shadow-")
    expect(fragment.at_css("[data-pwa-install-target='instructions']")["class"]).to include("gap-3.5", "rounded-2xl")
    expect(fragment.at_css("[data-pwa-install-target='instructions']")["class"]).not_to include("shadow-")
  end

  it "does not render the reference-board eyebrows or the dashed cross-persona note" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    expect(html).to include(described_class::OWNER_TITLE)
    expect(html).not_to include("prompt nativo")
    expect(html).not_to include("instrução manual")
    expect(html).not_to include("O mesmo convite aparece")
  end

  it "carries a zero snooze value for the owner, so dismissing is permanent" do
    html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

    fragment = Nokogiri::HTML5.fragment(html)
    expect(fragment.at_css("[data-controller='pwa-install']")["data-pwa-install-snooze-days-value"]).to eq("0")
  end

  describe ".for_client" do
    it "shows the client copy, the seven-day snooze value and the client dismiss label" do
      html = render_phlex(described_class.for_client(name: "Titiko Crochê", icon: nil, initial: "T"))

      fragment = Nokogiri::HTML5.fragment(html)
      expect(html).to include("Titiko Crochê na sua tela inicial")
      expect(html).not_to include("Tenha a Titiko Crochê")
      expect(html).to include("Marque o próximo horário e veja os seus.")
      action = fragment.at_css("[data-pwa-install-target='action']")
      expect(action.text).to include("Agora não")
      expect(fragment.at_css("[data-controller='pwa-install']")["data-pwa-install-snooze-days-value"]).to eq("7")
    end

    it "names the establishment without an article before any client's name" do
      html = render_phlex(described_class.for_client(name: "Studio Aurora", icon: nil, initial: "S"))

      expect(html).to include("Studio Aurora na sua tela inicial")
      expect(html).not_to include("Tenha a Studio Aurora")
    end

    it "themes the client invite card, install accent and ghost dismiss" do
      html = render_phlex(described_class.for_client(name: "Titiko Crochê", icon: nil, initial: "T"))

      expect(html).to include("(--theme-card)")
      expect(html).to include("(--theme-accent)")
      expect(html).to include("(--theme-ghost)")
      expect(html).not_to include("bg-brand-600")
      expect(html).not_to include("text-on-brand")
      expect(html).not_to include("bg-surface")
    end

    it "keeps the owner invite card off the tenant-themed background" do
      html = render_phlex(described_class.for_owner(name: "Barbearia do Zé", icon: nil, initial: "B"))

      expect(html).not_to include("(--theme-card)")
      expect(html).not_to include("(--theme-ghost)")
    end
  end
end
