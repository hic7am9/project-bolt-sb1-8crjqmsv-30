-- Hosts may no longer add or delete apartments (owner only)
DROP POLICY IF EXISTS "insert_own_apartments" ON apartments;
CREATE POLICY "insert_own_apartments" ON apartments FOR INSERT
  TO authenticated WITH CHECK (user_id = get_my_owner_id() AND public.get_my_role() = 'owner');

DROP POLICY IF EXISTS "delete_own_apartments" ON apartments;
CREATE POLICY "delete_own_apartments" ON apartments FOR DELETE
  TO authenticated USING (user_id = get_my_owner_id() AND public.get_my_role() = 'owner');

-- Admin (platform) can list subscribers' team members (hosts & cleaners)
CREATE OR REPLACE FUNCTION public.get_admin_user_teams()
RETURNS TABLE (
  owner_id uuid,
  owner_name text,
  owner_email text,
  member_email text,
  member_role text,
  member_joined boolean
)
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
  SELECT
    tm.owner_id,
    p.full_name,
    p.email,
    tm.email,
    tm.role,
    (tm.member_user_id IS NOT NULL)
  FROM public.team_members tm
  JOIN public.profiles p ON p.id = tm.owner_id
  WHERE EXISTS (
    SELECT 1 FROM public.profiles me
    WHERE me.id = auth.uid() AND me.role = 'admin'
  )
  AND tm.role <> 'owner'
  ORDER BY tm.owner_id, tm.created_at;
$$;

REVOKE EXECUTE ON FUNCTION public.get_admin_user_teams() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_admin_user_teams() TO authenticated;
