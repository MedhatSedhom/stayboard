require "rails_helper"

RSpec.describe "Web UI", type: :request do
  let!(:booking) { create(:booking, check_in: Date.current, check_out: Date.current + 2) }

  it "renders the dashboard, properties and bookings pages" do
    get root_path
    expect(response.body).to include("Arrivals today")
    get property_path(booking.unit.property)
    expect(response.body).to include(booking.unit.name)
    get bookings_path(status: "pending")
    expect(response.body).to include(booking.reference)
  end

  it "creates a booking from the form" do
    unit = create(:unit)
    expect do
      post bookings_path, params: {
        booking: { unit_id: unit.id, check_in: Date.current + 5, check_out: Date.current + 8, guests_count: 2 },
        guest: { first_name: "Kim", last_name: "Lee", email: "kim@example.com" }
      }
    end.to change(Booking, :count).by(1)
    expect(response).to redirect_to(Booking.last)
  end

  it "re-renders the form with errors when invalid" do
    post bookings_path, params: {
      booking: { unit_id: booking.unit_id, check_in: Date.current, check_out: Date.current + 1, guests_count: 1 },
      guest: { first_name: "Kim", last_name: "Lee", email: "kim@example.com" }
    }
    expect(response).to have_http_status(:unprocessable_content)
    expect(Guest.where(email: "kim@example.com")).to be_empty
  end

  it "updates status with a Turbo Stream" do
    patch transition_booking_path(booking, status: "confirmed"), as: :turbo_stream
    expect(response.media_type).to eq("text/vnd.turbo-stream.html")
    expect(booking.reload.status).to eq("confirmed")
  end
end
