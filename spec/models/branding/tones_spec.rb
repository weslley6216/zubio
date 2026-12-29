require "rails_helper"

RSpec.describe Branding::Tones do
  describe "#options" do
    backgrounds = Branding::Palette.swatches + %w[#0000FF #767676]
    hues = (0...360).step(30).to_a + [ described_class::NEUTRAL ]

    backgrounds.each do |background|
      hues.each do |hue|
        it "offers at least one valid accent for hue #{hue} over #{background}" do
          tones = described_class.new(role: :accent_hex, background: background)

          expect(tones.options(hue)).not_to be_empty
        end
      end
    end

    it "every option passes 4.5:1 against its own foreground and 3:1 against the background" do
      tones = described_class.new(role: :accent_hex, background: "#16324A")

      tones.options(210).each do |hex|
        scale = Branding::ColorScale.new(hex)

        expect(scale.contrast_against_foreground).to be >= Branding::ColorScale::MIN_CONTRAST
        expect(scale.contrast_against(Branding::ColorScale.new("#16324A"))).to be >= Branding::ColorScale::MIN_NON_TEXT_CONTRAST
      end
    end

    it "excludes the red that fails over a blue background, but keeps a valid red" do
      tones = described_class.new(role: :accent_hex, background: "#0000FF")

      expect(tones.options(0)).not_to include("#FF0000")
      expect(tones.options(0)).not_to be_empty
    end
  end

  describe "#nearest_valid" do
    it "returns a valid tone of the same hue, different from the invalid hex" do
      tones = described_class.new(role: :accent_hex, background: "#0000FF")

      result = tones.nearest_valid("#FF0000")

      expect(tones.valid?(result)).to be true
      expect(Branding::ColorScale.new(result).hue).to be_within(1).of(Branding::ColorScale.new("#FF0000").hue)
      expect(result).not_to eq("#FF0000")
    end

    it "returns the exact hex unchanged when it is already valid" do
      tones = described_class.new(role: :accent_hex, background: "#16324A")

      expect(tones.nearest_valid("#F0617A")).to eq("#F0617A")
    end

    it "lands on one of the tones offered for the hex's own hue, even when that hue is fractional" do
      tones = described_class.new(role: :accent_hex, background: "#F6EEF2")

      result = tones.nearest_valid("#F0617A")

      expect(result).not_to eq("#F0617A")
      expect(tones.options(described_class.hue_of("#F0617A"))).to include(result)
    end
  end

  describe ".hue_of" do
    it "rounds a fractional hue to the whole degree the hue bar offers" do
      expect(described_class.hue_of("#F0617A")).to eq(Branding::ColorScale.new("#F0617A").hue.round)
    end

    it "answers neutral for a gray" do
      expect(described_class.hue_of("#767676")).to eq(described_class::NEUTRAL)
    end
  end

  describe "role background_hex" do
    it "accepts a light tone that reads with text" do
      tones = described_class.new(role: :background_hex)

      expect(tones.valid?("#F6EEF2")).to be true
    end

    it "rejects a mid-luminance tone that fails the text contrast, with no stands-out rule involved" do
      tones = described_class.new(role: :background_hex)

      expect(tones.valid?("#808080")).to be false
    end

    it "rejects pure white, whose generated card is white too" do
      tones = described_class.new(role: :background_hex)

      expect(tones.valid?("#FFFFFF")).to be false
    end

    it "accepts a pink tint that the card stands out over" do
      tones = described_class.new(role: :background_hex)

      expect(tones.valid?("#F6EEF2")).to be true
    end

    it "keeps every curated background valid" do
      tones = described_class.new(role: :background_hex)

      Branding::Palette::BACKGROUNDS.each do |background|
        expect(tones.valid?(background)).to be true
      end
    end

    it "offers no neutral tone the card would vanish on" do
      tones = described_class.new(role: :background_hex)

      options = tones.options(described_class::NEUTRAL)

      expect(options).not_to be_empty
      options.each { |hex| expect(tones.separates_card?(hex)).to be true }
    end

    it "offers no tinted tone the card would vanish on" do
      tones = described_class.new(role: :background_hex)

      options = tones.options(330)

      expect(options).not_to be_empty
      options.each { |hex| expect(tones.separates_card?(hex)).to be true }
    end

    it "drops the pale yellow the card would vanish on, keeping the next one" do
      tones = described_class.new(role: :background_hex)

      options = tones.options(60)

      expect(options).to include("#F3F3E2")
      expect(options).not_to include("#FBFBDA")
    end

    it "adjusts an ivory to the pale tone beside it, not to a vivid yellow of similar luminance" do
      tones = described_class.new(role: :background_hex)

      result = tones.nearest_valid("#FFFFF0")

      expect(result).to eq("#F3F3E2")
    end

    it "adjusts white to a valid near tone" do
      tones = described_class.new(role: :background_hex)

      result = tones.nearest_valid("#FFFFFF")

      expect(result).not_to eq("#FFFFFF")
      expect(tones.valid?(result)).to be true
    end
  end

  describe "role panel" do
    it "keeps every curated panel color valid" do
      tones = described_class.new(role: :panel)

      Branding::Palette::PANEL.each { |hex| expect(tones.valid?(hex)).to be true }
    end

    it "rejects a mid-luminance gray that fails the text contrast" do
      tones = described_class.new(role: :panel)

      expect(tones.valid?("#808080")).to be false
    end

    it "adjusts the gray to a valid near tone" do
      tones = described_class.new(role: :panel)

      result = tones.nearest_valid("#808080")

      expect(result).not_to eq("#808080")
      expect(tones.valid?(result)).to be true
    end
  end

  describe "a nil background" do
    it "falls back to the neutral surface-2, matching an empty string background" do
      with_nil = described_class.new(role: :accent_hex, background: nil)
      with_blank = described_class.new(role: :accent_hex, background: "")

      expect(with_nil.valid?("#F0617A")).to eq(with_blank.valid?("#F0617A"))
    end
  end

  describe "HUES" do
    it "lists the eleven hues of the Cor row, with no neutral mixed in" do
      expect(described_class::HUES).to eq([ 0, 25, 45, 90, 145, 175, 200, 220, 260, 290, 325 ])
    end
  end

  describe "#step_of" do
    it "finds the lightness step closest to a light tone" do
      tones = described_class.new(role: :accent_hex, background: "#16324A")

      expect(tones.step_of("#FFFFFF")).to eq(8)
    end

    it "finds the lightness step closest to a dark tone" do
      tones = described_class.new(role: :accent_hex, background: "#16324A")

      expect(tones.step_of("#000000")).to eq(0)
    end

    it "finds its own step for a tone generated at that very lightness" do
      tones = described_class.new(role: :accent_hex, background: "#16324A")
      hex = Branding::ColorScale.from_hsl(0, 0.82, described_class::LIGHTNESSES[4])

      expect(tones.step_of(hex)).to eq(4)
    end
  end

  describe "#options_by_hue" do
    it "has twelve keys, the neutral last, each equal to options(hue)" do
      tones = described_class.new(role: :accent_hex, background: "#16324A")

      by_hue = tones.options_by_hue

      expect(by_hue.keys).to eq(described_class::HUES + [ described_class::NEUTRAL ])
      expect(by_hue[90]).to eq(tones.options(90))
    end

    it "leaves no hue without an accent tone, whatever the background" do
      levels = (0..255).step(51).to_a
      backgrounds = levels.product(levels, levels).map { |channels| format("#%02X%02X%02X", *channels) }

      emptiest = backgrounds.map { |background| described_class.new(role: :accent_hex, background: background).options_by_hue.values.map(&:size).min }.min

      expect(emptiest).to be >= 1
    end

    it "leaves no hue without a background or panel tone" do
      emptiest = %i[background_hex panel].map { |role| described_class.new(role: role).options_by_hue.values.map(&:size).min }

      expect(emptiest).to all(be >= 1)
    end
  end

  describe "#board" do
    it "marks nothing and prepends nothing without a reference" do
      tones = described_class.new(role: :accent_hex, background: "#16324A")

      board = tones.board

      expect(board.active_hue).to be_nil
      expect(board.selected).to be_nil
      expect(board.current_step).to be_nil
      expect(board.advise?).to be false
    end

    it "opens on the nearest Cor hue with the exact hex as the first tone, with no advice, when it is already valid" do
      tones = described_class.new(role: :accent_hex, background: "#16324A")

      board = tones.board("#F0617A")

      expect(board.active_hue).to eq(0)
      expect(board.selected).to eq("#F0617A")
      expect(board.sets.fetch(0).first).to eq([ "#F0617A", tones.step_of("#F0617A") ])
      expect(board.advise?).to be false
    end

    it "keeps the twelve hue groups whatever the hue of the reference" do
      board = described_class.new(role: :accent_hex, background: "#16324A").board("#F0617A")

      expect(board.sets.keys).to eq(described_class::HUES + [ described_class::NEUTRAL ])
    end

    it "does not repeat a reference that is already one of the generated tones" do
      tones = described_class.new(role: :accent_hex, background: "#16324A")

      board = tones.board(tones.options(145).last)

      expect(board.sets.fetch(145).map(&:first)).to eq(tones.options(145))
    end

    it "marks the nearest valid tone, with advice, when the given hex is invalid" do
      tones = described_class.new(role: :accent_hex, background: "#F6EEF2")

      board = tones.board("#F0617A")

      expect(board.selected).to eq(tones.nearest_valid("#F0617A"))
      expect(board.sets.fetch(board.active_hue).map(&:first)).to include(board.selected)
      expect(board.advise?).to be true
    end

    it "opens on the hue of an invalid hex without marking or advising when told not to adjust" do
      tones = described_class.new(role: :accent_hex, background: "#0000FF")

      board = tones.board("#FF0000", adjust: false)

      expect(board.active_hue).to eq(0)
      expect(board.selected).to be_nil
      expect(board.current_step).to eq(tones.step_of("#FF0000"))
      expect(board.advise?).to be false
    end
  end

  describe ".nearest_hue" do
    it "wraps around the color wheel, so a pinkish red lands on red" do
      expect(described_class.nearest_hue("#F0617A")).to eq(0)
    end

    it "keeps a gray on the neutral" do
      expect(described_class.nearest_hue("#767676")).to eq(described_class::NEUTRAL)
    end
  end
end
