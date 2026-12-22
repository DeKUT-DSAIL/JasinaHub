-- RLS isolation and exclusive transcription claims.
-- Run with: supabase test db

BEGIN;

SELECT plan(4);

CREATE TEMP TABLE rls_claim_ctx (
  key text PRIMARY KEY,
  val uuid
);

CREATE OR REPLACE FUNCTION pg_temp.create_auth_user(p_email text)
RETURNS uuid
LANGUAGE plpgsql
AS $$
DECLARE
  uid uuid := gen_random_uuid();
BEGIN
  INSERT INTO auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    confirmation_token,
    recovery_token,
    email_change,
    email_change_token_new,
    email_change_token_current,
    phone_change,
    phone_change_token,
    reauthentication_token
  ) VALUES (
    '00000000-0000-0000-0000-000000000000',
    uid,
    'authenticated',
    'authenticated',
    p_email,
    'password',
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    jsonb_build_object(
      'first_name', 'Test',
      'last_name', 'User',
      'phone_number', '0000000000'
    ),
    now(),
    now(),
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    ''
  );

  RETURN uid;
END;
$$;

INSERT INTO rls_claim_ctx (key, val)
VALUES
  ('speaker', pg_temp.create_auth_user('rls-speaker@jasina.test')),
  ('regular', pg_temp.create_auth_user('rls-regular@jasina.test')),
  ('unapproved', pg_temp.create_auth_user('rls-unapproved@jasina.test')),
  ('transcriber_a', pg_temp.create_auth_user('rls-transcriber-a@jasina.test')),
  ('transcriber_b', pg_temp.create_auth_user('rls-transcriber-b@jasina.test'));

UPDATE public.profiles
SET transcription_approved = true
WHERE id IN (
  (SELECT val FROM rls_claim_ctx WHERE key = 'transcriber_a'),
  (SELECT val FROM rls_claim_ctx WHERE key = 'transcriber_b')
);

INSERT INTO public.categories (id, name, description)
VALUES (
  'a1111111-1111-4111-8111-111111111111',
  'RLS claim fixtures',
  'Rows used only by rls_and_claim.sql'
);

INSERT INTO public.questions (id, category_id, question_text, order_index)
VALUES
  (
    'a2222222-2222-4222-8222-222222222221',
    'a1111111-1111-4111-8111-111111111111',
    'RLS claim fixture question A',
    1
  ),
  (
    'a2222222-2222-4222-8222-222222222222',
    'a1111111-1111-4111-8111-111111111111',
    'RLS claim fixture question B',
    2
  );

INSERT INTO public.voice_responses (
  id,
  user_id,
  question_id,
  audio_file_url,
  duration_seconds,
  status
)
VALUES
  (
    'a3333333-3333-4333-8333-333333333331',
    (SELECT val FROM rls_claim_ctx WHERE key = 'speaker'),
    'a2222222-2222-4222-8222-222222222221',
    'https://example.supabase.co/storage/v1/object/public/voice-recordings/a.webm',
    8,
    'accepted'
  ),
  (
    'a3333333-3333-4333-8333-333333333332',
    (SELECT val FROM rls_claim_ctx WHERE key = 'speaker'),
    'a2222222-2222-4222-8222-222222222222',
    'https://storage.local/voice-recordings/b.webm',
    9,
    'accepted'
  );

DO $$
BEGIN
  IF (
    SELECT count(*)
    FROM public.voice_responses
    WHERE user_id = (SELECT val FROM rls_claim_ctx WHERE key = 'speaker')
  ) <> 2 THEN
    RAISE EXCEPTION 'expected two speaker voice_responses before RLS checks';
  END IF;
END;
$$;

GRANT ALL ON rls_claim_ctx TO authenticated;
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT ON public.voice_responses TO authenticated;
GRANT INSERT ON public.user_roles TO authenticated;
GRANT EXECUTE ON FUNCTION public.claim_random_transcription(uuid) TO authenticated;

