require "rails_helper"

RSpec.describe "Production image" do
  it "silences the Thruster request log, which writes the query string without redacting tokens" do
    dockerfile = Rails.root.join("Dockerfile").read

    expect(dockerfile).to match(/^CMD \["\.\/bin\/thrust"/)
    expect(dockerfile).to match(/^\s+LOG_REQUESTS="false"/)
  end
end
