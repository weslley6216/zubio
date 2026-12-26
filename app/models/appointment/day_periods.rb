class Appointment::DayPeriods
  LABELS = { morning: "Manhã", afternoon: "Tarde", evening: "Noite" }.freeze
  ORDER = LABELS.keys.freeze

  Period = Data.define(:key, :label, :free, :taken, :count)
  private_constant :Period

  def initialize(slots:, taken_slots: [])
    @slots = slots
    @taken_slots = taken_slots
  end

  def periods
    @periods ||= ORDER.filter_map { |key| build_period(key) }
  end

  def multiple? = periods.size > 1

  def open_key(selected = nil)
    periods.find { |period| period.free.include?(selected) || period.taken.include?(selected) }&.key || periods.first&.key
  end

  private

  def build_period(key)
    free = @slots.select { |slot| period_of(slot) == key }.sort
    return nil if free.empty?

    taken = @taken_slots.select { |slot| period_of(slot) == key }.sort
    Period.new(key: key, label: LABELS.fetch(key), free: free, taken: taken, count: free.size)
  end

  def period_of(slot)
    case slot.hour
    when 0...12 then :morning
    when 12...18 then :afternoon
    else :evening
    end
  end
end
