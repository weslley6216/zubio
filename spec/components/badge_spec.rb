require "rails_helper"

RSpec.describe Components::Badge, type: :component do
  it "paints the accent tone with the light pair of the secondary color" do
    html = described_class.new(text: "Comece por aqui", tone: :accent).call

    expect(html).to include("bg-secondary-soft")
    expect(html).to include("text-secondary-soft-ink")
    expect(html).not_to include("bg-brand-accent")
    expect(html).not_to include("bg-surface-3")
  end

  it "paints the muted tone off both brand colors" do
    html = described_class.new(text: "Desativado", tone: :muted).call

    expect(html).to include("bg-surface-3")
    expect(html).to include("text-ink-muted")
    expect(html).not_to include("bg-secondary-soft")
  end

  it "paints the brand tone with the soft brand pair for a reduced-hours badge" do
    html = described_class.new(text: "Horário reduzido", tone: :brand).call

    expect(html).to include("bg-(--theme-accent-soft)")
    expect(html).to include("text-(--theme-accent-ink)")
    expect(html).not_to include("bg-surface-3")
  end

  it "keeps the pill shape on every tone" do
    shapes = described_class::TONES.each_key.map do |tone|
      described_class.new(text: "Desativado", tone: tone).call.include?(described_class::BASE_CLASS)
    end

    expect(shapes).to all(be(true))
    expect(shapes.size).to eq(described_class::TONES.size)
  end

  it "paints the success tone with the soft success pair" do
    html = described_class.new(text: "Concluído", tone: :success).call

    expect(html).to include("bg-success-soft")
    expect(html).to include("text-success")
  end

  it "paints the danger tone with the soft danger pair" do
    html = described_class.new(text: "Falta", tone: :danger).call

    expect(html).to include("bg-danger-soft")
    expect(html).to include("text-danger")
  end

  it "refuses a tone with no palette behind it" do
    expect { described_class.new(text: "Novo cliente", tone: :warning).call }.to raise_error(KeyError)
  end
end
