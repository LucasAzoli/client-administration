require "rails_helper"

RSpec.describe DashboardController, type: :request do
  describe "GET /dashboard" do
    it "returns success and includes stats in the response body" do
      create(:client, phone: "12345678910", state: "SP")
      create(:client, phone: "12345678910", state: "RJ")
      create(:client, phone: "12345678911", state: "SP")

      get "/"

      expect(response).to have_http_status(:ok)

      expect(response.body).to include("Clients public dashboard")
      expect(response.body).to include("Total registered clients")
      expect(response.body).to include("3")
    end

    it "handles empty database" do
      get "/"

      expect(response.body).to include("Total registered clients")
      expect(response.body).to include("0")
    end
  end
end
