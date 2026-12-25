module DayStrip
  CONNECTED = "Boolean(window.Stimulus?.getControllerForElementAndIdentifier(document.querySelector('[data-day-selector]'), 'day-selector'))".freeze
  SCROLL = "const strip = document.querySelector('[data-day-selector]'); strip.scrollLeft = ".freeze

  def scroll_day_strip(distance)
    wait_until { page.evaluate_script(CONNECTED) }
    page.execute_script("#{SCROLL}#{distance}")
  end
end

RSpec.configure do |config|
  config.include DayStrip, type: :system
end
