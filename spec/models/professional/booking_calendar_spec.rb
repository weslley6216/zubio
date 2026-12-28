require "rails_helper"

RSpec.describe Professional::BookingCalendar, type: :model do
  describe "#chosen_day" do
    it "chooses the requested day when it is in the window" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      monday = Date.current.next_week(:monday)
      second_tuesday = monday + 8
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

      chosen = travel_to(monday) { ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: second_tuesday.iso8601).chosen_day } }

      expect(chosen).to eq(second_tuesday)
    end

    it "falls back to the first bookable day in the window when the requested day does not parse" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      monday = Date.current.next_week(:monday)
      tuesday = monday + 1
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

      chosen = travel_to(monday) { ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: "2026-13-45").chosen_day } }

      expect(chosen).to eq(tuesday)
    end

    it "accepts a Date as the requested day" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      monday = Date.current.next_week(:monday)
      second_tuesday = monday + 8
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

      chosen = travel_to(monday) { ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: second_tuesday).chosen_day } }

      expect(chosen).to eq(second_tuesday)
    end

    it "treats a blank requested day as no day at all" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      monday = Date.current.next_week(:monday)
      tuesday = monday + 1
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

      chosen = travel_to(monday) { ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: "").chosen_day } }

      expect(chosen).to eq(tuesday)
    end

    it "falls back to the first bookable day when the requested day is past the end of the window" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      monday = Date.current.next_week(:monday)
      tuesday = monday + 1
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      after_window = monday + Appointment::WINDOW_DAYS

      chosen = travel_to(monday) { ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: after_window).chosen_day } }

      expect(chosen).to eq(tuesday)
    end

    it "falls back to the first day of the window when nothing is bookable" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      monday = Date.current.next_week(:monday)

      chosen = travel_to(monday) { ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: nil).chosen_day } }

      expect(chosen).to eq(monday)
    end
  end

  describe "#published?" do
    it "is false without any working hour" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)

      published = ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service).published? }

      expect(published).to be(false)
    end

    it "is true once a working hour exists" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

      published = ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service).published? }

      expect(published).to be(true)
    end
  end

  describe "#schedule_attributes" do
    it "returns the six schedule attributes for the chosen day" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      nine = tuesday.in_time_zone.change(hour: 9)

      attributes = ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: tuesday).schedule_attributes }

      expect(attributes.keys).to contain_exactly(:days, :reasons, :selected_day, :slots, :taken_slots, :reason)
      expect(attributes[:selected_day]).to eq(tuesday)
      expect(attributes[:slots]).to eq([ nine, nine + 45.minutes, nine + 90.minutes, nine + 135.minutes ])
      expect(attributes[:reason]).to eq(:bookable)
    end
  end

  describe "#grid_attributes" do
    it "preserves the selected slot when it falls on the chosen day" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      nine = tuesday.in_time_zone.change(hour: 9)

      attributes = ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: tuesday, selected_slot: nine).grid_attributes }

      expect(attributes[:selected_slot]).to eq(nine)
    end

    it "drops the selected slot when it falls on another day" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      wednesday = tuesday + 1
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      nine_on_wednesday = wednesday.in_time_zone.change(hour: 9)

      attributes = ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: tuesday, selected_slot: nine_on_wednesday).grid_attributes }

      expect(attributes[:selected_slot]).to be_nil
    end

    it "does not count another tenant's appointment among the taken slots" do
      ze = create(:tenant, name: "Barbearia do Zé")
      ze_professional = create(:professional, tenant: ze)
      ze_service = create(:service, tenant: ze, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: ze, professional: ze_professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      nine = tuesday.in_time_zone.change(hour: 9)
      create(:appointment, tenant: ze, professional: ze_professional, service: ze_service, starts_at: nine)
      aurora = create(:tenant, name: "Estúdio Aurora")
      aurora_professional = create(:professional, tenant: aurora)
      aurora_service = create(:service, tenant: aurora, duration_minutes: 45)
      create(:working_hour, tenant: aurora, professional: aurora_professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")

      taken = ActsAsTenant.with_tenant(aurora) { described_class.new(professional: aurora_professional, service: aurora_service, day: tuesday).grid_attributes[:taken_slots] }

      expect(taken).not_to include(nine)
    end

    it "counts the tenant's own appointment among the taken slots" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      nine = tuesday.in_time_zone.change(hour: 9)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: nine)

      taken = ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: tuesday).grid_attributes[:taken_slots] }

      expect(taken).to include(nine)
    end
  end

  describe "#screen_attributes" do
    it "selects a free requested slot" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      nine = tuesday.in_time_zone.change(hour: 9)

      attributes = ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: tuesday, requested_slot: nine).screen_attributes }

      expect(attributes[:selected_slot]).to eq(nine)
      expect(attributes[:slot_taken]).to be(false)
    end

    it "swaps a taken requested slot for the nearest free one and marks it taken" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      nine = tuesday.in_time_zone.change(hour: 9)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: nine)

      attributes = ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service, day: tuesday, requested_slot: nine).screen_attributes }

      expect(attributes[:selected_slot]).to eq(nine + 45.minutes)
      expect(attributes[:slot_taken]).to be(true)
    end
  end

  describe "#race_attributes" do
    it "returns the day's slots, the taken ones and the nearest free slot" do
      tenant = create(:tenant)
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, duration_minutes: 45)
      tuesday = Date.current.next_week(:tuesday)
      create(:working_hour, tenant: tenant, professional: professional, weekday: 2, opens_at: "09:00", closes_at: "12:00")
      nine = tuesday.in_time_zone.change(hour: 9)
      create(:appointment, tenant: tenant, professional: professional, service: service, starts_at: nine)

      attributes = ActsAsTenant.with_tenant(tenant) { described_class.new(professional: professional, service: service).race_attributes(nine) }

      expect(attributes[:selected_day]).to eq(tuesday)
      expect(attributes[:slots]).to eq([ nine + 45.minutes, nine + 90.minutes, nine + 135.minutes ])
      expect(attributes[:taken_slots]).to include(nine)
      expect(attributes[:nearest]).to eq(nine + 45.minutes)
      expect(attributes[:lost_time]).to eq(nine)
    end
  end
end
