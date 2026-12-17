require "rails_helper"

RSpec.describe Components::Owner::WorkingHours::Fields, type: :component do
  it "draws the seven weekday chips and no all-days chip in the grid" do
    document = Nokogiri::HTML5.fragment(described_class.new.call)
    grid = document.at_css("[data-weekday-chips]")

    expect(grid.css("label").map { |label| label.text.strip }).to contain_exactly("Dom", "Seg", "Ter", "Qua", "Qui", "Sex", "Sáb")
    expect(grid.css(%(button[data-action="onboarding#applyShortcut"]))).to be_empty
  end

  it "offers the Seg a Sex, Ter a Sáb and Todos shortcuts with their weekday sets" do
    document = Nokogiri::HTML5.fragment(described_class.new.call)
    shortcuts = document.css(%(button[data-action="onboarding#applyShortcut"]))

    expect(shortcuts.map { |button| button.text.strip }).to eq([ "Seg a Sex", "Ter a Sáb", "Todos" ])
    expect(shortcuts.map { |button| button["data-weekdays"] }).to eq([ "1,2,3,4,5", "2,3,4,5,6", "0,1,2,3,4,5,6" ])
  end

  it "counts the days in a target the client updates" do
    html = described_class.new.call

    expect(html).to include(%(data-onboarding-target="dayCount"))
  end

  it "lays the lunch fields out like the range, joined by 'até'" do
    document = Nokogiri::HTML5.fragment(described_class.new.call)
    break_fields = document.at_css(%([data-onboarding-target="break"]))

    expect(break_fields.css(%(input[type="time"])).size).to eq(2)
    expect(break_fields.at_css("span").text).to eq(Components::Owner::WorkingHours::Fields::RANGE_JOINER)
    expect(document.at_css(%([data-onboarding-target="breakSummary"]))).to be_nil
    expect(document.css(%([data-action*="revealBreak"]))).to be_empty
    expect(document.css(%([data-action*="summarizeBreak"]))).to be_empty
  end

  it "legends the lunch break" do
    html = described_class.new.call

    expect(html).to include(Components::Owner::WorkingHours::Fields::BREAK_LEGEND)
  end

  it "keeps the lunch fields hidden until the break is filled" do
    without_schedule = Nokogiri::HTML5.fragment(described_class.new.call)
    schedule = Onboarding::Schedule.new(weekdays: [ 2 ], opens_at: "09:00", closes_at: "18:00", break_starts_at: "12:00", break_ends_at: "14:00")
    with_break = Nokogiri::HTML5.fragment(described_class.new(schedule: schedule).call)

    expect(without_schedule.at_css(%([data-onboarding-target="break"]))["hidden"]).not_to be_nil
    expect(with_break.at_css(%([data-onboarding-target="break"]))["hidden"]).to be_nil
  end

  it "pre-renders the hidden anticipation messages the client reveals" do
    document = Nokogiri::HTML5.fragment(described_class.new.call)
    weekdays_error = document.at_css(%([data-onboarding-target="weekdaysError"]))
    break_inverted_error = document.at_css(%([data-onboarding-target="breakInvertedError"]))
    break_bounds_error = document.at_css(%([data-onboarding-target="breakBoundsError"]))

    expect(weekdays_error.text).to eq(Onboarding::Schedule::NO_WEEKDAY_MESSAGE)
    expect(weekdays_error["hidden"]).not_to be_nil
    expect(break_inverted_error.text).to eq(Onboarding::Schedule::BREAK_INVERTED_MESSAGE)
    expect(break_inverted_error["hidden"]).not_to be_nil
    expect(break_bounds_error.text).to eq(Onboarding::Schedule::BREAK_OUT_OF_BOUNDS_MESSAGE)
    expect(break_bounds_error["hidden"]).not_to be_nil
  end

  it "keeps the lunch toggle inside the schedule card" do
    document = Nokogiri::HTML5.fragment(described_class.new.call)
    card = document.at_css("[data-schedule-card]")

    expect(card.at_css("#working_hours_opens_at")).not_to be_nil
    expect(card.at_css(%([data-onboarding-target="breakToggle"]))).not_to be_nil
  end

  it "gives the schedule fields a stable id" do
    html = described_class.new.call

    expect(html).to include(%(id="working_hours_opens_at"))
    expect(html).to include(%(id="working_hours_closes_at"))
    expect(html).to include(%(id="working_hours_break_starts_at"))
    expect(html).to include(%(id="working_hours_break_ends_at"))
  end

  it "marks the answered days and fills the range and lunch values on refill" do
    schedule = Onboarding::Schedule.new(weekdays: [ 2, 3 ], opens_at: "09:00", closes_at: "18:00", break_starts_at: "12:00", break_ends_at: "14:00")

    document = Nokogiri::HTML5.fragment(described_class.new(schedule: schedule).call)

    expect(document.css(%(input[name="working_hours[weekdays][]"][checked])).map { |node| node["value"] }).to contain_exactly("2", "3")
    expect(document.at_css("#working_hours_opens_at")["value"]).to eq("09:00")
    expect(document.at_css("#working_hours_closes_at")["value"]).to eq("18:00")
    expect(document.at_css("#working_hours_break_starts_at")["value"]).to eq("12:00")
  end

  it "renders the closing-time error next to the range on refill" do
    schedule = Onboarding::Schedule.new(weekdays: [ 2 ], opens_at: "09:00", closes_at: "")
    schedule.errors.add(:closes_at, "não pode ficar em branco")

    html = described_class.new(schedule: schedule).call

    expect(html).to include("não pode ficar em branco")
  end

  it "renders the lunch error next to the break fields on refill" do
    schedule = Onboarding::Schedule.new(weekdays: [ 2 ], opens_at: "09:00", closes_at: "18:00", break_starts_at: "14:00", break_ends_at: "12:00")
    schedule.errors.add(:break_ends_at, Onboarding::Schedule::BREAK_INVERTED_MESSAGE)

    document = Nokogiri::HTML5.fragment(described_class.new(schedule: schedule).call)

    expect(document.at_css("[data-schedule-card] [data-onboarding-target='breakInvertedError']")["hidden"]).to be_nil
    expect(document.at_css("[data-schedule-card] [data-onboarding-target='breakBoundsError']")["hidden"]).not_to be_nil
  end

  it "renders no day marked and no values without a schedule" do
    document = Nokogiri::HTML5.fragment(described_class.new.call)

    expect(document.css(%(input[name="working_hours[weekdays][]"][checked]))).to be_empty
    expect(document.at_css("#working_hours_opens_at")["value"]).to be_nil
  end

  it "centers the schedule time text and styles the range label as an eyebrow" do
    document = Nokogiri::HTML5.fragment(described_class.new.call)

    expect(document.at_css("#working_hours_opens_at")["class"]).to include("text-center")
    expect(document.css("span").find { |node| node.text == described_class::RANGE_LABEL }["class"]).to include(Components::Form::Styles::SECTION_LABEL)
  end
end
