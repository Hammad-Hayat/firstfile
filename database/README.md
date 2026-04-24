# Database

This folder contains the schema for the DPF Cleaning website.

## Files

- `migrations/2026_04_24_000001..000007_*.php` — Laravel migrations (run with `php artisan migrate`).
- `migrations/schema.sql` — Plain MySQL/MariaDB schema for non-Laravel setups.
- `seeders/ServicesSeeder.php` — Seeds the `services` table with the site's service catalogue.

## Tables

| Table              | Purpose                                              |
| ------------------ | ---------------------------------------------------- |
| `users`            | Admin / staff / technician login accounts            |
| `services`         | Bookable services (cleaning, diagnostics, etc.)      |
| `customers`        | End customers who book services                      |
| `vehicles`         | Vehicles owned by customers                          |
| `bookings`         | Service appointments                                 |
| `contact_messages` | Submissions from the Contact page                    |
| `reviews`          | Customer reviews (moderated)                         |

## Running the migrations (Laravel)

```bash
php artisan migrate
php artisan db:seed --class=Database\\Seeders\\ServicesSeeder
```

## Running the raw SQL

```bash
mysql -u root -p dpf_cleaning < database/migrations/schema.sql
```

## Supabase (Postgres) connection

The production `contact_messages` table lives in Supabase. Connection details
are stored **server-side only** in the project root `.env` file (never in
client JS — the DB password bypasses RLS).

```
Host:     db.tekyifbjmkvxksjcedxx.supabase.co
Port:     5432
Database: postgres
User:     postgres
```

Full connection string (from `.env` → `DATABASE_URL`):

```
postgresql://postgres:<password>@db.tekyifbjmkvxksjcedxx.supabase.co:5432/postgres
```

### Apply the Supabase migration

Either run it in the Supabase SQL editor, or pipe it through `psql`:

```bash
psql "$DATABASE_URL" -f database/migrations/2026_01_01_000008_create_contact_messages_supabase.sql
```

> **IPv4 note:** if your network is IPv4-only, use the Session Pooler host
> shown in the Supabase dashboard instead of `db.<ref>.supabase.co`, or add
> the IPv4 add-on to your project.

### Optional: Supabase agent skills

```bash
npx skills add supabase/agent-skills
```

