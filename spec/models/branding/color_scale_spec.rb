require "rails_helper"

RSpec.describe Branding::ColorScale do
  describe "#initialize" do
    it "accepts a well-formed 6-digit hex color" do
      color_scale = described_class.new("#4F46E5")

      expect(color_scale.hex).to eq("#4F46E5")
    end

    it "raises for a value that is not a 6-digit hex color" do
      expect { described_class.new("#4F46E5; } body { display: none } .x {") }
        .to raise_error(ArgumentError)
    end

    it "raises for a 3-digit hex shorthand" do
      expect { described_class.new("#fff") }.to raise_error(ArgumentError)
    end
  end

  describe "#contrast_against_white" do
    it "is 21.0 for pure black" do
      expect(described_class.new("#000000").contrast_against_white).to eq(21.0)
    end

    it "is 1.0 for pure white" do
      expect(described_class.new("#ffffff").contrast_against_white).to eq(1.0)
    end
  end

  describe "#distance_to" do
    it "is zero for the same color" do
      expect(described_class.new("#FFFFF0").distance_to(described_class.new("#FFFFF0"))).to eq(0.0)
    end

    it "grows with how different the colors look, even at similar luminance" do
      ivory = described_class.new("#FFFFF0")

      expect(ivory.distance_to(described_class.new("#F3F3E2"))).to be < ivory.distance_to(described_class.new("#F7F7AB"))
    end
  end

  describe "#contrast_against_foreground" do
    it "measures against the dark neutral when that is the foreground it picks" do
      color_scale = described_class.new("#ff00bb")

      expect(color_scale.foreground).to eq(described_class::DARK_NEUTRAL)
      expect(color_scale.contrast_against_foreground).to be > color_scale.contrast_against_white
    end

    it "measures against white when that is the foreground it picks" do
      color_scale = described_class.new("#4F46E5")

      expect(color_scale.foreground).to eq(described_class::WHITE)
      expect(color_scale.contrast_against_foreground).to eq(color_scale.contrast_against_white)
    end

    it "stays below the minimum for a mid-luminance color, which no foreground rescues" do
      color_scale = described_class.new("#808080")

      expect(color_scale.contrast_against_foreground).to be < described_class::MIN_CONTRAST
    end
  end

  describe "#foreground" do
    it "is white on a black background" do
      expect(described_class.new("#000000").foreground).to eq(described_class::WHITE)
    end

    it "is the dark neutral on a white background" do
      expect(described_class.new("#ffffff").foreground).to eq(described_class::DARK_NEUTRAL)
    end

    it "picks the app ink for a light color" do
      color_scale = described_class.new("#F0617A")

      expect(color_scale.foreground).to eq("#0e1a24")
      expect(described_class::DARK_NEUTRAL).not_to eq("#111827")
    end
  end

  describe "#mix" do
    it "blends the color over a base at the given share, channel by channel" do
      color_scale = described_class.new("#ffffff")

      expect(color_scale.mix("#16324A", 40)).to eq("#738492")
    end

    it "returns the base at zero share and the color itself at full share" do
      color_scale = described_class.new("#ffffff")

      expect(color_scale.mix("#16324A", 0)).to eq("#16324a")
      expect(color_scale.mix("#16324A", 100)).to eq("#ffffff")
    end
  end

  describe "#tokens" do
    it "returns the exact input at step 600 and a lighter-to-darker gray ramp for an achromatic input" do
      tokens = described_class.new("#000000").tokens

      expect(tokens).to eq(
        50 => "#f7f7f7", 100 => "#f0f0f0", 200 => "#dbdbdb", 300 => "#c2c2c2",
        400 => "#a8a8a8", 500 => "#8f8f8f", 600 => "#000000",
        700 => "#6b6b6b", 800 => "#525252", 900 => "#383838"
      )
    end

    it "assigns RGB channels to the correct hue bucket for fully saturated primary colors" do
      expect(described_class.new("#FF0000").tokens[900]).to eq("#700000")
      expect(described_class.new("#00FF00").tokens[900]).to eq("#007000")
      expect(described_class.new("#0000FF").tokens[900]).to eq("#000070")
    end

    it "returns a well-formed 10-step scale across the hue spectrum, always echoing step 600 verbatim" do
      hues = %w[#E11D48 #16A34A #2563EB #4F46E5 #CA8A04 #0D9488 #DB2777 #84CC16]

      hues.each do |hex|
        tokens = described_class.new(hex).tokens

        expect(tokens.keys).to eq([ 50, 100, 200, 300, 400, 500, 600, 700, 800, 900 ])
        expect(tokens[600]).to eq(hex)
        expect(tokens.values).to all(match(described_class::HEX))
      end
    end
  end

  describe ".from_hsl" do
    it "returns a well-formed hex" do
      expect(described_class.from_hsl(210, 0.5, 0.5)).to match(described_class::HEX)
    end

    it "round-trips the hue of a known color" do
      hex = described_class.from_hsl(0, 0.82, 0.52)

      expect(described_class.new(hex).hue).to be_within(1).of(0)
    end
  end

  describe "#saturation" do
    it "is zero for an achromatic color" do
      expect(described_class.new("#808080").saturation).to eq(0.0)
    end

    it "is close to full saturation for a maximally saturated color" do
      expect(described_class.new("#FF0000").saturation).to be_within(0.01).of(1.0)
    end
  end

  describe "#hue" do
    it "returns the hue of a saturated color" do
      expect(described_class.new("#FF0000").hue).to be_within(1).of(0)
    end

    it "is zero for an achromatic color" do
      expect(described_class.new("#808080").hue).to eq(0.0)
    end
  end

  describe "#first_step_reaching" do
    it "returns the first step that reaches the minimum, not the one with the most contrast" do
      color_scale = described_class.new("#2C6CB0")

      step = color_scale.first_step_reaching(described_class::MIN_CONTRAST, steps: [ 600, 700, 800, 900 ], against: %w[#ffffff #eef2f5])

      expect(step).to eq(600)
    end

    it "measures a step against every background, so one that reads on white alone is passed over" do
      color_scale = described_class.new("#B45309")

      on_white = color_scale.first_step_reaching(described_class::MIN_CONTRAST, steps: [ 600, 700, 800, 900 ], against: %w[#ffffff])
      on_every_neutral = color_scale.first_step_reaching(described_class::MIN_CONTRAST, steps: [ 600, 700, 800, 900 ], against: %w[#ffffff #eef2f5])

      expect(on_white).to eq(600)
      expect(on_every_neutral).to eq(800)
    end

    it "passes over the 700 of a light teal for the text of its light pair" do
      color_scale = described_class.new("#14B8A6")

      step = color_scale.first_step_reaching(described_class::MIN_CONTRAST, steps: [ 700, 800, 900 ], against: [ color_scale.tokens.fetch(50) ])

      expect(step).to eq(900)
    end

    it "takes a lower minimum for a mark than for text" do
      color_scale = described_class.new("#E8493C")

      text_step = color_scale.first_step_reaching(described_class::MIN_CONTRAST, steps: [ 600, 700, 800, 900 ], against: %w[#ffffff #eef2f5])
      mark_step = color_scale.first_step_reaching(described_class::MIN_NON_TEXT_CONTRAST, steps: [ 600, 700, 800, 900 ], against: %w[#ffffff #eef2f5])

      expect(text_step).to eq(700)
      expect(mark_step).to eq(600)
    end

    it "falls back to the last step when no step reaches the minimum, instead of raising" do
      color_scale = described_class.new("#808080")

      step = color_scale.first_step_reaching(21, steps: [ 600, 700 ], against: %w[#ffffff])

      expect(step).to eq(700)
    end
  end
end
