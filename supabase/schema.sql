-- ============================================================
-- MINDFUL — Supabase Database Schema
-- Deploy to: Supabase EU (Frankfurt) for GDPR compliance
-- ============================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- 1. USERS (managed by Supabase Auth, this extends it)
-- ============================================================

CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    auth_provider TEXT NOT NULL DEFAULT 'email' CHECK (auth_provider IN ('apple', 'google', 'email')),
    mode TEXT NOT NULL DEFAULT 'individual' CHECK (mode IN ('individual', 'family_parent', 'family_child')),
    age_confirmed BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own data" ON public.users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own data" ON public.users
    FOR UPDATE USING (auth.uid() = id);

-- ============================================================
-- 2. PROFILES (populated by onboarding)
-- ============================================================

CREATE TABLE IF NOT EXISTS public.profiles (
    user_id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
    persona_type TEXT NOT NULL DEFAULT 'student' CHECK (persona_type IN ('student', 'working', 'both', 'other')),
    trigger_profile JSONB NOT NULL DEFAULT '{}',
    goal TEXT NOT NULL DEFAULT 'procrastinate_less',
    friction_level TEXT NOT NULL DEFAULT 'medium' CHECK (friction_level IN ('low', 'medium', 'high')),
    language TEXT NOT NULL DEFAULT 'en',
    motivation_score INT NOT NULL DEFAULT 3 CHECK (motivation_score BETWEEN 1 AND 5),
    barrier TEXT NOT NULL DEFAULT 'first_try',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own profile" ON public.profiles
    FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- 3. FAMILIES
-- ============================================================

CREATE TABLE IF NOT EXISTS public.families (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    parent_user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    invite_code TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_families_invite_code ON public.families(invite_code);
CREATE INDEX idx_families_parent ON public.families(parent_user_id);

ALTER TABLE public.families ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Parents can manage own family" ON public.families
    FOR ALL USING (auth.uid() = parent_user_id);

CREATE POLICY "Anyone can read family by invite code" ON public.families
    FOR SELECT USING (true);

-- ============================================================
-- 4. FAMILY MEMBERS
-- ============================================================

CREATE TABLE IF NOT EXISTS public.family_members (
    family_id UUID NOT NULL REFERENCES public.families(id) ON DELETE CASCADE,
    child_user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    child_name TEXT,
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (family_id, child_user_id)
);

ALTER TABLE public.family_members ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Parents can view family members" ON public.family_members
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.families f
            WHERE f.id = family_id AND f.parent_user_id = auth.uid()
        )
    );

CREATE POLICY "Children can view own membership" ON public.family_members
    FOR SELECT USING (auth.uid() = child_user_id);

CREATE POLICY "Children can join families" ON public.family_members
    FOR INSERT WITH CHECK (auth.uid() = child_user_id);

-- ============================================================
-- 5. SESSIONS (core behavioral log)
-- ============================================================

CREATE TABLE IF NOT EXISTS public.sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    app_token TEXT NOT NULL DEFAULT 'unknown', -- Hashed, privacy-preserving
    triggered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    friction_level INT NOT NULL CHECK (friction_level BETWEEN 1 AND 4),
    outcome TEXT NOT NULL CHECK (outcome IN ('completed', 'bypassed', 'closed')),
    duration_seconds INT
);

CREATE INDEX idx_sessions_user_date ON public.sessions(user_id, triggered_at DESC);

ALTER TABLE public.sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own sessions" ON public.sessions
    FOR ALL USING (auth.uid() = user_id);

-- Parents can view children's sessions (category only, privacy-preserving)
CREATE POLICY "Parents can view children's sessions" ON public.sessions
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.family_members fm
            JOIN public.families f ON f.id = fm.family_id
            WHERE fm.child_user_id = public.sessions.user_id
            AND f.parent_user_id = auth.uid()
        )
    );

-- ============================================================
-- 6. CBT LOGS
-- ============================================================

CREATE TABLE IF NOT EXISTS public.cbt_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    session_id UUID REFERENCES public.sessions(id) ON DELETE SET NULL,
    exercise_type TEXT NOT NULL,
    thought_identified TEXT, -- Stored on-device only at MVP
    reframe_text TEXT,
    completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    trigger_category TEXT
);

CREATE INDEX idx_cbt_logs_user ON public.cbt_logs(user_id, completed_at DESC);

ALTER TABLE public.cbt_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own CBT logs" ON public.cbt_logs
    FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- 7. STREAKS
-- ============================================================

CREATE TABLE IF NOT EXISTS public.streaks (
    user_id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
    current_streak INT NOT NULL DEFAULT 0,
    longest_streak INT NOT NULL DEFAULT 0,
    last_active_date TIMESTAMPTZ,
    total_minutes_reclaimed INT NOT NULL DEFAULT 0,
    streak_protection_used BOOLEAN NOT NULL DEFAULT false
);

ALTER TABLE public.streaks ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own streak" ON public.streaks
    FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- 8. MEDITATIONS (content library)
-- ============================================================

CREATE TABLE IF NOT EXISTS public.meditations (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    duration_sec INT NOT NULL,
    audio_url_en TEXT,
    audio_url_fr TEXT,
    category TEXT NOT NULL,
    language TEXT NOT NULL DEFAULT 'en',
    tier TEXT NOT NULL DEFAULT 'free' CHECK (tier IN ('free', 'premium')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- No RLS needed — public read-only content

-- ============================================================
-- 9. CHALLENGES
-- ============================================================

CREATE TABLE IF NOT EXISTS public.challenges (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    date DATE NOT NULL DEFAULT CURRENT_DATE,
    challenge_text TEXT NOT NULL,
    challenge_type TEXT NOT NULL,
    completed BOOLEAN NOT NULL DEFAULT false,
    UNIQUE(user_id, date, challenge_text)
);

CREATE INDEX idx_challenges_user_date ON public.challenges(user_id, date DESC);

ALTER TABLE public.challenges ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own challenges" ON public.challenges
    FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- 10. SUBSCRIPTIONS (synced from RevenueCat)
-- ============================================================

CREATE TABLE IF NOT EXISTS public.subscriptions (
    user_id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
    revenuecat_id TEXT,
    plan TEXT NOT NULL DEFAULT 'free',
    status TEXT NOT NULL DEFAULT 'none' CHECK (status IN ('active', 'expired', 'cancelled', 'trial', 'none')),
    expires_at TIMESTAMPTZ
);

ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own subscription" ON public.subscriptions
    FOR SELECT USING (auth.uid() = user_id);

-- Service role can update subscriptions via Edge Functions (RevenueCat webhook)

-- ============================================================
-- 11. DATA RETENTION POLICY
-- Automatically delete session logs older than 12 months
-- ============================================================

-- Run this as a Supabase CRON job (pg_cron)
-- SELECT cron.schedule('clean_old_sessions', '0 3 * * 0', $$
--     DELETE FROM public.sessions WHERE triggered_at < NOW() - INTERVAL '12 months';
--     DELETE FROM public.cbt_logs WHERE completed_at < NOW() - INTERVAL '12 months';
-- $$);

-- ============================================================
-- 12. FUNCTIONS
-- ============================================================

-- Function to create user profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.users (id, email, auth_provider)
    VALUES (
        NEW.id,
        COALESCE(NEW.email, ''),
        CASE
            WHEN NEW.raw_app_meta_data->>'provider' = 'apple' THEN 'apple'
            WHEN NEW.raw_app_meta_data->>'provider' = 'google' THEN 'google'
            ELSE 'email'
        END
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger: create user record when auth user is created
CREATE OR REPLACE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
