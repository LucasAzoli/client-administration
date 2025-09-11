require 'rails_helper'

RSpec.describe "Commitments", type: :request do
  before do
    @user = create(:user)
    @session = @user.sessions.create!(user_agent: "RSpec Test", ip_address: "127.0.0.1")
    verifier = Rails.application.message_verifier("signed cookie")
    signed_value = verifier.generate(@session.id)
    @headers = { "Cookie" => "session_id=#{signed_value}" }
  end

  describe "GET /commitments" do
    it "returns http success" do
      get "/commitments", headers: @headers
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /commitments/:id" do
    let(:commitment) { create(:commitment) }

    it "returns http success" do
      get "/commitments/#{commitment.id}", headers: @headers
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /commitments/new" do
    it "returns http success" do
      get "/commitments/new", headers: @headers
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /commitments" do
    let(:valid_attributes) do
      {
        commitment: {
          name: 'Test Commitment',
          start_time: 1.hour.from_now,
          end_time: 2.hours.from_now
        }
      }
    end

    it "creates a new commitment" do
      expect {
        post "/commitments", params: valid_attributes, headers: @headers
      }.to change(Commitment, :count).by(1)
    end

    it "redirects to the created commitment" do
      post "/commitments", params: valid_attributes, headers: @headers
      expect(response).to redirect_to(Commitment.last)
    end
  end

  describe "GET /commitments/:id/edit" do
    let(:commitment) { create(:commitment) }

    it "returns http success" do
      get "/commitments/#{commitment.id}/edit", headers: @headers
      expect(response).to have_http_status(:success)
    end
  end

  describe "PUT /commitments/:id" do
    let(:commitment) { create(:commitment) }
    let(:valid_attributes) do
      {
        commitment: {
          name: 'Updated Commitment',
          start_time: commitment.start_time,
          end_time: commitment.end_time
        }
      }
    end

    it "updates the commitment" do
      put "/commitments/#{commitment.id}", params: valid_attributes, headers: @headers
      commitment.reload
      expect(commitment.name).to eq('Updated Commitment')
    end

    it "redirects to the commitment" do
      put "/commitments/#{commitment.id}", params: valid_attributes, headers: @headers
      expect(response).to redirect_to(commitment)
    end
  end

  describe "DELETE /commitments/:id" do
    let!(:commitment) { create(:commitment) }

    it "destroys the commitment" do
      expect {
        delete "/commitments/#{commitment.id}", headers: @headers
      }.to change(Commitment, :count).by(-1)
    end

    it "redirects to commitments index" do
      delete "/commitments/#{commitment.id}", headers: @headers
      expect(response).to redirect_to(commitments_url)
    end
  end
end

