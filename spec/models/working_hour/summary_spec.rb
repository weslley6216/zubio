require "rails_helper"

RSpec.describe WorkingHour::Summary do
  describe "#weekdays_label" do
    it "bands a contiguous run as first to last" do
      summary = described_class.new((2..6).map { |weekday| build(:working_hour, weekday: weekday) })

      expect(summary.weekdays_label).to eq("Ter a Sáb")
    end

    it "bands the whole week from Sunday to Saturday" do
      summary = described_class.new((0..6).map { |weekday| build(:working_hour, weekday: weekday) })

      expect(summary.weekdays_label).to eq("Dom a Sáb")
    end

    it "names a single day on its own" do
      summary = described_class.new([ build(:working_hour, weekday: 1) ])

      expect(summary.weekdays_label).to eq("Seg")
    end

    it "enumerates the days when there is a gap" do
      summary = described_class.new([ build(:working_hour, weekday: 2), build(:working_hour, weekday: 4), build(:working_hour, weekday: 6) ])

      expect(summary.weekdays_label).to eq("Ter, Qui, Sáb")
    end

    it "bands a run that wraps past Sunday" do
      summary = described_class.new([ 2, 3, 4, 5, 6, 0 ].map { |weekday| build(:working_hour, weekday: weekday) })

      expect(summary.weekdays_label).to eq("Ter a Dom")
    end

    it "bands the long run before a gap and enumerates the short tail" do
      summary = described_class.new([ 1, 2, 3, 5, 6 ].map { |weekday| build(:working_hour, weekday: weekday) })

      expect(summary.weekdays_label).to eq("Seg a Qua, Sex, Sáb")
    end

    it "bands a three-day run that wraps past Sunday" do
      summary = described_class.new([ 5, 6, 0 ].map { |weekday| build(:working_hour, weekday: weekday) })

      expect(summary.weekdays_label).to eq("Sex a Dom")
    end

    it "enumerates a two-day run that wraps past Sunday" do
      summary = described_class.new([ 6, 0 ].map { |weekday| build(:working_hour, weekday: weekday) })

      expect(summary.weekdays_label).to eq("Sáb, Dom")
    end
  end

  describe "#hours_label" do
    it "bands the opening and closing time with an en dash and no spaces" do
      summary = described_class.new([ build(:working_hour, weekday: 2, opens_at: "09:00", closes_at: "18:00") ])

      expect(summary.hours_label).to eq("09:00–18:00")
    end

    it "spans the whole day across a lunch break split into two segments" do
      summary = described_class.new([ build(:working_hour, weekday: 2, opens_at: "09:00", closes_at: "12:00"), build(:working_hour, weekday: 2, opens_at: "14:00", closes_at: "18:00") ])

      expect(summary.hours_label).to eq("09:00–18:00")
    end
  end

  describe "#day_bands" do
    it "joins the two bands around a lunch break with the middle dot" do
      summary = described_class.new([ build(:working_hour, weekday: 2, opens_at: "09:00", closes_at: "12:00"), build(:working_hour, weekday: 2, opens_at: "14:00", closes_at: "18:00") ])

      expect(summary.day_bands).to eq("09:00–12:00 · 14:00–18:00")
    end

    it "shows a single band when the day has no break" do
      summary = described_class.new([ build(:working_hour, weekday: 2, opens_at: "09:00", closes_at: "18:00") ])

      expect(summary.day_bands).to eq("09:00–18:00")
    end

    it "says nothing for an empty week" do
      summary = described_class.new([])

      expect(summary.day_bands).to eq("")
    end
  end

  describe "#showcase_line" do
    it "joins the weekday band and the hours with a middle dot" do
      summary = described_class.new((2..6).map { |weekday| build(:working_hour, weekday: weekday, opens_at: "09:00", closes_at: "18:00") })

      expect(summary.showcase_line).to eq("Ter a Sáb · 09:00–18:00")
    end

    it "falls back to the attendance count when the days do not share the same hours" do
      summary = described_class.new([ build(:working_hour, weekday: 2, opens_at: "09:00", closes_at: "18:00"), build(:working_hour, weekday: 3, opens_at: "10:00", closes_at: "16:00") ])

      expect(summary.showcase_line).to eq("2 dias de atendimento")
    end

    it "has no line when nothing is scheduled" do
      expect(described_class.new([]).showcase_line).to be_nil
    end

    it "keeps the longest combination of uniform-hour days within the length limit" do
      combinations = (1..WorkingHour::WEEKDAYS.length).flat_map { |size| WorkingHour::WEEKDAYS.combination(size).to_a }

      longest = combinations.map do |weekdays|
        described_class.new(weekdays.map { |weekday| build(:working_hour, weekday: weekday, opens_at: "09:00", closes_at: "18:00") }).showcase_line
      end.max_by(&:length)

      expect(longest.length).to be <= described_class::MAX_SHOWCASE_LENGTH
    end
  end

  describe "#line" do
    it "bands weekdays and hours when every attended day shares the same envelope" do
      summary = described_class.new((2..6).map { |weekday| build(:working_hour, weekday: weekday) })

      expect(summary.line).to eq("Ter a Sáb, 09:00–18:00")
    end

    it "keeps the shared envelope when a day is split by a lunch break" do
      summary = described_class.new([ build(:working_hour, weekday: 2, opens_at: "09:00", closes_at: "12:00"), build(:working_hour, weekday: 2, opens_at: "14:00", closes_at: "18:00"), build(:working_hour, weekday: 3, opens_at: "09:00", closes_at: "18:00") ])

      expect(summary.line).to eq("Ter, Qua, 09:00–18:00")
    end

    it "falls back to a count when the days keep different hours" do
      summary = described_class.new([ build(:working_hour, weekday: 2, opens_at: "09:00", closes_at: "18:00"), build(:working_hour, weekday: 4, opens_at: "10:00", closes_at: "16:00"), build(:working_hour, weekday: 6, opens_at: "08:00", closes_at: "12:00") ])

      expect(summary.line).to eq("3 dias de atendimento")
    end

    it "names a lone day with its own hours" do
      summary = described_class.new([ build(:working_hour, weekday: 2, opens_at: "09:00", closes_at: "12:00") ])

      expect(summary.line).to eq("Ter, 09:00–12:00")
    end

    it "says nothing is defined for an empty week" do
      summary = described_class.new([])

      expect(summary.line).to eq(WorkingHour::Summary::NO_HOURS)
    end
  end
end
