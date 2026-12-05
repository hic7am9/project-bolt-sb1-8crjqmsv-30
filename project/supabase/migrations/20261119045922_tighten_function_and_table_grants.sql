-- mark_apartment_clean was callable by anon; restrict to authenticated only
REVOKE EXECUTE ON FUNCTION public.mark_apartment_clean(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_apartment_clean(uuid) TO authenticated;

-- deleted_bookings had fully open anon/authenticated policies; tighten to owner/host only
DROP POLICY IF EXISTS "anon_delete_deleted_bookings" ON deleted_bookings;
DROP POLICY IF EXISTS "anon_insert_deleted_bookings" ON deleted_bookings;
DROP POLICY IF EXISTS "anon_select_deleted_bookings" ON deleted_bookings;
DROP POLICY IF EXISTS "anon_update_deleted_bookings" ON deleted_bookings;

-- activation_codes / admin_audit_log: no write policies should exist for clients
REVOKE INSERT, UPDATE, DELETE ON activation_codes FROM anon, authenticated;
REVOKE INSERT, UPDATE, DELETE ON admin_audit_log FROM anon, authenticated;
