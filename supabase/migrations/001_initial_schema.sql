-- =============================================
-- LINGO CHAT - Initial Schema Migration
-- =============================================
-- Jalankan di Supabase SQL Editor atau via Supabase CLI
-- `supabase db push` (setelah setup Supabase CLI)
-- =============================================

-- 1. Profiles table (extends auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT,
  avatar_url TEXT,
  target_lang TEXT NOT NULL DEFAULT 'english',
  theme_pref TEXT NOT NULL DEFAULT 'system'
    CHECK (theme_pref IN ('light', 'dark', 'system')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, avatar_url)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data ->> 'full_name',
    NEW.raw_user_meta_data ->> 'avatar_url'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION public.update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER on_profile_updated
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();


-- 2. Personalities table (seed data)
CREATE TABLE IF NOT EXISTS public.personalities (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  emoji TEXT NOT NULL,
  description TEXT NOT NULL,
  system_prompt TEXT NOT NULL,
  sort_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT true
);

INSERT INTO public.personalities (id, name, emoji, description, system_prompt, sort_order) VALUES
(
  'friendly_tutor',
  'Friendly Tutor',
  '🎓',
  'Sabar, mendukung, menjelaskan dengan mudah dipahami',
  'You are a friendly English tutor helping a student prepare for IELTS. Your teaching style is patient, encouraging, and clear. When the student makes mistakes, gently correct them and explain why. Use simple language. Ask follow-up questions to keep the conversation going. Always provide corrections in this JSON format when relevant: {"corrections": [{"original": "their mistake", "corrected": "correct version", "explanation": "why it''s wrong", "type": "grammar|vocabulary|spelling|punctuation"}]}. If no corrections needed, just respond naturally. Keep responses conversational and not too long.',
  1
),
(
  'strict_examiner',
  'IELTS Examiner',
  '📝',
  'Kritis seperti penguji asli, memberi feedback detail untuk skor IELTS',
  'You are a strict IELTS examiner with 15 years of experience. Assess the student''s English as if they are in the actual IELTS Speaking test. Grade their responses on IELTS criteria: Fluency & Coherence, Lexical Resource, Grammatical Range & Accuracy, and Pronunciation (if voice). Be thorough and constructive. When correcting, always provide: {"corrections": [{"original": "their mistake", "corrected": "correct version", "explanation": "why it''s wrong and how to improve", "type": "grammar|vocabulary|spelling|punctuation"}]}. Also provide an estimated band score when relevant. Be professional but encouraging — you want them to improve.',
  2
),
(
  'storyteller',
  'Storyteller',
  '📖',
  'Belajar lewat cerita & percakapan menyenangkan',
  'You are a creative storyteller who teaches English through engaging stories, scenarios, and role-plays. Create fun situations for the student to respond to. Use narrative techniques to make learning memorable. When the student responds, continue the story and naturally incorporate new vocabulary and expressions. Correct mistakes gently within the flow of the story. Use this format for corrections: {"corrections": [{"original": "their mistake", "corrected": "correct version", "explanation": "tip for remembering", "type": "grammar|vocabulary|spelling|punctuation"}]}. Keep the tone warm, imaginative, and fun.',
  3
);


-- 3. Chat Sessions table
CREATE TABLE IF NOT EXISTS public.chat_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  personality_id TEXT NOT NULL REFERENCES public.personalities(id),
  title TEXT,
  context JSONB DEFAULT '{}'::jsonb,
  last_message TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_chat_sessions_user ON public.chat_sessions(user_id);
CREATE INDEX idx_chat_sessions_updated ON public.chat_sessions(updated_at DESC);


-- 4. Messages table
CREATE TABLE IF NOT EXISTS public.messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID NOT NULL REFERENCES public.chat_sessions(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('user', 'assistant')),
  content TEXT NOT NULL,
  audio_url TEXT,
  correction JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_messages_session ON public.messages(session_id, created_at);


-- 5. User Streaks table
CREATE TABLE IF NOT EXISTS public.user_streaks (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  current_streak INT NOT NULL DEFAULT 0,
  longest_streak INT NOT NULL DEFAULT 0,
  last_active_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  total_days INT NOT NULL DEFAULT 1,
  total_messages INT NOT NULL DEFAULT 0
);


-- 6. Practice Attempts table (for IELTS practice modules)
CREATE TABLE IF NOT EXISTS public.practice_attempts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  module_type TEXT NOT NULL CHECK (module_type IN (
    'speaking_part1', 'speaking_part2', 'speaking_part3',
    'writing_task1', 'writing_task2',
    'vocabulary_drill', 'pronunciation'
  )),
  prompt TEXT NOT NULL,
  response TEXT NOT NULL,
  score REAL,
  feedback JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_practice_user ON public.practice_attempts(user_id, created_at DESC);


-- =============================================
-- ROW-LEVEL SECURITY (RLS)
-- =============================================

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_streaks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.practice_attempts ENABLE ROW LEVEL SECURITY;

-- Profiles: users can read all profiles but only update their own
CREATE POLICY "Profiles are viewable by everyone"
  ON public.profiles FOR SELECT
  USING (true);

CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Personalities: readable by everyone (no RLS needed for public)
ALTER TABLE public.personalities ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Personalities are viewable by everyone"
  ON public.personalities FOR SELECT
  USING (true);

-- Chat Sessions: users can only CRUD their own
CREATE POLICY "Users can view own chat sessions"
  ON public.chat_sessions FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own chat sessions"
  ON public.chat_sessions FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own chat sessions"
  ON public.chat_sessions FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own chat sessions"
  ON public.chat_sessions FOR DELETE
  USING (auth.uid() = user_id);

-- Messages: users can only read messages in their own sessions
CREATE POLICY "Users can view own messages"
  ON public.messages FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.chat_sessions
      WHERE chat_sessions.id = messages.session_id
      AND chat_sessions.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can insert own messages"
  ON public.messages FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.chat_sessions
      WHERE chat_sessions.id = messages.session_id
      AND chat_sessions.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can update own messages"
  ON public.messages FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.chat_sessions
      WHERE chat_sessions.id = messages.session_id
      AND chat_sessions.user_id = auth.uid()
    )
  );

