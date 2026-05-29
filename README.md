# Stanes Activity Hub

A Flutter mobile application for student activity management. Features a role-based dashboard with Sports, Languages, Music, and Extracurricular sections.

## Games Module

The Games module (Student → Sports → Games) enables students to register for sports games.

### Sports Supported

| Sport | Type | Special Fields |
|-------|------|---------------|
| 🏀 Basketball | Team (5–12 players) | Team Name, Player Count, Captain |
| 🏐 Volleyball | Team (6–12 players) | Team Name, Player Count, Captain |
| ♟️ Chess | Individual | Rating (optional) |
| 🏓 Table Tennis | Individual or Doubles | Mode selection, Partner Name |

### Common Registration Fields

- Full Name (text)
- Date of Birth (date picker)
- Gender (Male / Female / Other)
- Division (Under-14 / Under-16 / Under-18 / Open)
- House (Red / Blue / Green / Yellow)

## Tech Stack

- **Frontend:** Flutter (Material Design 3)
- **Backend:** Supabase (PostgreSQL)
- **Theme:** Dark Pepsi Blue + Yellow accents
- **State Management:** setState

## Setup

### 1. Supabase Database

Create a `registrations` table in your Supabase project:

```sql
CREATE TABLE registrations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  sport_type TEXT NOT NULL,
  full_name TEXT NOT NULL,
  date_of_birth DATE,
  gender TEXT,
  division TEXT,
  house TEXT,
  form_data JSONB NOT NULL DEFAULT '{}',
  user_id UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE registrations ENABLE ROW LEVEL SECURITY;

-- Students can manage their own registrations
CREATE POLICY "Students manage own registrations"
  ON registrations FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
```

### 2. Configure Supabase Credentials

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

### 3. Run

```bash
flutter pub get
flutter run
```

## Project Structure

```
lib/
├── main.dart
├── config/
│   └── supabase_config.dart
├── theme/
│   └── app_theme.dart              # Dark Pepsi Blue + Yellow theme
├── screens/
│   └── dashboard/
│       ├── student_dashboard.dart   # Main dashboard (Sports, Languages, Music, Extra)
│       └── sports_section.dart      # Sports sub-sections (Athletics, Games)
├── games/
│   ├── games_home.dart              # 4 sport cards
│   ├── basketball_form.dart         # Basketball registration
│   ├── volleyball_form.dart         # Volleyball registration
│   ├── chess_form.dart              # Chess registration
│   ├── table_tennis_form.dart       # Table Tennis registration
│   ├── common_form_fields.dart      # Shared form fields widget
│   └── my_registrations.dart        # View/search/filter/delete registrations
└── services/
    └── games_service.dart           # Supabase CRUD for games
```

## Navigation Flow

```
Student Dashboard
  └── Sports
       ├── Athletics (coming soon)
       └── Games
            ├── 🏀 Basketball → Registration Form
            ├── 🏐 Volleyball → Registration Form
            ├── ♟️ Chess → Registration Form
            └── 🏓 Table Tennis → Registration Form
```

## Role Rules

- **Students** — Can register for games, view/delete their registrations
- **Faculty** — Read-only access (not yet implemented in this module)
- **Admin** — Read-only access (not yet implemented in this module)
