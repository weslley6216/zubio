class Onboarding::Schedule
  include ActiveModel::Model

  NO_WEEKDAY_MESSAGE = "marque ao menos um dia".freeze
  BREAK_INVERTED_MESSAGE = "o intervalo precisa terminar depois de começar".freeze
  BREAK_OUT_OF_BOUNDS_MESSAGE = "o intervalo precisa caber dentro do expediente".freeze
  DEFAULT_OPENS_AT = "09:00".freeze
  DEFAULT_CLOSES_AT = "18:00".freeze

  attr_accessor :professional, :weekdays, :opens_at, :closes_at, :break_starts_at, :break_ends_at

  def self.starting_point
    new(opens_at: DEFAULT_OPENS_AT, closes_at: DEFAULT_CLOSES_AT)
  end

  validate :at_least_one_weekday
  validate :hours_follow_working_hour_rules
  validate :break_fits_the_working_day

  def marked?(weekday) = Array(weekdays).include?(weekday)

  def schedule_attributes
    { weekdays: weekdays, opens_at: opens_at, closes_at: closes_at, break_starts_at: break_starts_at, break_ends_at: break_ends_at }
  end

  private

  def at_least_one_weekday
    errors.add(:weekdays, NO_WEEKDAY_MESSAGE) if weekdays.blank?
  end

  def hours_follow_working_hour_rules
    return if weekdays.blank?

    checked_ranges.each do |from, to|
      candidate = WorkingHour.new(professional: professional, weekday: WorkingHour::WEEKDAYS.first, opens_at: from, closes_at: to)
      next if candidate.valid?

      candidate.errors.each { |error| errors.add(error.attribute, error.message) unless errors.added?(error.attribute, error.message) }
    end
  end

  def break_fits_the_working_day
    case break_violation
    when WorkingHour::BREAK_INVERTED then errors.add(:break_ends_at, BREAK_INVERTED_MESSAGE)
    when WorkingHour::BREAK_OUT_OF_BOUNDS then errors.add(:break_ends_at, BREAK_OUT_OF_BOUNDS_MESSAGE) unless errors.include?(:closes_at)
    end
  end

  def checked_ranges
    return [ [ opens_at, closes_at ] ] if break_violation

    WorkingHour.day_segments(opens_at, closes_at, break_starts_at, break_ends_at)
  end

  def break_violation = WorkingHour.break_violation(opens_at, closes_at, break_starts_at, break_ends_at)
end
