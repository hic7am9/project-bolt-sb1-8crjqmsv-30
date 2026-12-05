-- Add role to my_access_state so the client can know platform-admin status
CREATE OR REPLACE FUNCTION public.my_access_state()
RETURNS jsonb
LANGUAGE plpgsql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
v_profile public.profiles%ROWTYPE;
v_role text;
BEGIN
SELECT role INTO v_role FROM public.profiles WHERE id = auth.uid();
IF v_role = 'admin' THEN
RETURN json_build_object('state', 'active', 'role', 'admin', 'subscription_ends_at', NULL, 'blocked_reason', NULL);
END IF;

SELECT * INTO v_profile FROM public.profiles WHERE id = auth.uid();
IF NOT FOUND THEN
RETURN json_build_object('state', 'pending', 'role', 'user', 'subscription_ends_at', NULL, 'blocked_reason', NULL);
END IF;

-- Team members inherit the owner's subscription state.
IF v_role IS DISTINCT FROM 'owner' THEN
SELECT p.* INTO v_profile
FROM public.team_members tm
JOIN public.profiles p ON p.id = tm.owner_id
WHERE tm.member_user_id = auth.uid() AND tm.role != 'owner'
LIMIT 1;
IF NOT FOUND THEN
RETURN json_build_object('state', 'active', 'role', 'user', 'subscription_ends_at', NULL, 'blocked_reason', NULL);
END IF;
END IF;

IF v_profile.account_status = 'blocked' THEN
RETURN json_build_object('state', 'blocked', 'role', 'user', 'subscription_ends_at', v_profile.subscription_ends_at, 'blocked_reason', v_profile.blocked_reason);
END IF;
IF v_profile.account_status = 'suspended' THEN
RETURN json_build_object('state', 'suspended', 'role', 'user', 'subscription_ends_at', v_profile.subscription_ends_at, 'blocked_reason', v_profile.blocked_reason);
END IF;
IF v_profile.account_status = 'pending' THEN
RETURN json_build_object('state', 'pending', 'role', 'user', 'subscription_ends_at', NULL, 'blocked_reason', NULL);
END IF;
IF v_profile.subscription_ends_at IS NOT NULL AND v_profile.subscription_ends_at < now() THEN
RETURN json_build_object('state', 'expired', 'role', 'user', 'subscription_ends_at', v_profile.subscription_ends_at, 'blocked_reason', NULL);
END IF;
RETURN json_build_object('state', 'active', 'role', 'user', 'subscription_ends_at', v_profile.subscription_ends_at, 'blocked_reason', NULL);
END;
$function$;
