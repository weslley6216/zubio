require "rails_helper"

RSpec.describe Appointment::Labels do
  describe ".day_label" do
    it "names a day by its abbreviated weekday, day and month" do
      expect(described_class.day_label(Date.new(2026, 11, 10))).to eq("Ter, 10 nov")
    end
  end

  describe "#when_label" do
    it "tells when the appointment happens" do
      appointment = create(:appointment, starts_at: Time.zone.local(2026, 11, 10, 9, 45))

      expect(described_class.new(appointment).when_label).to eq("Ter, 10 nov · 09:45")
    end
  end

  describe "#subject_when" do
    it "tells when the appointment happens in subject-line shorthand" do
      appointment = create(:appointment, starts_at: Time.zone.local(2026, 9, 8, 9, 45))

      expect(described_class.new(appointment).subject_when).to eq("ter 8 set às 09:45")
    end
  end

  describe "#compact_duration_label" do
    it "tells a duration under the hour in minutes and when it ends" do
      appointment = create(:appointment, starts_at: Time.zone.local(2026, 11, 10, 9, 45))

      expect(described_class.new(appointment).compact_duration_label).to eq("45 min · termina 10:30")
    end

    it "abbreviates a duration past the hour and tells when it ends" do
      tenant = create(:tenant)
      service = create(:service, tenant: tenant, duration_minutes: 70)
      appointment = create(:appointment, tenant: tenant, service: service, starts_at: Time.zone.local(2026, 11, 17, 10, 0))

      expect(described_class.new(appointment).compact_duration_label).to eq("1h10 · termina 11:10")
    end
  end

  describe "#price_label" do
    it "shows the public price" do
      tenant = create(:tenant)
      service = create(:service, tenant: tenant, price_cents: 6_000)
      appointment = create(:appointment, tenant: tenant, service: service)

      expect(described_class.new(appointment).price_label).to eq("R$ 60,00")
    end

    it "hides a price the establishment keeps private" do
      tenant = create(:tenant)
      service = create(:service, :price_hidden, tenant: tenant, price_cents: 6_000)
      appointment = create(:appointment, tenant: tenant, service: service)

      expect(described_class.new(appointment).price_label).to eq("Sob consulta")
    end
  end
end
