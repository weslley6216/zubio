require "rails_helper"

RSpec.describe Components::Form::ColorSwatches, type: :component do
  it "names the group by the field alone" do
    html = render_phlex(described_class.new(label: "Destaque", hint: "Botão principal e o que está selecionado", attribute: :accent_hex, selected: "#F0617A"))

    expect(html).to include(%(<fieldset aria-label="Destaque"))
  end

  it "stacks the label and the hint, instead of joining them on one line" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "A cor que veste a página", attribute: :background_hex, selected: "#16324A")))

    legend = document.at_css("legend")
    expect(legend["class"].split).to include("flex-col", "w-full", "mb-2.5")
    expect(legend.at_xpath(".//*[normalize-space(text())='Fundo']")["class"]).to include("text-ink")
    expect(legend.at_xpath(".//*[normalize-space(text())='A cor que veste a página']")["class"]).to include("text-ink-muted")
  end

  it "arranges the suggestions and the plus in a wrapping row, not a fixed grid" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: Branding::Palette::SUGGESTIONS.fetch(:accent_hex).first)))

    expect(document.at_css("[data-swatch-row]")["class"]).to include("flex-wrap")
    expect(document.to_html).to include(Components::Form::ColorSwatches::CUSTOM_SUMMARY)
  end

  it "shows the literal accent suggestions in the row, in order" do
    html = render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: Branding::Palette::SUGGESTIONS.fetch(:accent_hex).first))

    expect(Nokogiri::HTML5.fragment(html).css("[data-swatch-row] [data-row-option] input[type=radio]").map { |radio| radio["value"] })
      .to eq(Branding::Palette::SUGGESTIONS.fetch(:accent_hex))
  end

  it "shows the literal background suggestions in the row, in order" do
    html = render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: Branding::Palette::SUGGESTIONS.fetch(:background_hex).first))

    expect(Nokogiri::HTML5.fragment(html).css("[data-swatch-row] [data-row-option] input[type=radio]").map { |radio| radio["value"] })
      .to eq(Branding::Palette::SUGGESTIONS.fetch(:background_hex))
  end

  it "reajusts the accent row to a given background, keeping the same number of samples" do
    html = render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#F0617A", background: "#0000FF"))

    document = Nokogiri::HTML5.fragment(html)
    values = document.css("[data-swatch-row] [data-row-option] input[type=radio]").map { |radio| radio["value"] }

    expect(values.size).to eq(Branding::Palette::ACCENTS.size)
    expect(values).not_to include("#F0617A")
  end

  it "wraps the accent suggestions in the frame the background swaps, each remembering its palette slot" do
    html = render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#F0617A", background: "#0000FF"))

    radios = Nokogiri::HTML5.fragment(html).css("turbo-frame#accent-swatches input[type=radio]")

    expect(radios.map { |radio| radio["value"] }).to eq(Branding::Palette.accent_suggestions(background: "#0000FF"))
    expect(radios.map { |radio| radio["data-accent"] }).to eq(Branding::Palette::ACCENTS)
  end

  it "keeps the background suggestions out of the accent frame" do
    html = render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: "#16324A"))

    expect(Nokogiri::HTML5.fragment(html).at_css("turbo-frame#accent-swatches")).to be_nil
  end

  it "colors the reajusted suggestions and the tones through the swatch sheet, since no inline style is allowed" do
    html = render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#F0617A", background: "#0000FF"))

    document = Nokogiri::HTML5.fragment(html)
    accent_sheet = document.at_css("turbo-frame#accent-swatches link[rel=stylesheet]")["href"]
    tones_sheet = document.at_css("turbo-frame#tones-accent_hex link[rel=stylesheet]")["href"]

    expect(accent_sheet).to eq("/swatches.css?colors=#{Branding::SwatchSheet.param(Branding::Palette.accent_suggestions(background: "#0000FF"))}")
    expect(tones_sheet).to start_with("/swatches.css?bg=%230000FF")
    expect(tones_sheet).to include("role=accent_hex")
  end

  it "marks a saved reajusted suggestion in the row instead of reopening the customize card" do
    reajusted = Branding::Palette.accent_suggestions(background: "#0000FF").first

    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: reajusted, background: "#0000FF")))

    expect(reajusted).not_to eq(Branding::Palette::ACCENTS.first)
    expect(document.at_css(%(turbo-frame#accent-swatches input[value="#{reajusted}"])).key?("checked")).to be(true)
    expect(document.at_css(%(input[value="custom"])).key?("checked")).to be(false)
  end

  it "marks no suggestion when nothing is stored, with the plus closed" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: nil)))

    expect(document.css("[data-swatch-row] input[type=radio][checked]")).to be_empty
    expect(document.at_css("[data-swatch-row] [data-more-toggle]").key?("checked")).to be(false)
  end

  it "marks the stored suggestion in the row exactly once" do
    stored = Branding::Palette::SUGGESTIONS.fetch(:accent_hex).last

    html = render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: stored))

    expect(html).to include(%(value="#{stored}" checked))
    expect(html.scan(%(value="#{stored}" checked)).size).to eq(1)
  end

  it "paints an off-palette stored color through the chosen-accent token, never through the palette sheet" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#123456")))

    chip = document.at_css("[data-custom-chip]")
    expect(chip.to_html).to include("bg-(--theme-page-accent)")
    expect(chip.key?("hidden")).to be(false)
    expect(document.at_css(%([data-swatch-row] [data-swatch="#123456"]))).to be_nil
  end

  it "opens the disclosure with the customize card selected when the stored color is off the palette" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#123456")))

    expect(document.at_css("[data-more-toggle]").key?("checked")).to be(true)
    expect(document.at_css(%(input[value="custom"])).key?("checked")).to be(true)
    expect(document.at_css(%(input[name="branding[accent_hex_custom]"]))["value"]).to eq("#123456")
  end

  it "keeps the plus unchecked when the stored color is a suggestion" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: Branding::Palette::SUGGESTIONS.fetch(:accent_hex).first)))

    expect(document.at_css("[data-more-toggle]").key?("checked")).to be(false)
    expect(document.at_css(%(input[value="custom"]))["checked"]).to be_nil
  end

  it "reads the background color back through the background token, never the accent one" do
    html = render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: "#123456", fallback: "#16324A"))

    expect(html).to include("bg-(--theme-bg)")
    expect(html).not_to include("bg-(--theme-page-accent)")
  end

  it "paints each swatch through the served palette sheet, never an inline style attribute" do
    html = render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: Branding::Palette::ACCENTS.first))

    expect(html).to include(%(data-swatch="#{Branding::Palette::ACCENTS.first}"))
    expect(html).not_to include("style=")
  end

  it "offers no extra swatch and no disclosure grid, because the palette is curated" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: Branding::Palette::SUGGESTIONS.fetch(:accent_hex).first)))

    expect(document.css("[data-swatch-row] [data-swatch]").size).to eq(Branding::Palette::SUGGESTIONS.fetch(:accent_hex).size)
    expect(document.to_html).to include(described_class::CUSTOMIZE_LABEL)
  end

  it "warns beside the code field, hidden until the controller flags it" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#4F46E5")))

    message = document.at_css("[data-color-error]")
    expect(message.text).to include(described_class::INVALID_HEX_MESSAGE)
    expect(message.key?("hidden")).to be(true)
    expect(message["id"]).to eq("accent_hex-color-error")
    expect(document.at_css("[data-code]").key?("aria-describedby")).to be(false)
  end

  it "shows the stored off-palette color beside the customize label" do
    html = render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#123456"))

    expect(html).to include(described_class::CUSTOMIZE_LABEL)
    expect(html).to include("bg-(--theme-page-accent)")
  end

  it "shows no chip beside the customize label when the stored color is a suggestion" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: Branding::Palette::ACCENTS.first)))

    expect(document.at_css(%(input[value="custom"])).parent.text).to include(described_class::CUSTOMIZE_LABEL)
    expect(document.at_css("[data-custom-chip]").key?("hidden")).to be(true)
  end

  it "sizes each swatch to 44 by 44 with the inset hairline and the double selected ring" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: Branding::Palette::SUGGESTIONS.fetch(:accent_hex).first)))

    swatch = document.at_css("[data-swatch]")
    expect(swatch["class"]).to include("h-11", "w-11", "rounded-xl")
    expect(swatch["class"]).to include("shadow-[inset_0_0_0_1px_rgba(14,26,36,0.12)]")
    expect(swatch["class"]).to include("peer-checked:shadow-[0_0_0_2px_#ffffff,0_0_0_4px_#0e1a24]")
  end

  it "draws the plus tile dashed, at the same 44 by 44 size as a swatch" do
    document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: Branding::Palette::SUGGESTIONS.fetch(:accent_hex).first)))

    plus = document.at_css("[data-more-toggle]").parent.at_css("span")
    expect(plus["class"]).to include("h-11", "w-11", "border-dashed", "text-[20px]")
    expect(plus.children.map(&:name)).to eq([ "text" ])
    expect(plus.text).to eq(described_class::CUSTOM_SUMMARY)
  end

  describe "the native color picker is replaced by a Cor row and a Tom frame (AC1)" do
    it "renders no native color input and no hue range" do
      html = render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#4F46E5"))

      expect(html).not_to include(%(type="color"))
      expect(html).not_to include(%(type="range"))
    end

    it "labels Cor and Tom with the hints from the approved mockup" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#4F46E5")))

      expect(document.to_html).to include("Cor", "A que mais combina com a sua marca", "Tom", "Mais claro ou mais escuro")
    end

    it "renders a Cor row of twelve options, the derived hues then the neutral" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#4F46E5")))

      radios = document.css(%(input[name="hue-accent_hex"]))
      expect(radios.map { |radio| radio["value"] }).to eq(Branding::Tones::HUES.map(&:to_s) + [ "neutral" ])
      swatches = document.css(%(input[name="hue-accent_hex"] ~ span[data-swatch]))
      expect(swatches.map { |swatch| swatch["data-swatch"] }).to eq(Branding::Palette.cor_hues + [ Branding::Palette::NEUTRAL_SWATCH ])
    end

    it "opens on the hue of the color in use, with that exact color as the first tone, marked" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#F0617A", background: "#16324A")))

      expect(document.at_css(%(input[name="hue-accent_hex"][checked]))["value"]).to eq("0")
      expect(document.css("[data-tone-group]:not([hidden])").map { |group| group["data-tone-group"] }).to eq([ "0" ])
      expect(document.at_css(%([data-tone-group="0"] [data-tone]))["value"]).to eq("#F0617A")
      expect(document.at_css(%([data-tone-group="0"] [data-tone])).key?("checked")).to be(true)
    end

    it "renders a tones turbo frame scoped to the role with all twelve groups" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#4F46E5")))

      frame = document.at_css("turbo-frame#tones-accent_hex")
      expect(frame).to be_present
      expect(frame.css("[data-tone-group]").size).to eq(12)
    end

    it "renders without raising when the stored selection is not a well-formed hex" do
      expect { render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "AZUL")) }.not_to raise_error
    end

    it "keeps the custom hex field after the tones frame, in Cor, Tom, Código order" do
      html = render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#4F46E5"))

      cor_position = html.index(%(name="hue-accent_hex"))
      frame_position = html.index(%(id="tones-accent_hex"))
      code_position = html.index(%(name="branding[accent_hex_custom]"))

      expect(cor_position).to be < frame_position
      expect(frame_position).to be < code_position
    end
  end

  describe "a role apart from the attribute, for a field with no role of its own (panel)" do
    it "queries tones and the frame by the given role, not by the field attribute" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Painel", hint: "", attribute: :panel_color, role: :panel, selected: "#1D4ED8")))

      expect(document.at_css("turbo-frame#tones-panel")).to be_present
    end

    it "keeps the field name on the attribute, not the role" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Painel", hint: "", attribute: :panel_color, role: :panel, selected: "#1D4ED8")))

      expect(document.at_css(%(input[name="branding[panel_color_custom]"]))).to be_present
    end

    it "opens the customize card for an off-palette panel color without raising" do
      expect {
        render_phlex(described_class.new(label: "Painel", hint: "", attribute: :panel_color, role: :panel, selected: "#123456"))
      }.not_to raise_error
    end

    it "shows the off-palette chip through the panel token" do
      html = render_phlex(described_class.new(label: "Painel", hint: "", attribute: :panel_color, role: :panel, selected: "#123456"))

      expect(html).to include("bg-(--panel)")
    end
  end

  describe "a blank hint renders no empty span" do
    it "skips the hint span when the hint is blank" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Painel", hint: "", attribute: :panel_color, role: :panel, selected: nil)))

      legend = document.at_css("legend")
      expect(legend.css("span").map(&:text)).to eq([ "Painel" ])
    end
  end

  describe "a stored color the tone rule now rejects marks no tone, keeping the stored code (AC5)" do
    it "marks no background tone when the stored color fails the card-separation rule, keeping the stored code" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: "#FFFFFF")))

      expect(document.css("turbo-frame#tones-background_hex input[type=radio][checked]")).to be_empty
      expect(document.css("turbo-frame#tones-background_hex [data-tone-group]:not([hidden])").size).to eq(1)
      expect(document.at_css(%(input[name="branding[background_hex_custom]"]))["value"]).to eq("#FFFFFF")
    end

    it "marks the stored custom tone when it is a valid color in use" do
      tones = Branding::Tones.new(role: :background_hex)
      valid_tone = tones.options(Branding::Tones::NEUTRAL).find { |hex| tones.valid?(hex) && !Branding::Palette::SUGGESTIONS.fetch(:background_hex).include?(hex) }

      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: valid_tone)))

      expect(valid_tone).to be_present
      expect(document.at_css(%(turbo-frame#tones-background_hex input[value="#{valid_tone}"])).key?("checked")).to be(true)
    end

    it "marks no accent tone when the stored accent vanishes on the background, keeping the stored code" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: "#F0D0D8", background: "#F6EEF2")))

      expect(document.css("turbo-frame#tones-accent_hex input[type=radio][checked]")).to be_empty
      expect(document.at_css(%(input[name="branding[accent_hex_custom]"]))["value"]).to eq("#F0D0D8")
    end

    it "marks the stored custom accent when it stands out on the background" do
      suggestions = Branding::Palette.accent_suggestions(background: "#F6EEF2")
      valid_tone = Branding::Tones.new(role: :accent_hex, background: "#F6EEF2").options(200).find { |hex| !suggestions.include?(hex) }

      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Destaque", hint: "hint", attribute: :accent_hex, selected: valid_tone, background: "#F6EEF2")))

      expect(valid_tone).to be_present
      expect(document.css("turbo-frame#tones-accent_hex input[type=radio][checked]").map { |radio| radio["value"] }).to eq([ valid_tone ])
    end
  end

  describe "one color at a time, gated by one_at_a_time (DE01-74)" do
    it "prepends the color in use as the first, checked swatch when it is off the suggestions" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: "#123456", one_at_a_time: true)))

      first_swatch = document.at_css("[data-swatch-row] [data-swatch]")
      expect(first_swatch["data-swatch"]).to eq("#123456")
      expect(first_swatch.parent.at_css("input[type=radio]").key?("checked")).to be(true)
      expect(document.css("[data-swatch-row] [data-swatch]").size).to eq(Branding::Palette::BACKGROUNDS.size + 1)
    end

    it "keeps the color in use first and checked when it already is a suggestion" do
      selected = Branding::Palette::BACKGROUNDS.last
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: selected, one_at_a_time: true)))

      first_swatch = document.at_css("[data-swatch-row] [data-swatch]")
      expect(document.css("[data-swatch-row] [data-swatch]").size).to eq(Branding::Palette::BACKGROUNDS.size)
      expect(first_swatch["data-swatch"]).to eq(selected)
      expect(first_swatch.parent.at_css("input[type=radio]").key?("checked")).to be(true)
    end

    it "opens no custom disclosure on arrival for an off-suggestion color under the flag" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: "#123456", one_at_a_time: true)))

      expect(document.at_css(%(input[value="custom"][checked]))).to be_nil
    end

    it "keeps the legacy custom behaviour without the flag" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: "#123456")))

      expect(document.at_css(%(input[value="custom"])).key?("checked")).to be(true)
      expect(document.css("[data-swatch-row] [data-swatch]").size).to eq(Branding::Palette::BACKGROUNDS.size)
    end

    it "keeps the plus and the inline option only for the desktop under the flag" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: "#123456", one_at_a_time: true)))

      expect(document.at_css("[data-more-toggle]").parent["class"]).to eq("hidden journey:block")
      expect(document.at_css(%(input[value="custom"])).parent["class"]).to eq("hidden journey:block")
      expect(document.at_css("[data-customize-open]")["class"]).to include("journey:hidden")
    end

    it "offers the plus everywhere and no phone button without the flag" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: "#123456")))

      expect(document.at_css("[data-more-toggle]").parent["class"]).to eq("block")
      expect(document.at_css("[data-customize-open]")).to be_nil
    end

    it "paints a color in use from outside the suggestions through its own swatch sheet" do
      document = Nokogiri::HTML5.fragment(render_phlex(described_class.new(label: "Fundo", hint: "hint", attribute: :background_hex, selected: "#123456", one_at_a_time: true)))

      expect(document.at_css("[data-swatch-row] link[rel=stylesheet]")["href"]).to eq("/swatches.css?colors=123456")
    end
  end
end
