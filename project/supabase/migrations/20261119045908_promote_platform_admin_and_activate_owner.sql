-- Platform admin: his7am@gmail.com (and hic7am.skills@gmail.com current owner record) gets role admin + active
UPDATE public.profiles SET role = 'admin', account_status = 'active'
WHERE email IN ('his7am@gmail.com', 'hic7am.skills@gmail.com');

-- Make sure the profile is active for the single existing subscriber (owner self-activation for owner accounts created before subscription system)
UPDATE public.profiles SET account_status = 'active'
WHERE id IN (SELECT member_user_id FROM public.team_members WHERE role = 'owner')
AND account_status = 'pending';
