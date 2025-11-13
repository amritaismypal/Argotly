require "rails_helper"

RSpec.describe "Feed routing", type: :routing do
  it "routes /feed to posts#feed" do
    expect(get: "/feed").to route_to("posts#feed")
  end
end
