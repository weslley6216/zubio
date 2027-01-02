require "rails_helper"

RSpec.describe Components::Owner::BrandQuestion::LogoCropper, type: :component do
  it "is a dialog named by its title, with one hint for touch and one for the mouse" do
    document = Nokogiri::HTML5.fragment(described_class.new.call)

    dialog = document.at_css("dialog[data-controller='logo-crop']")
    expect(document.at_css("##{dialog["aria-labelledby"]}").text).to eq("Enquadrar logo")
    expect(dialog.css("p span").map(&:text)).to eq([ "Arraste e use dois dedos para ajustar", "Arraste para posicionar e use o zoom para ajustar" ])
  end

  it "names every control that has no visible text" do
    document = Nokogiri::HTML5.fragment(described_class.new.call)

    expect(document.css("[aria-label]").map { |control| control["aria-label"] }).to eq([ "Fechar", "Posição da logo", "Diminuir", "Tamanho da logo", "Aumentar" ])
  end

  it "closes with Cancelar and applies with Usar logo" do
    document = Nokogiri::HTML5.fragment(described_class.new.call)

    actions = document.css("button").to_h { |button| [ button.text, button["data-action"] ] }
    expect(actions).to include("Cancelar" => "logo-crop#cancel", "Usar logo" => "logo-crop#use")
  end
end
