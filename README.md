# Stayboard 🏕

**A booking-management app for holiday parks and vacation rentals, built with Ruby on Rails 8.**

Stayboard lets a park operator manage properties, accommodation units, guests and bookings from one dashboard, and exposes a token-secured JSON API so external channels (booking sites, channel managers) can check availability and create reservations.

> Portfolio project by **Medhat Sedhom**. All data is fictional demo data.

---

## What it does

| Feature | Details |
|---|---|
| **Operations dashboard** | Today's arrivals and departures, upcoming bookings, 30-day occupancy per property |
| **Properties & units** | Cabins, chalets, lodges, tents and apartments with capacity and nightly rates |
| **Bookings** | Create bookings from a form, filter by status, and move them through the lifecycle `pending → confirmed → checked in → checked out` (or `cancelled`) |
| **Double-booking protection** | Model validation on overlapping date ranges, plus a row lock on the unit inside a transaction so two concurrent requests can't book the same nights |
| **Dynamic pricing** | `PriceCalculator` service: weekend surcharge (Fri/Sat +20%), long-stay discount (7+ nights −10%), cleaning fee |
| **Live status updates** | Status buttons use **Hotwire / Turbo Streams**, so the page updates without a reload |
| **REST JSON API (v1)** | Availability search with price quotes, booking creation, lookup and cancellation; Bearer-token auth with SHA-256-hashed tokens |

## Tech stack

- **Ruby 3.3 / Ruby on Rails 8.1**
- **PostgreSQL** (with a composite index for availability queries)
- **Hotwire** (Turbo + Stimulus) and Importmap, no Node build step
- **RSpec** + FactoryBot: model, service and request specs
- **GitHub Actions CI**: RSpec against a Postgres service, RuboCop, Brakeman, bundler-audit
- **Docker**: production `Dockerfile` and a `docker-compose.yml` for local development

## Architecture notes

- **Fat-model, thin-controller, plus service objects**: pricing lives in `app/services/price_calculator.rb`, so it's reused by the web UI, the API and the model callback.
- **Half-open date intervals**: `check_in < other.check_out AND check_out > other.check_in`. A guest checking out on the 10th doesn't block a guest checking in on the 10th.
- **Explicit state machine**: allowed status transitions are a plain hash in `Booking::TRANSITIONS`, easy to read and test without extra gems.
- **API security**: tokens are shown once and only their digest is stored (`ApiClient.issue!`).
- **No N+1 queries** on list pages (`includes`), and money is stored as integer cents.

## Run it locally

### With Docker

```bash
docker compose up
# open http://localhost:3000
```

### Without Docker

Requires Ruby 3.3 and PostgreSQL.

```bash
bundle install
bin/rails db:prepare db:seed   # prints a demo API token
bin/rails server
```

### Run the tests

```bash
bundle exec rspec      # 26 examples
bin/rubocop            # style
bin/brakeman           # security scan
```

## API examples

The seed task prints a demo token. Use it as a Bearer token:

```bash
TOKEN=...   # from db:seed

# Find free units for 4 guests, with a price quote for each
curl -H "Authorization: Bearer $TOKEN" \
  "http://localhost:3000/api/v1/availability?check_in=2027-07-01&check_out=2027-07-05&guests=4"

# Create a booking
curl -X POST -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  http://localhost:3000/api/v1/bookings \
  -d '{"booking":{"unit_id":1,"check_in":"2027-07-01","check_out":"2027-07-05","guests_count":2,
       "guest":{"first_name":"Sam","last_name":"Doe","email":"sam@example.com"}}}'

# Look up and cancel by reference
curl -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/v1/bookings/SB-XXXXXXXX
curl -X DELETE -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/v1/bookings/SB-XXXXXXXX/cancel
```

| Method | Path | Description |
|---|---|---|
| GET | `/api/v1/availability` | Free units for a date range and party size, with price breakdown |
| POST | `/api/v1/bookings` | Create a booking (guest is matched by email) |
| GET | `/api/v1/bookings/:reference` | Booking details |
| DELETE | `/api/v1/bookings/:reference/cancel` | Cancel a booking |

## Possible next steps

- Seasonal rate plans and minimum-stay rules
- Background jobs (Solid Queue) for confirmation emails
- Webhooks to notify external channels about changes
- Multi-tenant accounts, so several parks share one installation

## License

MIT
