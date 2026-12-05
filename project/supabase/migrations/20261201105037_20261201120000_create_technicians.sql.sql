/*
# Create technicians table (multi-user, team-scoped)

1. New Tables
- `technicians`: maintenance technicians organized by location (region)
  - `id` (uuid, primary key)
  - `owner_id` (uuid, not null, defaults to the authenticated user) — team owner who created the technician
  - `location_id` (uuid, references locations ON DELETE CASCADE, nullable) — region the technician serves
  - `name` (text, not null) — technician name
  - `phone` (text, not null) — contact phone (used for WhatsApp links)
  - `notes` (text, nullable) — optional notes (specialty, working hours)
  - `display_order` (integer, default 0) — ordering within a region
  - `created_at` (timestamptz, default now())

2. Security
- Enable RLS on `technicians`.
- The app has sign-in; policies are scoped `TO authenticated` and use the same
  owner/team predicate pattern as the existing `team_members`-scoped tables:
  the row owner (user_id = owner_id) or an owner's team member can access.
- Grant SELECT, INSERT, UPDATE, DELETE to `authenticated` and `service_role`.
- Index on `location_id` for region-grouped queries.
*/

CREATE TABLE IF NOT EXISTS technicians (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  location_id uuid REFERENCES locations(id) ON DELETE SET NULL,
  name text NOT NULL,
  phone text NOT NULL,
  notes text,
  display_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE technicians ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT, UPDATE, DELETE ON technicians TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON technicians TO service_role;

CREATE INDEX IF NOT EXISTS idx_technicians_location ON technicians(location_id);

DROP POLICY IF EXISTS "select_own_technicians" ON technicians;
CREATE POLICY "select_own_technicians" ON technicians FOR SELECT
  TO authenticated
  USING (
    owner_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM team_members tm
      WHERE tm.owner_id = technicians.owner_id
        AND tm.member_user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "insert_own_technicians" ON technicians;
CREATE POLICY "insert_own_technicians" ON technicians FOR INSERT
  TO authenticated
  WITH CHECK (
    owner_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM team_members tm
      WHERE tm.owner_id = technicians.owner_id
        AND tm.member_user_id = auth.uid()
        AND tm.role IN ('owner', 'host')
    )
  );

DROP POLICY IF EXISTS "update_own_technicians" ON technicians;
CREATE POLICY "update_own_technicians" ON technicians FOR UPDATE
  TO authenticated
  USING (
    owner_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM team_members tm
      WHERE tm.owner_id = technicians.owner_id
        AND tm.member_user_id = auth.uid()
        AND tm.role IN ('owner', 'host')
    )
  )
  WITH CHECK (
    owner_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM team_members tm
      WHERE tm.owner_id = technicians.owner_id
        AND tm.member_user_id = auth.uid()
        AND tm.role IN ('owner', 'host')
    )
  );

DROP POLICY IF EXISTS "delete_own_technicians" ON technicians;
CREATE POLICY "delete_own_technicians" ON technicians FOR DELETE
  TO authenticated
  USING (
    owner_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM team_members tm
      WHERE tm.owner_id = technicians.owner_id
        AND tm.member_user_id = auth.uid()
        AND tm.role IN ('owner', 'host')
    )
  );
