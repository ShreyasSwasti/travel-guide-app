
-- ==========================================
-- TRAVELEASE DATABASE SCHEMA
-- Supabase + PostgreSQL
-- ==========================================

-- 1. PROFILES TABLE
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT,
    preferences JSONB NOT NULL DEFAULT
        '{"budget_range":"mid","interests":[],"units":"metric","dark_mode":false}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT profiles_name_length
        CHECK (name IS NULL OR char_length(name) <= 100),

    CONSTRAINT profiles_preferences_object
        CHECK (jsonb_typeof(preferences) = 'object')
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users view own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users insert own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users update own profile" ON public.profiles;

CREATE POLICY "Users view own profile"
ON public.profiles FOR SELECT
USING (auth.uid() = id);

CREATE POLICY "Users insert own profile"
ON public.profiles FOR INSERT
WITH CHECK (auth.uid() = id);

CREATE POLICY "Users update own profile"
ON public.profiles FOR UPDATE
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);


-- ==========================================
-- 2. TRIPS TABLE
-- ==========================================

CREATE TABLE IF NOT EXISTS public.trips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    destination TEXT NOT NULL,
    start_date DATE,
    end_date DATE,
    budget_total NUMERIC(10,2) NOT NULL DEFAULT 0,
    cover_image TEXT,
    group_size INT NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT trips_title_length
        CHECK (char_length(trim(title)) BETWEEN 1 AND 150),

    CONSTRAINT trips_destination_length
        CHECK (char_length(trim(destination)) BETWEEN 1 AND 200),

    CONSTRAINT trips_budget_positive
        CHECK (budget_total >= 0),

    CONSTRAINT trips_group_size_positive
        CHECK (group_size > 0),

    CONSTRAINT trips_valid_dates
        CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
);

ALTER TABLE public.trips ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users view own trips" ON public.trips;
DROP POLICY IF EXISTS "Users insert own trips" ON public.trips;
DROP POLICY IF EXISTS "Users update own trips" ON public.trips;
DROP POLICY IF EXISTS "Users delete own trips" ON public.trips;

CREATE POLICY "Users view own trips"
ON public.trips FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users insert own trips"
ON public.trips FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users update own trips"
ON public.trips FOR UPDATE
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users delete own trips"
ON public.trips FOR DELETE
USING (auth.uid() = user_id);

CREATE INDEX IF NOT EXISTS idx_trips_user
ON public.trips(user_id, created_at DESC);


-- ==========================================
-- 3. ACTIVITY TYPE
-- ==========================================

DO $$
BEGIN
    CREATE TYPE public.activity_type AS ENUM (
        'eat',
        'see',
        'do',
        'stay'
    );
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;


-- ==========================================
-- 4. ACTIVITIES TABLE
-- ==========================================

CREATE TABLE IF NOT EXISTS public.activities (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id UUID NOT NULL REFERENCES public.trips(id) ON DELETE CASCADE,
    day_number INT NOT NULL DEFAULT 1,
    name TEXT NOT NULL,
    type public.activity_type NOT NULL DEFAULT 'see',
    lat DOUBLE PRECISION,
    lng DOUBLE PRECISION,
    address TEXT,
    cost NUMERIC(10,2) NOT NULL DEFAULT 0,
    start_time TEXT,
    rating NUMERIC(2,1),
    image_url TEXT,
    notes TEXT,
    booking_url TEXT,
    sort_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT activities_day_positive
        CHECK (day_number > 0),

    CONSTRAINT activities_name_length
        CHECK (char_length(trim(name)) BETWEEN 1 AND 200),

    CONSTRAINT activities_cost_positive
        CHECK (cost >= 0),

    CONSTRAINT activities_rating_valid
        CHECK (rating IS NULL OR rating BETWEEN 0 AND 5),

    CONSTRAINT activities_lat_valid
        CHECK (lat IS NULL OR lat BETWEEN -90 AND 90),

    CONSTRAINT activities_lng_valid
        CHECK (lng IS NULL OR lng BETWEEN -180 AND 180)
);

ALTER TABLE public.activities ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users view own activities" ON public.activities;
DROP POLICY IF EXISTS "Users insert own activities" ON public.activities;
DROP POLICY IF EXISTS "Users update own activities" ON public.activities;
DROP POLICY IF EXISTS "Users delete own activities" ON public.activities;

CREATE POLICY "Users view own activities"
ON public.activities FOR SELECT
USING (
    EXISTS (
        SELECT 1
        FROM public.trips t
        WHERE t.id = trip_id
        AND t.user_id = auth.uid()
    )
);

CREATE POLICY "Users insert own activities"
ON public.activities FOR INSERT
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.trips t
        WHERE t.id = trip_id
        AND t.user_id = auth.uid()
    )
);

CREATE POLICY "Users update own activities"
ON public.activities FOR UPDATE
USING (
    EXISTS (
        SELECT 1
        FROM public.trips t
        WHERE t.id = trip_id
        AND t.user_id = auth.uid()
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.trips t
        WHERE t.id = trip_id
        AND t.user_id = auth.uid()
    )
);

CREATE POLICY "Users delete own activities"
ON public.activities FOR DELETE
USING (
    EXISTS (
        SELECT 1
        FROM public.trips t
        WHERE t.id = trip_id
        AND t.user_id = auth.uid()
    )
);

CREATE INDEX IF NOT EXISTS idx_activities_trip
ON public.activities(trip_id, day_number, sort_order);


-- ==========================================
-- 5. FAVORITES TABLE
-- ==========================================

CREATE TABLE IF NOT EXISTS public.favorites (
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    activity_id UUID NOT NULL REFERENCES public.activities(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    PRIMARY KEY (user_id, activity_id)
);

ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users view own favorites" ON public.favorites;
DROP POLICY IF EXISTS "Users insert own favorites" ON public.favorites;
DROP POLICY IF EXISTS "Users delete own favorites" ON public.favorites;

CREATE POLICY "Users view own favorites"
ON public.favorites FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users insert own favorites"
ON public.favorites FOR INSERT
WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
        SELECT 1
        FROM public.activities a
        JOIN public.trips t ON t.id = a.trip_id
        WHERE a.id = activity_id
        AND t.user_id = auth.uid()
    )
);

CREATE POLICY "Users delete own favorites"
ON public.favorites FOR DELETE
USING (auth.uid() = user_id);

CREATE INDEX IF NOT EXISTS idx_favorites_activity
ON public.favorites(activity_id);


-- ==========================================
-- 6. UPDATED_AT FUNCTION
-- ==========================================

CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS update_profiles_updated_at ON public.profiles;

CREATE TRIGGER update_profiles_updated_at
BEFORE UPDATE ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS update_trips_updated_at ON public.trips;

CREATE TRIGGER update_trips_updated_at
BEFORE UPDATE ON public.trips
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- ==========================================
-- 7. AUTO-CREATE PROFILE ON SIGNUP
-- ==========================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    INSERT INTO public.profiles (id, name)
    VALUES (
        NEW.id,
        COALESCE(
            NULLIF(NEW.raw_user_meta_data ->> 'name', ''),
            split_part(COALESCE(NEW.email, ''), '@', 1)
        )
    )
    ON CONFLICT (id) DO NOTHING;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();


-- ==========================================
-- END OF TRAVELEASE SCHEMA
-- ==========================================
