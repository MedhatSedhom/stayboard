FactoryBot.define do
  factory :property do
    name { "Test Park" }
    city { "Testville" }
    country { "Netherlands" }
  end

  factory :unit do
    property
    sequence(:name) { |n| "Cabin #{n}" }
    kind { "cabin" }
    capacity { 4 }
    nightly_rate_cents { 10_000 }
  end

  factory :guest do
    first_name { "Alex" }
    last_name { "Example" }
    sequence(:email) { |n| "guest#{n}@example.com" }
  end

  factory :booking do
    unit
    guest
    check_in { Date.new(2030, 6, 3) } # a Monday
    check_out { check_in + 3 }
    guests_count { 2 }
  end
end
