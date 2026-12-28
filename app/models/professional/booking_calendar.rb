class Professional::BookingCalendar
  def initialize(professional:, service:, day: nil, selected_slot: nil, requested_slot: nil)
    @professional = professional
    @service = service
    @day = day
    @selected_slot = selected_slot
    @requested_slot = requested_slot
  end

  def published? = availability.schedule_published?

  def chosen_day
    @chosen_day ||= compute_chosen_day
  end

  def schedule_attributes
    {
      days: Appointment.booking_window.to_a, reasons: reasons, selected_day: chosen_day,
      slots: slots.fetch(chosen_day), taken_slots: taken_slots.fetch(chosen_day), reason: reasons.fetch(chosen_day)
    }
  end

  def screen_attributes
    resolved, taken = full_slot

    schedule_attributes.merge(selected_slot: resolved, slot_taken: taken)
  end

  def grid_attributes
    {
      slots: slots.fetch(chosen_day), taken_slots: taken_slots.fetch(chosen_day),
      reason: reasons.fetch(chosen_day), selected_slot: resolved_simple
    }
  end

  def race_attributes(moment)
    day = moment.to_date
    one_day = Professional::Availability.new(professional: @professional, service: @service, dates: day..day)

    {
      selected_day: day, slots: one_day.slots_by_date.fetch(day), taken_slots: one_day.taken_slots_by_date.fetch(day),
      nearest: one_day.nearest_free(moment), lost_time: moment
    }
  end

  private

  def compute_chosen_day
    requested = parsed_day
    return requested if requested && reasons.key?(requested)

    reasons.find { |_date, reason| reason == :bookable }&.first || Appointment.booking_window.first
  end

  def availability
    @availability ||= Professional::Availability.new(professional: @professional, service: @service, dates: Appointment.booking_window)
  end

  def reasons = @reasons ||= availability.reasons_by_date

  def slots = @slots ||= availability.slots_by_date

  def taken_slots = @taken_slots ||= availability.taken_slots_by_date

  def parsed_day
    return @day if @day.is_a?(Date)

    Date.iso8601(@day.to_s)
  rescue ArgumentError
    nil
  end

  def resolved_simple
    @selected_slot if @selected_slot && @selected_slot.to_date == chosen_day
  end

  def full_slot
    @full_slot ||= begin
      resolved = resolved_simple
      taken = false

      if @requested_slot && @requested_slot.to_date == chosen_day
        if slots.fetch(chosen_day).include?(@requested_slot)
          resolved = @requested_slot
        elsif taken_slots.fetch(chosen_day).include?(@requested_slot)
          resolved = availability.nearest_free(@requested_slot)
          taken = true
        end
      end

      [ resolved, taken ]
    end
  end
end
