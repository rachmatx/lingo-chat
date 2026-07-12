-- Add Gamification (XP and Level) to user_streaks

-- 1. Add columns
ALTER TABLE public.user_streaks
ADD COLUMN IF NOT EXISTS xp INT NOT NULL DEFAULT 0;

ALTER TABLE public.user_streaks
ADD COLUMN IF NOT EXISTS level INT NOT NULL DEFAULT 1;

-- 2. Update the RPC function to add 10 XP per message and calculate level
CREATE OR REPLACE FUNCTION public.update_user_streak(p_user_id UUID)
RETURNS void AS $$
DECLARE
  v_streak RECORD;
  v_now TIMESTAMPTZ := now();
  v_last TIMESTAMPTZ;
  v_new_xp INT;
  v_new_level INT;
BEGIN
  -- Get current streak record
  SELECT * INTO v_streak FROM public.user_streaks WHERE id = p_user_id;

  IF NOT FOUND THEN
    -- First time — create with streak = 1, xp = 10, level = 1
    INSERT INTO public.user_streaks (id, current_streak, longest_streak, last_active_date, total_days, total_messages, xp, level)
    VALUES (p_user_id, 1, 1, v_now, 1, 1, 10, 1);
    RETURN;
  END IF;

  v_last := v_streak.last_active_date;
  v_new_xp := v_streak.xp + 10;
  -- Basic leveling system: Level 1 = 0-99, Level 2 = 100-199, etc.
  v_new_level := (v_new_xp / 100) + 1;

  -- Already active today — just increment message count and XP
  IF v_last::date = v_now::date THEN
    UPDATE public.user_streaks
    SET 
      total_messages = total_messages + 1,
      xp = v_new_xp,
      level = v_new_level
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
      total_messages = total_messages + 1,
      xp = v_new_xp,
      level = v_new_level
    WHERE id = p_user_id;
    RETURN;
  END IF;

  -- Missed a day — reset streak
  UPDATE public.user_streaks
  SET
    current_streak = 1,
    last_active_date = v_now,
    total_days = total_days + 1,
    total_messages = total_messages + 1,
    xp = v_new_xp,
    level = v_new_level
  WHERE id = p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
