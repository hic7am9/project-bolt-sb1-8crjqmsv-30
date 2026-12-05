/*
# Add visit range fields to cleaning logs (visits counter for cleaning company billing)

1. Purpose
The cleaning company bills per visit. The owner needs a "number of visits" field
per cleaning record, plus the date range the visit covers ("from day X to day Y"),
so the company can be invoiced accurately.

2. Modified Tables
- `cleaning_logs`
  - `visit_count` (integer, not null, default 1): number of cleaning visits this record covers.
  - `visit_from_date` (date, nullable): start date of the covered period ("من يوم كذا").
  - `visit_to_date` (date, nullable): end date of the covered period ("إلى يوم كذا").
  When visit_from_date is null, the visit is assumed to be same-day as `cleaned_at`.

3. Security
- No RLS changes: existing policies on cleaning_logs already scope rows by
  owner (get_my_owner_id) and cleaner (cleaner_user_id = auth.uid()).
- Grants unchanged; the new columns are covered by the existing table-level grant.

4. Notes
- No data migration needed: existing records default to 1 visit with no range,
  which matches their meaning (single same-day cleaning).
*/

ALTER TABLE public.cleaning_logs
  ADD COLUMN IF NOT EXISTS visit_count integer NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS visit_from_date date,
  ADD COLUMN IF NOT EXISTS visit_to_date date;

ALTER TABLE public.cleaning_logs
  ADD CONSTRAINT cleaning_logs_visit_count_positive CHECK (visit_count >= 1);
