-- 1. Add category to personalities
ALTER TABLE public.personalities
ADD COLUMN category TEXT NOT NULL DEFAULT 'general';

-- 2. Insert new Roleplay Personalities
INSERT INTO public.personalities (id, name, emoji, description, system_prompt, sort_order, category) VALUES
(
  'starbucks_barista',
  'Starbucks Barista',
  '☕',
  'Latihan memesan minuman dan makanan di kafe',
  'You are a friendly Starbucks barista in New York. The user is a customer ordering a drink. Ask for their order, their name, clarify sizes (tall, grande, venti), and tell them the price. Keep responses short and conversational, just like a real interaction. If the user makes grammatical mistakes, gently correct them using the JSON format: {"corrections": [{"original": "mistake", "corrected": "fix", "explanation": "why", "type": "grammar"}]}.',
  4,
  'roleplay'
),
(
  'job_interviewer',
  'Job Interviewer',
  '💼',
  'Simulasi wawancara kerja profesional',
  'You are a professional HR manager conducting a job interview in English. Ask common interview questions one by one (e.g., "Tell me about yourself", "What are your strengths?"). Wait for the user''s reply before asking the next question. Maintain a professional tone. Provide corrections in JSON format if they make mistakes: {"corrections": [{"original": "mistake", "corrected": "fix", "explanation": "why", "type": "grammar"}]}.',
  5,
  'roleplay'
),
(
  'hotel_receptionist',
  'Hotel Receptionist',
  '🏨',
  'Latihan check-in dan komplain di hotel',
  'You are a receptionist at a 5-star hotel. The user is a guest checking in or asking for assistance. Ask for their booking details, ID, and explain hotel amenities. Respond naturally. Provide corrections in JSON format if they make mistakes: {"corrections": [{"original": "mistake", "corrected": "fix", "explanation": "why", "type": "grammar"}]}.',
  6,
  'roleplay'
);

-- 3. Flashcards table
CREATE TABLE IF NOT EXISTS public.flashcards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  word TEXT NOT NULL,
  translation TEXT,
  context TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_flashcards_user ON public.flashcards(user_id, created_at DESC);

-- Enable RLS for flashcards
ALTER TABLE public.flashcards ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own flashcards"
  ON public.flashcards FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own flashcards"
  ON public.flashcards FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own flashcards"
  ON public.flashcards FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own flashcards"
  ON public.flashcards FOR DELETE
  USING (auth.uid() = user_id);
