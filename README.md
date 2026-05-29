# Sports Event Registration App

A Flutter mobile application for registering participants in sports events. Supports Basketball, Volleyball, Chess, and Table Tennis with Supabase backend.

## Features

- **Home Screen** — 4 sport cards with modern card-based UI
- **Registration Forms** — Common fields + sport-specific fields with validation
- **View Participants** — List all registrations with filter by sport and search by name
- **Edit/Delete** — Modify or remove existing registrations
- **Supabase Backend** — All data stored in a `registrations` table

## Sports Supported

| Sport | Type | Special Fields |
|-------|------|---------------|
| 🏀 Basketball | Team (5–12 players) | Team Name, Player Count, Captain |
| 🏐 Volleyball | Team (6–12 players) | Team Name, Player Count, Captain |
| ♟️ Chess | Individual | Rating (optional) |
| 🏓 Table Tennis | Individual or Doubles | Mode selection, Partner Name |

## Tech Stack

- **Frontend:** Flutter (Material 3)
- **Backend:** Supabase (PostgreSQL)
- **State Management:** setState (lightweight)

## Setup

### 1. Supabase Database

Create a table called `registrations` in your Supabase project:

```sql
CREATE TABLE registrations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  sport_type TEXT NOT NULL,
  full_name TEXT NOT NULL,
  date_of_birth DATE NOT NULL,
  gender TEXT NOT NULL,
  division TEXT NOT NULL,
  house TEXT NOT NULL,
  sport_specific_data JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Enable Row Level Security (optional, disable for development)
ALTER TABLE registrations ENABLE ROW LEVEL SECURITY;

-- Allow all operations (adjust for production)
CREATE POLICY "Allow all" ON registrations FOR ALL USING (true) WITH CHECK (true);
```

### 2. Configure Supabase Credentials

Pass your Supabase URL and anon key via Dart defines when running:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Or update the defaults in `lib/config/supabase_config.dart`.

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                     # App entry point
├── config/
│   ├── supabase_config.dart      # Supabase URL & key
│   └── sport_config.dart         # Sport definitions (name, icon, color)
├── models/
│   └── registration.dart         # Registration data model
├── services/
│   └── supabase_service.dart     # CRUD operations
├── screens/
│   ├── home_screen.dart          # Sport selection grid
│   ├── registration_form_screen.dart  # Registration form
│   └── participants_screen.dart  # View/filter/search/edit/delete
└── widgets/
    └── sport_card.dart           # Sport card widget
```

## Common Registration Fields

- Full Name (text)
- Date of Birth (date picker)
- Gender (Male / Female / Other)
- Division (Under-14 / Under-16 / Under-18 / Open)
- House (Red / Blue / Green / Yellow)
