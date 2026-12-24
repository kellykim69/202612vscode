ALTER TABLE public.posts
  ADD COLUMN IF NOT EXISTS author_id uuid REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.posts ENABLE ROW LEVEL SECURITY;

DO $$
DECLARE
  existing_policy record;
BEGIN
  FOR existing_policy IN
    SELECT policyname
    FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'posts'
  LOOP
    EXECUTE format('DROP POLICY %I ON public.posts', existing_policy.policyname);
  END LOOP;
END
$$;

REVOKE ALL PRIVILEGES ON TABLE public.posts FROM PUBLIC;
REVOKE ALL PRIVILEGES ON TABLE public.posts FROM anon;
GRANT SELECT, INSERT ON TABLE public.posts TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.posts TO authenticated;

CREATE POLICY posts_select_public
  ON public.posts FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY posts_insert_anon
  ON public.posts FOR INSERT
  TO anon
  WITH CHECK (author_id IS NULL);

CREATE POLICY posts_insert_own
  ON public.posts FOR INSERT
  TO authenticated
  WITH CHECK (author_id = (SELECT auth.uid()));

CREATE POLICY posts_update_own
  ON public.posts FOR UPDATE
  TO authenticated
  USING (author_id = (SELECT auth.uid()))
  WITH CHECK (author_id = (SELECT auth.uid()));

CREATE POLICY posts_delete_own
  ON public.posts FOR DELETE
  TO authenticated
  USING (author_id = (SELECT auth.uid()));
