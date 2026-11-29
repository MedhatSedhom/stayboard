require "rails_helper"

RSpec.describe "API v1", type: :request do
  let!(:token) { ApiClient.issue!(name: "spec").last }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }
  let!(:unit) { create(:unit, capacity: 4) }
  let(:check_in) { Date.new(2030, 6, 3) }

  it "rejects requests without a valid token" do
    get "/api/v1/availability", params: { check_in:, check_out: check_in + 2 }
    expect(response).to have_http_status(:unauthorized)
  end

  describe "GET /api/v1/availability" do
    it "lists free units with a price quote" do
      get "/api/v1/availability", params: { check_in:, check_out: check_in + 3, guests: 2 }, headers: headers
      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["units"].map { _1["id"] }).to eq([ unit.id ])
      expect(body["units"].first.dig("quote", "total_cents")).to eq(34_500)
    end

    it "excludes booked units and units that are too small" do
      create(:booking, unit:, check_in:, check_out: check_in + 3)
      small = create(:unit, capacity: 2)
      get "/api/v1/availability", params: { check_in:, check_out: check_in + 3, guests: 3 }, headers: headers
      ids = response.parsed_body["units"].map { _1["id"] }
      expect(ids).not_to include(unit.id, small.id)
    end

    it "returns 400 for a malformed date" do
      get "/api/v1/availability", params: { check_in: "nope", check_out: "2030-01-01" }, headers: headers
      expect(response).to have_http_status(:bad_request)
    end
  end

  describe "POST /api/v1/bookings" do
    let(:payload) do
      { booking: { unit_id: unit.id, check_in:, check_out: check_in + 3, guests_count: 2,
                   guest: { first_name: "Sam", last_name: "Doe", email: "Sam@Example.com" } } }
    end

    it "creates a booking and reuses guests by email" do
      post "/api/v1/bookings", params: payload, headers: headers
      expect(response).to have_http_status(:created)
      expect(response.parsed_body).to include("status" => "pending", "total_cents" => 34_500)
      expect(Guest.last.email).to eq("sam@example.com")

      payload[:booking][:check_in] = check_in + 10
      payload[:booking][:check_out] = check_in + 12
      expect { post "/api/v1/bookings", params: payload, headers: headers }.not_to change(Guest, :count)
    end

    it "returns 422 when the unit is taken" do
      create(:booking, unit:, check_in:, check_out: check_in + 3)
      post "/api/v1/bookings", params: payload, headers: headers
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("Unit is already booked for these dates")
    end
  end

  describe "booking lookup and cancel" do
    let!(:booking) { create(:booking, unit:) }

    it "shows a booking by reference" do
      get "/api/v1/bookings/#{booking.reference}", headers: headers
      expect(response.parsed_body["reference"]).to eq(booking.reference)
    end

    it "returns 404 for unknown references" do
      get "/api/v1/bookings/SB-NOPE", headers: headers
      expect(response).to have_http_status(:not_found)
    end

    it "cancels a booking" do
      delete "/api/v1/bookings/#{booking.reference}/cancel", headers: headers
      expect(booking.reload.status).to eq("cancelled")
    end
  end
end
