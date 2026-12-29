require "rails_helper"

RSpec.describe "Onboarding live preview parity", type: :system, js: true do
  it "formats duration and price compactly the same way as Service::Duration/Price" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"

    durations = [ 40, 60, 90 ]
    prices = [ "50,00", "35,50", "1200,00", "" ]
    prices.zip(durations.cycle).each_with_index do |(price, duration), index|
      fill_in "Nome", with: "Serviço #{index}"
      fill_in "Duração", with: duration.to_s
      fill_in "Preço", with: price
      click_on "Adicionar à lista"

      card = all("[data-preview-card]").last
      expected_cents = Service::Price.parse(price)&.cents
      within(card) do
        expect(find("[data-preview-card-duration]").text).to eq(Service::Duration.compact_label(duration))
        expect(find("[data-preview-card-price]").text).to eq(Service::Price.compact_label(expected_cents))
      end
    end
  end

  it "summarizes the days the same way as WorkingHour::Summary" do
    owner = create(:user, :with_professional, tenant: create(:tenant, :onboarding))
    sign_in_owner(owner)
    emulate_desktop_screen(width: 1440)
    click_on "Começar"
    fill_in "Nome da marca", with: "Barbearia do Zé"
    click_on "Continuar"
    click_on "Pular por enquanto"
    click_on "Continuar"
    fill_in "Nome", with: "Corte"
    fill_in "Duração", with: "40"
    click_on "Continuar com 1 serviço"

    [ [ 1, 2, 3, 4, 5 ], [ 2, 4 ], [ 0, 6 ], [ 1, 2, 4, 5 ] ].each do |weekdays|
      WorkingHour::WEEKDAYS.each do |weekday|
        label = find("label", text: WorkingHour::WEEKDAY_NAMES[weekday].first(3), exact_text: true)
        checked = label.find("input", visible: :all).checked?
        label.click if checked != weekdays.include?(weekday)
      end
      fill_in "working_hours_opens_at", with: "09:00"
      fill_in "working_hours_closes_at", with: "18:00"

      expected = ActsAsTenant.without_tenant do
        WorkingHour::Summary.new(weekdays.map do |weekday|
          WorkingHour.new(weekday: weekday, opens_at: "09:00", closes_at: "18:00")
        end).showcase_line
      end

      expect(find("[data-preview-prompt]").text).to eq(expected)
    end
  end
end
