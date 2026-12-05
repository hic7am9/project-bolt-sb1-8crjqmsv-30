/*
# Support visit count and date range in mark_apartment_clean

1. Purpose
Allow the cleaner's "mark clean" action to record how many visits the cleaning
company made and the covered period (from/to dates), for per-visit billing.

2. Modified Functions
- `mark_apartment_clean(p_apartment_id uuid)` gains three optional parameters:
  `p_visit_count integer DEFAULT 1`, `p_visit_from_date date DEFAULT NULL`,
  `p_visit_to_date date DEFAULT NULL`, stored into the new cleaning_logs columns.

3. Security
- EXECUTE grants unchanged: authenticated only.
*/

CREATE OR REPLACE FUNCTION public.mark_apartment_clean(
  p_apartment_id uuid,
  p_visit_count integer DEFAULT 1,
  p_visit_from_date date DEFAULT NULL,
  p_visit_to_date date DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
v_current_status text;
v_cleaner_id uuid := auth.uid();
v_owner_id uuid;
v_is_assigned boolean;
BEGIN
SELECT a.status, a.user_id INTO v_current_status, v_owner_id
FROM apartments a
WHERE a.id = p_apartment_id
FOR UPDATE;

IF NOT FOUND THEN
RETURN jsonb_build_object('success', false, 'error', 'Apartment not found');
END IF;

SELECT EXISTS(
SELECT 1 FROM cleaner_apartments
WHERE cleaner_user_id = v_cleaner_id
AND apartment_id = p_apartment_id
) INTO v_is_assigned;

IF NOT v_is_assigned THEN
RETURN jsonb_build_object('success', false, 'error', 'You are not assigned to this apartment');
END IF;

IF v_current_status != 'not_ready' THEN
RETURN jsonb_build_object('success', false, 'error', 'Apartment is not in a cleanable state');
END IF;

UPDATE apartments
SET status = 'ready', current_booking_id = NULL
WHERE id = p_apartment_id;

INSERT INTO cleaning_logs (apartment_id, cleaner_user_id, owner_id, visit_count, visit_from_date, visit_to_date)
VALUES (
  p_apartment_id,
  v_cleaner_id,
  v_owner_id,
  GREATEST(COALESCE(p_visit_count, 1), 1),
  p_visit_from_date,
  p_visit_to_date
);

RETURN jsonb_build_object('success', true);
END;
$function$;
