-- ============================================================================
-- 04_STORAGE_BUCKETS.SQL — KONFIGURASI BUCKET & RLS SUPABASE STORAGE
-- Bersifat idempotent (aman dijalankan ulang meski bucket sudah ada)
-- ============================================================================

-- 1. Bucket Publik: Foto Profil (`avatars`, maks 2 MB)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'avatars',
  'avatars',
  TRUE,
  2097152,
  ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO UPDATE SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- 2. Bucket Privat: Lampiran Mailbox (`mail-attachments`, maks 5 MB — siap untuk Modul Mailbox)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'mail-attachments',
  'mail-attachments',
  FALSE,
  5242880,
  ARRAY['application/pdf', 'image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO UPDATE SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- 3. RLS Policies untuk Bucket `avatars`
DROP POLICY IF EXISTS "avatars_public_read" ON storage.objects;
CREATE POLICY "avatars_public_read"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'avatars');

DROP POLICY IF EXISTS "avatars_owner_insert" ON storage.objects;
CREATE POLICY "avatars_owner_insert"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

DROP POLICY IF EXISTS "avatars_owner_update" ON storage.objects;
CREATE POLICY "avatars_owner_update"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  )
  WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

DROP POLICY IF EXISTS "avatars_owner_delete" ON storage.objects;
CREATE POLICY "avatars_owner_delete"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

  -- 4. RLS Policies untuk Bucket Privat `mail-attachments`
-- Struktur path: <counseling_session_id>/<nama_file>
DROP POLICY IF EXISTS "mail_attachments_storage_select" ON storage.objects;
CREATE POLICY "mail_attachments_storage_select"
  ON storage.objects FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'mail-attachments'
    AND EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.id = (storage.foldername(name))[1]
        AND (cs.client_user_data_id = auth.uid() OR cs.counselor_user_data_id = auth.uid())
    )
  );

DROP POLICY IF EXISTS "mail_attachments_storage_insert" ON storage.objects;
CREATE POLICY "mail_attachments_storage_insert"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'mail-attachments'
    AND EXISTS (
      SELECT 1 FROM public.counseling_sessions cs
      WHERE cs.id = (storage.foldername(name))[1]
        AND cs.status <> 'cancelled'
        AND (cs.client_user_data_id = auth.uid() OR cs.counselor_user_data_id = auth.uid())
    )
  );

  -- 5. Bucket Privat: Dokumen Verifikasi Konselor (`verification-documents`, maks 5 MB)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'verification-documents',
  'verification-documents',
  FALSE,
  5242880,
  ARRAY['application/pdf', 'image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO UPDATE SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- Struktur path: <counselor_user_data_id>/<nama_file>
DROP POLICY IF EXISTS "verification_docs_storage_select" ON storage.objects;
CREATE POLICY "verification_docs_storage_select"
  ON storage.objects FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'verification-documents'
    AND (
      (storage.foldername(name))[1] = auth.uid()::text
      OR public.is_admin()
    )
  );

DROP POLICY IF EXISTS "verification_docs_storage_insert" ON storage.objects;
CREATE POLICY "verification_docs_storage_insert"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'verification-documents'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

DROP POLICY IF EXISTS "verification_docs_storage_delete" ON storage.objects;
CREATE POLICY "verification_docs_storage_delete"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'verification-documents'
    AND (
      (storage.foldername(name))[1] = auth.uid()::text
      OR public.is_admin()
    )
  );

-- 6. Bucket Publik: Aset Master Data (`master-assets`, maks 2 MB)
-- Subfolder: achievements/<file>.png dan mood-dimensions/<file>.png
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'master-assets',
  'master-assets',
  TRUE,
  2097152,
  ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO UPDATE SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "master_assets_public_read" ON storage.objects;
CREATE POLICY "master_assets_public_read"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'master-assets');

DROP POLICY IF EXISTS "master_assets_admin_insert" ON storage.objects;
CREATE POLICY "master_assets_admin_insert"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'master-assets' AND public.is_admin());

DROP POLICY IF EXISTS "master_assets_admin_update" ON storage.objects;
CREATE POLICY "master_assets_admin_update"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'master-assets' AND public.is_admin())
  WITH CHECK (bucket_id = 'master-assets' AND public.is_admin());

DROP POLICY IF EXISTS "master_assets_admin_delete" ON storage.objects;
CREATE POLICY "master_assets_admin_delete"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'master-assets' AND public.is_admin());