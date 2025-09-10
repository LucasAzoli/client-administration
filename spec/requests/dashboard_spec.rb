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

    it "shows login button when user is not authenticated" do
      get "/"
      
      expect(response.body).to include("Login")
      expect(response.body).not_to include("Logout")
    end

    it "shows logout button when user is authenticated" do
      user = create(:user)
      session = user.sessions.create!(user_agent: "RSpec", ip_address: "127.0.0.1")
      
      verifier = Rails.application.message_verifier("signed cookie")
      signed_value = verifier.generate(session.id)
      get "/", headers: { "Cookie" => "session_id=#{signed_value}" }
      
      expect(response.body).to include("Logout")
      expect(response.body).not_to include("Login")
    end
  end
end
