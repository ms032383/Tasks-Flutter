# Mini TaskHub

A futuristic "Anti-Gravity" style task management app built with Flutter, Supabase, and Riverpod.

## Features
-   **Authentication**: Email/Password Sign Up and Login via Supabase.
-   **Task Management**: Add, View, Complete, and Delete tasks.
-   **State Management**: Powered by **Riverpod**.
-   **UI**: Glassmorphism, Levitating cards, and atmospheric backgrounds.

## Setup Instructions

1.  **Dependencies**:
    ```bash
    flutter pub get
    ```

2.  **Supabase Setup**:
    -   Create a new project on [Supabase.com](https://supabase.com).
    -   Create a table named `tasks` with:
        -   `id` (int8, primary key)
        -   `created_at` (timestamptz, default now())
        -   `title` (text)
        -   `is_completed` (bool, default false)
        -   `user_id` (uuid, references auth.users)
    -   **Important**: Enable Row Level Security (RLS) and add policies to allow users to Select/Insert/Update/Delete their OWN rows (`auth.uid() = user_id`).

3.  **Run the App**:
    You must provide your Supabase URL and Anon Key.
    ```bash
    flutter run --dart-define=SUPABASE_URL=YOUR_URL --dart-define=SUPABASE_ANON_KEY=YOUR_KEY
    ```

## Hot Reload vs Hot Restart
-   **Hot Reload** (`r`): Maintains the app state (e.g., cursor position, scroll capability) while updating the code. Use this for UI tweaks.
-   **Hot Restart** (`R`): Recompiles the app and resets the state to the initial state using the new code. Use this when you change huge logic chunks, dependencies, or app initialization (like `main()`).
