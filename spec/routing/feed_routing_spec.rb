require "rails_helper"

RSpec.describe "Feed routing", type: :routing do
  it "routes /feed to movies#feed" do
    expect(get: "/feed").to route_to("movies#feed")
  end
end
