require "rails_helper"

RSpec.describe "Platform app icons", type: :request do
  it "serves the Zubio emblem at /icon.svg, not the sample red circle" do
    get "/icon.svg"

    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("image/svg+xml")
    expect(response.body).to include("#4F46E5")
    expect(response.body).not_to include("red")
  end

  it "serves a full-bleed Zubio emblem at /icon.png, not the sample red circle" do
    get "/icon.png"

    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("image/png")

    image = Vips::Image.new_from_buffer(response.body, "")
    expect(image.size).to eq([ 512, 512 ])
    expect(image.getpoint(0, 0).first(3).map(&:to_i)).to eq([ 79, 70, 229 ])
  end
end