SELECT set_config(
  'request.jwt.claim.sub',
  (SELECT val::text FROM rls_claim_ctx WHERE key = 'regular'),
  true
);
SELECT set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', (SELECT val::text FROM rls_claim_ctx WHERE key = 'regular'),
    'role', 'authenticated'
  )::text,
  true
);
SET LOCAL ROLE authenticated;

SELECT is(
  (
    SELECT count(*)::int
    FROM public.voice_responses
    WHERE user_id = (SELECT val FROM rls_claim_ctx WHERE key = 'speaker')
  ),
  0,
  'regular user cannot read another user''s voice_responses'
);

SELECT throws_ok(
  $$
    INSERT INTO public.user_roles (user_id, role)
    VALUES (
      (SELECT val FROM rls_claim_ctx WHERE key = 'regular'),
      'admin'
    )
  $$,
  '42501',
  NULL,
  'regular user cannot insert into user_roles'
);

RESET ROLE;

SELECT set_config(
  'request.jwt.claim.sub',
  (SELECT val::text FROM rls_claim_ctx WHERE key = 'unapproved'),
  true
);
SELECT set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', (SELECT val::text FROM rls_claim_ctx WHERE key = 'unapproved'),
    'role', 'authenticated'
  )::text,
  true
);
SET LOCAL ROLE authenticated;

SELECT throws_ok(
  (
    SELECT format(
      'SELECT * FROM public.claim_random_transcription(%L::uuid)',
      val
    )
    FROM rls_claim_ctx
    WHERE key = 'unapproved'
  ),
  '42501',
  NULL,
  'unapproved user cannot call claim_random_transcription()'
);

RESET ROLE;

CREATE TEMP TABLE rls_claim_results (
  transcriber uuid,
  voice_response_id uuid
);

GRANT ALL ON rls_claim_results TO authenticated;

SELECT set_config(
  'request.jwt.claim.sub',
  (SELECT val::text FROM rls_claim_ctx WHERE key = 'transcriber_a'),
  true
);
SELECT set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', (SELECT val::text FROM rls_claim_ctx WHERE key = 'transcriber_a'),
    'role', 'authenticated'
  )::text,
  true
);
SET LOCAL ROLE authenticated;

INSERT INTO rls_claim_results (transcriber, voice_response_id)
SELECT (SELECT val FROM rls_claim_ctx WHERE key = 'transcriber_a'), c.id
FROM public.claim_random_transcription(
  (SELECT val FROM rls_claim_ctx WHERE key = 'transcriber_a')
) AS c;

RESET ROLE;

SELECT set_config(
  'request.jwt.claim.sub',
  (SELECT val::text FROM rls_claim_ctx WHERE key = 'transcriber_b'),
  true
);
SELECT set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', (SELECT val::text FROM rls_claim_ctx WHERE key = 'transcriber_b'),
    'role', 'authenticated'
  )::text,
  true
);
SET LOCAL ROLE authenticated;

INSERT INTO rls_claim_results (transcriber, voice_response_id)
SELECT (SELECT val FROM rls_claim_ctx WHERE key = 'transcriber_b'), c.id
FROM public.claim_random_transcription(
  (SELECT val FROM rls_claim_ctx WHERE key = 'transcriber_b')
) AS c;

RESET ROLE;

SELECT ok(
  (
    SELECT count(*) = 2
      AND count(DISTINCT voice_response_id) = 2
      AND bool_and(voice_response_id IS NOT NULL)
    FROM rls_claim_results
  )
  AND (
    SELECT count(*) = 2
    FROM public.transcription_locks tl
    JOIN rls_claim_results r
      ON r.voice_response_id = tl.voice_response_id
     AND r.transcriber = tl.user_id
    WHERE tl.expires_at > now()
  ),
  'two approved transcribers claim distinct active locked recordings, including non-supabase.co storage URLs'
);

SELECT * FROM finish();

ROLLBACK;