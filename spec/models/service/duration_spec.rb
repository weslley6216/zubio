require "rails_helper"

RSpec.describe Service::Duration do
  describe ".label" do
    {
      5 => "5 min",
      30 => "30 min",
      45 => "45 min",
      60 => "1 h",
      90 => "1 h 30 min",
      120 => "2 h",
      480 => "8 h"
    }.each do |minutes, label|
      it "formats #{minutes} minutes as #{label.inspect}" do
        expect(described_class.label(minutes)).to eq(label)
      end
    end
  end

  describe ".compact_label" do
    { 15 => "15 min", 40 => "40 min", 60 => "1h", 70 => "1h10", 125 => "2h05" }.each do |minutes, label|
      it "abbreviates #{minutes} minutes as #{label.inspect}" do
        expect(described_class.compact_label(minutes)).to eq(label)
      end
    end
  end

  describe ".minutes_label" do
    { 45 => "45 min", 120 => "120 min" }.each do |minutes, label|
      it "spells #{minutes} minutes as #{label.inspect}" do
        expect(described_class.minutes_label(minutes)).to eq(label)
      end
    end
  end

  describe ".band" do
    {
      [ 30 ] => "30 min",
      [ 25, 50 ] => "25 a 50 min",
      [ 50, 25 ] => "25 a 50 min",
      [ 30, 60 ] => "30 min a 1 h",
      [ 60, 90 ] => "1 h a 1 h 30 min"
    }.each do |minutes, band|
      it "bands #{minutes.inspect} as #{band.inspect}" do
        expect(described_class.band(minutes)).to eq(band)
      end
    end

    it "bands an empty list as the empty string" do
      expect(described_class.band([])).to eq("")
    end
  end
end
