require "rails_helper"

RSpec.describe Components::Owner::ShareLink, type: :component do
  it "shows the bare host but copies the full address" do
    document = Nokogiri::HTML5.fragment(described_class.new(host: "barbearia-do-ze.zubio.com.br", name: "Barbearia do Zé").call)

    expect(document.at_css("[data-share-address]").text).to eq("barbearia-do-ze.zubio.com.br")
    expect(document.at_css("[data-controller='clipboard']")["data-clipboard-text-value"]).to eq("https://barbearia-do-ze.zubio.com.br")
  end

  it "opens the published page in a filled call to action when there is no label" do
    document = Nokogiri::HTML5.fragment(described_class.new(host: "barbearia-do-ze.zubio.com.br", name: "Barbearia do Zé").call)

    open_link = document.at_css("[data-share-open]")
    expect(open_link["href"]).to eq("https://barbearia-do-ze.zubio.com.br")
    expect(open_link["target"]).to eq("_blank")
    expect(open_link["rel"]).to include("noopener")
    expect(open_link["class"]).to include("bg-(--theme-accent)")

    actions = document.css("[data-share-actions] > *")
    actions.each { |action| expect(action["class"]).not_to include("bg-(--theme-accent)") }
  end

  it "opens the published page in an outlined action beside WhatsApp when there is a label" do
    document = Nokogiri::HTML5.fragment(
      described_class.new(host: "barbearia-do-ze.zubio.com.br", name: "Barbearia do Zé", label: "Seu link").call
    )

    actions = document.css("[data-share-actions] > *")
    expect(actions.first["class"]).to include("bg-(--theme-accent)")

    open_link = document.at_css("[data-share-open]")
    expect(open_link["href"]).to eq("https://barbearia-do-ze.zubio.com.br")
    expect(open_link["target"]).to eq("_blank")
    expect(open_link["rel"]).to include("noopener")
    expect(open_link["class"]).to include("border")
    expect(open_link["class"]).not_to include("bg-(--theme-accent)")
    expect(open_link.text).to eq("Abrir")

    copy_button = actions.last
    expect(copy_button["class"]).to include("border")
    expect(copy_button["class"]).not_to include("bg-(--theme-accent)")
    expect(document.css("[data-share-actions] svg")).to be_empty
  end

  it "writes an enriched WhatsApp message with the establishment name and address" do
    document = Nokogiri::HTML5.fragment(described_class.new(host: "barbearia-do-ze.zubio.com.br", name: "Barbearia do Zé").call)

    message = CGI.unescape(document.at_css("a[href*='wa.me']")["href"].split("text=").last)
    expect(message).to include("Oi! Agende seu horário: Barbearia do Zé,")
    expect(message).not_to include("horário na Barbearia")
    expect(message).to include("https://barbearia-do-ze.zubio.com.br")
  end

  it "carries the copied-confirmation label and a copy-label target" do
    document = Nokogiri::HTML5.fragment(described_class.new(host: "barbearia-do-ze.zubio.com.br", name: "Barbearia do Zé").call)

    copy_button = document.css("[data-share-actions] > *").last
    expect(document.at_css("[data-controller='clipboard']")["data-clipboard-copied-value"]).to eq("Copiado!")
    expect(copy_button.at_css("[data-clipboard-target='label']").text).to eq("Copiar")
    expect(copy_button.at_css("svg")).not_to be_nil
  end

  it "renders the uppercase label and the helper when given" do
    document = Nokogiri::HTML5.fragment(
      described_class.new(
        host: "barbearia-do-ze.zubio.com.br",
        name: "Barbearia do Zé",
        label: "Seu link",
        helper: "Mande esse endereço para os seus clientes."
      ).call
    )

    expect(document.text).to include("Seu link")
    expect(document.text).to include("Mande esse endereço para os seus clientes.")
  end

  it "omits the label and helper when not given" do
    document = Nokogiri::HTML5.fragment(described_class.new(host: "barbearia-do-ze.zubio.com.br", name: "Barbearia do Zé").call)

    expect(document.text).to include("barbearia-do-ze.zubio.com.br")
    expect(document.text).not_to include("Seu link")
    expect(document.text).not_to include("Mande esse endereço")
  end

  it "dresses the card in theme tokens" do
    document = Nokogiri::HTML5.fragment(described_class.new(host: "barbearia-do-ze.zubio.com.br", name: "Barbearia do Zé").call)

    expect(document.at_css("[data-controller='clipboard']")["class"]).to include("bg-surface", "border-line")
    expect(document.at_css("[data-share-address]")["class"]).to include("bg-surface-2", "text-ink")
  end

  describe "the panel variant" do
    it "shows the link icon, the label, Copiar and Enviar no WhatsApp, with no Abrir" do
      document = Nokogiri::HTML5.fragment(
        described_class.new(
          host: "mary-sombrancelhas.zubio.com.br", name: "Mary Sombracelhas",
          label: described_class::LABEL, helper: described_class::HELPER, variant: :panel
        ).call
      )

      expect(document.css("svg[data-icon='link']")).not_to be_empty
      expect(document.text).to include("Seu link")
      expect(document.text).to include("Copiar")
      expect(document.text).to include("Enviar no WhatsApp")
      expect(document.text).not_to include("Abrir")
    end

    it "still opens the published page for the standard variant used by Clientes" do
      document = Nokogiri::HTML5.fragment(
        described_class.new(host: "barbearia-do-ze.zubio.com.br", name: "Barbearia do Zé", label: "Seu link").call
      )

      expect(document.text).to include("Abrir")
    end
  end
end
