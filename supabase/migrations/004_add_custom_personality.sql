-- Add user_id to personalities to support custom characters

ALTER TABLE public.personalities
ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;

-- Allow users to insert their own custom personalities
CREATE POLICY "Users can insert own personalities"
  ON public.personalities FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Update select policy to only show global (user_id IS NULL) or own personalities
DROP POLICY IF EXISTS "Personalities are viewable by everyone" ON public.personalities;

CREATE POLICY "Personalities are viewable by everyone"
  ON public.personalities FOR SELECT
  USING (user_id IS NULL OR user_id = auth.uid());

-- Allow users to update their own personalities
CREATE POLICY "Users can update own personalities"
  ON public.personalities FOR UPDATE
  USING (auth.uid() = user_id);

-- Allow users to delete their own personalities
CREATE POLICY "Users can delete own personalities"
  ON public.personalities FOR DELETE
  USING (auth.uid() = user_id);
