require "rails_helper"

RSpec.describe Branding::LogoFrame do
  it "normalizes a well-formed JSON string into coerced, clamped floats with a hex background" do
    frame = described_class.normalize('{"scale":2.5,"x":0.3,"y":-0.2,"bg":"#0e1a24"}')

    expect(frame).to eq({ "scale" => 2.5, "x" => 0.3, "y" => -0.2, "bg" => "#0e1a24" })
  end

  it "clamps scale to at least 1 and drops a non-hex background and unknown keys" do
    frame = described_class.normalize('{"scale":0.2,"x":9,"evil":"</script>","bg":"red; x:1"}')

    expect(frame).to eq({ "scale" => 1.0, "x" => 1.0, "y" => 0.0 })
  end

  it "returns an empty hash for blank or unparseable input" do
    expect(described_class.normalize(nil)).to eq({})
    expect(described_class.normalize("")).to eq({})
    expect(described_class.normalize("not json")).to eq({})
  end

  it "accepts an already-normalized hash idempotently" do
    frame = described_class.normalize({ "scale" => 2.0, "x" => 0.0, "y" => 0.0 })

    expect(frame).to eq({ "scale" => 2.0, "x" => 0.0, "y" => 0.0 })
  end
end