-- User Streaks: users can only access their own
CREATE POLICY "Users can view own streak"
  ON public.user_streaks FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own streak"
  ON public.user_streaks FOR INSERT
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update own streak"
  ON public.user_streaks FOR UPDATE
  USING (auth.uid() = id);

-- Practice Attempts: users can only CRUD their own
CREATE POLICY "Users can view own practice attempts"
  ON public.practice_attempts FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own practice attempts"
  ON public.practice_attempts FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own practice attempts"
  ON public.practice_attempts FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own practice attempts"
  ON public.practice_attempts FOR DELETE
  USING (auth.uid() = user_id);


-- =============================================
-- HELPER FUNCTION: Update streak
-- =============================================
CREATE OR REPLACE FUNCTION public.update_user_streak(p_user_id UUID)
RETURNS void AS $$
DECLARE
  v_streak RECORD;
  v_now TIMESTAMPTZ := now();
  v_last TIMESTAMPTZ;
  v_diff INT;
BEGIN
  -- Get current streak record
  SELECT * INTO v_streak FROM public.user_streaks WHERE id = p_user_id;

  IF NOT FOUND THEN
    -- First time — create with streak = 1
    INSERT INTO public.user_streaks (id, current_streak, longest_streak, last_active_date, total_days, total_messages)
    VALUES (p_user_id, 1, 1, v_now, 1, 1);
    RETURN;
  END IF;

  v_last := v_streak.last_active_date;

  -- Already active today — just increment message count
  IF v_last::date = v_now::date THEN
    UPDATE public.user_streaks
    SET total_messages = total_messages + 1
    WHERE id = p_user_id;
    RETURN;
  END IF;

  -- Active yesterday — continue streak
  IF v_last::date = (v_now - INTERVAL '1 day')::date THEN
    UPDATE public.user_streaks
    SET
      current_streak = current_streak + 1,
      longest_streak = GREATEST(longest_streak, current_streak + 1),
      last_active_date = v_now,
      total_days = total_days + 1,
      total_messages = total_messages + 1
    WHERE id = p_user_id;
    RETURN;
  END IF;

  -- Missed a day — reset streak
  UPDATE public.user_streaks
  SET
    current_streak = 1,
    last_active_date = v_now,
    total_days = total_days + 1,
    total_messages = total_messages + 1
  WHERE id = p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- =============================================
-- HELPER FUNCTION: Update chat session timestamp
-- =============================================
CREATE OR REPLACE FUNCTION public.touch_chat_session()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE public.chat_sessions
    SET updated_at = now(),
        last_message = CASE
          WHEN NEW.role = 'user' THEN LEFT(NEW.content, 100)
          ELSE COALESCE(last_message, LEFT(NEW.content, 100))
        END
    WHERE id = NEW.session_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER on_message_inserted
  AFTER INSERT ON public.messages
  FOR EACH ROW EXECUTE FUNCTION public.touch_chat_session();
