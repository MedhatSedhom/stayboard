# Demo data only. All names, places and people are fictional.
Booking.delete_all
Guest.delete_all
Unit.delete_all
Property.delete_all
ApiClient.delete_all

parks = [
  { name: "Pinewood Dunes", city: "Seaside Hollow", country: "Netherlands",
    description: "Family holiday park between the forest and the dunes." },
  { name: "Lakeshore Retreat", city: "Willowmere", country: "Germany",
    description: "Quiet lodges on a private lake with boat rental." },
  { name: "Heather Hill Camping", city: "Moorfield", country: "Belgium",
    description: "Glamping tents and cabins on the edge of a heath nature reserve." }
]

kinds = Unit::KINDS
parks.each_with_index do |attrs, i|
  property = Property.create!(attrs)
  6.times do |n|
    kind = kinds[(i + n) % kinds.size]
    property.units.create!(name: "#{kind.capitalize} #{n + 1}", kind:, capacity: [ 2, 4, 4, 6, 8 ].sample,
                           nightly_rate_cents: [ 6_500, 8_900, 11_500, 14_900 ].sample)
  end
end

first = %w[Ava Liam Noor Sem Mila Daan Julia Finn Sara Lucas Emma Bram]
last = %w[Jansen Visser Smit Bakker Mulder Meijer Bos Vos Peters Hendriks]
guests = 30.times.map do |i|
  Guest.create!(first_name: first.sample, last_name: last.sample, email: "guest#{i + 1}@example.com",
                phone: "+31 6 #{rand(10_000_000..99_999_999)}")
end

srand(42)
Unit.find_each do |unit|
  cursor = Date.current - 10
  4.times do
    cursor += rand(0..5)
    nights = rand(2..9)
    status = if cursor + nights < Date.current then "checked_out"
    elsif cursor <= Date.current then "checked_in"
    else %w[confirmed confirmed pending].sample
    end
    Booking.create!(unit:, guest: guests.sample, check_in: cursor, check_out: cursor + nights,
                    guests_count: rand(1..unit.capacity), status:)
    cursor += nights
  end
end

_client, token = ApiClient.issue!(name: "Demo channel manager")
puts "Seeded #{Property.count} properties, #{Unit.count} units, #{Booking.count} bookings."
puts "Demo API token: #{token}"
