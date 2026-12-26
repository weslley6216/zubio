require "rails_helper"

RSpec.describe Appointment::DayPeriods do
  describe "#periods" do
    it "classifies a slot right before noon as morning and right at noon as afternoon" do
      morning_slot = Time.zone.local(2026, 12, 16, 11, 59)
      afternoon_slot = Time.zone.local(2026, 12, 16, 12, 0)

      periods = described_class.new(slots: [ morning_slot, afternoon_slot ]).periods

      expect(periods.map(&:key)).to eq([ :morning, :afternoon ])
    end

    it "classifies a slot right before six in the evening as afternoon and right at six as evening" do
      afternoon_slot = Time.zone.local(2026, 12, 16, 17, 59)
      evening_slot = Time.zone.local(2026, 12, 16, 18, 0)

      periods = described_class.new(slots: [ afternoon_slot, evening_slot ]).periods

      expect(periods.map(&:key)).to eq([ :afternoon, :evening ])
    end

    it "counts only the free slots of a period, ignoring a taken slot in the same period" do
      free_slots = [ Time.zone.local(2026, 12, 16, 9, 0), Time.zone.local(2026, 12, 16, 9, 40), Time.zone.local(2026, 12, 16, 10, 20) ]
      taken_slot = Time.zone.local(2026, 12, 16, 11, 0)

      periods = described_class.new(slots: free_slots, taken_slots: [ taken_slot ]).periods

      expect(periods.first.count).to eq(3)
    end

    it "drops a period with no free slot, even with taken slots in it" do
      morning_free = Time.zone.local(2026, 12, 16, 9, 0)
      evening_taken = Time.zone.local(2026, 12, 16, 19, 0)

      periods = described_class.new(slots: [ morning_free ], taken_slots: [ evening_taken ]).periods

      expect(periods.map(&:key)).to eq([ :morning ])
    end

    it "keeps a period with at least one free slot, even one with a taken slot" do
      evening_free = Time.zone.local(2026, 12, 16, 19, 0)
      evening_taken = Time.zone.local(2026, 12, 16, 20, 0)

      periods = described_class.new(slots: [ evening_free ], taken_slots: [ evening_taken ]).periods

      expect(periods.map(&:key)).to eq([ :evening ])
    end

    it "keeps the taken slots of a period that has at least one free slot" do
      morning_free = Time.zone.local(2026, 12, 16, 9, 0)
      morning_taken = Time.zone.local(2026, 12, 16, 9, 40)

      periods = described_class.new(slots: [ morning_free ], taken_slots: [ morning_taken ]).periods

      expect(periods.first.taken).to eq([ morning_taken ])
    end

    it "orders the periods morning, afternoon, evening regardless of the input order" do
      evening = Time.zone.local(2026, 12, 16, 19, 0)
      morning = Time.zone.local(2026, 12, 16, 9, 0)
      afternoon = Time.zone.local(2026, 12, 16, 14, 0)

      periods = described_class.new(slots: [ evening, morning, afternoon ]).periods

      expect(periods.map(&:key)).to eq([ :morning, :afternoon, :evening ])
    end

    it "labels each period in Portuguese" do
      morning = Time.zone.local(2026, 12, 16, 9, 0)
      afternoon = Time.zone.local(2026, 12, 16, 14, 0)
      evening = Time.zone.local(2026, 12, 16, 19, 0)

      periods = described_class.new(slots: [ morning, afternoon, evening ]).periods

      expect(periods.map(&:label)).to eq([ "Manhã", "Tarde", "Noite" ])
    end
  end

  describe "#multiple?" do
    it "is false with a single period" do
      day_periods = described_class.new(slots: [ Time.zone.local(2026, 12, 16, 9, 0) ])

      expect(day_periods.multiple?).to be(false)
    end

    it "is true with two or more periods" do
      day_periods = described_class.new(slots: [ Time.zone.local(2026, 12, 16, 9, 0), Time.zone.local(2026, 12, 16, 14, 0) ])

      expect(day_periods.multiple?).to be(true)
    end
  end

  describe "#open_key" do
    it "returns the period of the given selected slot" do
      morning = Time.zone.local(2026, 12, 16, 9, 0)
      afternoon = Time.zone.local(2026, 12, 16, 14, 0)
      day_periods = described_class.new(slots: [ morning, afternoon ])

      expect(day_periods.open_key(afternoon)).to eq(:afternoon)
    end

    it "returns the first period's key when there is no selected slot" do
      morning = Time.zone.local(2026, 12, 16, 9, 0)
      afternoon = Time.zone.local(2026, 12, 16, 14, 0)
      day_periods = described_class.new(slots: [ morning, afternoon ])

      expect(day_periods.open_key(nil)).to eq(:morning)
    end

    it "falls back to the first period's key when the selected slot's period was dropped" do
      morning_free = Time.zone.local(2026, 12, 16, 9, 0)
      evening_taken = Time.zone.local(2026, 12, 16, 19, 0)
      day_periods = described_class.new(slots: [ morning_free ], taken_slots: [ evening_taken ])

      expect(day_periods.open_key(evening_taken)).to eq(:morning)
    end
  end
end
