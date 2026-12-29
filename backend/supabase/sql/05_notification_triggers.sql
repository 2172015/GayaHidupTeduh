-- ============================================================================
-- 05_NOTIFICATION_TRIGGERS.SQL — TRIGGER NOTIFIKASI OTOMATIS (REALTIME-READY)
-- WAJIB dijalankan SETELAH 02_seed.sql agar data seeder tidak memicu duplikasi
-- ============================================================================

ALTER TABLE public.notifications REPLICA IDENTITY FULL;

-- 1. Trigger: Pesan Mail Baru (Client <-> Counselor)
CREATE OR REPLACE FUNCTION public.handle_new_mail_message_notification()
RETURNS TRIGGER AS '
DECLARE
  v_client_id    UUID;
  v_counselor_id UUID;
  v_recipient_id UUID;
  v_sender_name  VARCHAR(100);
  v_body         VARCHAR(255);
BEGIN
  SELECT client_user_data_id, counselor_user_data_id
  INTO v_client_id, v_counselor_id
  FROM public.counseling_sessions
  WHERE id = NEW.mail_room_counseling_session_id;

  IF NEW.sender_user_data_id = v_client_id THEN
    v_recipient_id := v_counselor_id;
  ELSIF NEW.sender_user_data_id = v_counselor_id THEN
    v_recipient_id := v_client_id;
  ELSE
    RETURN NEW;
  END IF;

  SELECT full_name INTO v_sender_name
  FROM public.user_data
  WHERE id = NEW.sender_user_data_id;

  v_body := left(
    COALESCE(NULLIF(btrim(NEW.content), ''''), ''Mengirim lampiran baru.''),
    255
  );

  INSERT INTO public.notifications (
    user_data_id, title, body, type, reference_id, is_read
  ) VALUES (
    v_recipient_id,
    left(''Pesan Baru dari '' || COALESCE(v_sender_name, ''Pengguna''), 100),
    v_body,
    ''mail_message'',
    NEW.mail_room_counseling_session_id,
    FALSE
  );

  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_notify_new_mail_message ON public.mail_messages;
CREATE TRIGGER trg_notify_new_mail_message
  AFTER INSERT ON public.mail_messages
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_mail_message_notification();

-- 2. Trigger: Pembayaran Terkonfirmasi (Notifikasi ke Client)
CREATE OR REPLACE FUNCTION public.handle_transaction_paid_notification()
RETURNS TRIGGER AS '
BEGIN
  IF OLD.payment_status IS DISTINCT FROM ''paid'' AND NEW.payment_status = ''paid'' THEN
    INSERT INTO public.notifications (
      user_data_id, title, body, type, reference_id, is_read
    ) VALUES (
      NEW.user_data_id,
      ''Pembayaran Berhasil'',
      ''Pembayaran sesi konselingmu telah dikonfirmasi. Sesi kini berstatus terjadwal.'',
      ''transaction'',
      NEW.id,
      FALSE
    );
  END IF;

  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_notify_transaction_paid ON public.transactions;
CREATE TRIGGER trg_notify_transaction_paid
  AFTER UPDATE OF payment_status ON public.transactions
  FOR EACH ROW EXECUTE FUNCTION public.handle_transaction_paid_notification();

-- 3. Trigger: Perubahan Status Sesi Konseling (Scheduled, Completed, Cancelled)
CREATE OR REPLACE FUNCTION public.handle_counseling_session_status_notification()
RETURNS TRIGGER AS '
DECLARE
  v_client_name    VARCHAR(100);
  v_counselor_name VARCHAR(100);
  v_schedule_date  DATE;
  v_start_time     TIME;
  v_schedule_label TEXT := '''';
BEGIN
  IF OLD.status IS NOT DISTINCT FROM NEW.status THEN
    RETURN NEW;
  END IF;

  SELECT full_name INTO v_client_name
  FROM public.user_data
  WHERE id = NEW.client_user_data_id;

  SELECT full_name INTO v_counselor_name
  FROM public.user_data
  WHERE id = NEW.counselor_user_data_id;

  SELECT schedule_date, start_time
  INTO v_schedule_date, v_start_time
  FROM public.counseling_schedules
  WHERE id = NEW.counseling_schedule_id;

  IF v_schedule_date IS NOT NULL AND v_start_time IS NOT NULL THEN
    v_schedule_label := '' pada ''
      || to_char(v_schedule_date, ''DD Mon YYYY'')
      || '' pukul ''
      || to_char(v_start_time, ''HH24:MI'');
  END IF;

  IF NEW.status = ''scheduled'' THEN
    INSERT INTO public.notifications (
      user_data_id, title, body, type, reference_id, is_read
    ) VALUES (
      NEW.counselor_user_data_id,
      ''Booking Sesi Baru'',
      left(
        COALESCE(v_client_name, ''Klien'') || '' telah menjadwalkan sesi konseling'' || v_schedule_label || ''.'',
        255
      ),
      ''session'',
      NEW.id,
      FALSE
    );

  ELSIF NEW.status = ''completed'' THEN
    INSERT INTO public.notifications (
      user_data_id, title, body, type, reference_id, is_read
    ) VALUES (
      NEW.client_user_data_id,
      ''Sesi Konseling Selesai'',
      left(
        ''Sesi bersama '' || COALESCE(v_counselor_name, ''Konselor'') || '' telah selesai. Bagikan ulasanmu!'',
        255
      ),
      ''session'',
      NEW.id,
      FALSE
    );

  ELSIF OLD.status IN (''scheduled'', ''ongoing'') AND NEW.status = ''cancelled'' THEN
    INSERT INTO public.notifications (
      user_data_id, title, body, type, reference_id, is_read
    ) VALUES (
      NEW.counselor_user_data_id,
      ''Sesi Konseling Dibatalkan'',
      left(
        ''Sesi bersama '' || COALESCE(v_client_name, ''Klien'') || v_schedule_label || '' telah dibatalkan.'',
        255
      ),
      ''session'',
      NEW.id,
      FALSE
    );
  END IF;

  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_notify_session_status ON public.counseling_sessions;
CREATE TRIGGER trg_notify_session_status
  AFTER UPDATE OF status ON public.counseling_sessions
  FOR EACH ROW EXECUTE FUNCTION public.handle_counseling_session_status_notification();

-- 4. Trigger: Catatan Konselor Baru (Notifikasi ke Client)
CREATE OR REPLACE FUNCTION public.handle_new_counseling_note_notification()
RETURNS TRIGGER AS '
DECLARE
  v_client_id      UUID;
  v_counselor_name VARCHAR(100);
BEGIN
  SELECT cs.client_user_data_id, p.full_name
  INTO v_client_id, v_counselor_name
  FROM public.counseling_sessions cs
  JOIN public.user_data p ON p.id = cs.counselor_user_data_id
  WHERE cs.id = NEW.counseling_session_id;

  IF v_client_id IS NOT NULL THEN
    INSERT INTO public.notifications (
      user_data_id, title, body, type, reference_id, is_read
    ) VALUES (
      v_client_id,
      ''Catatan Konselor Baru'',
      left(
        COALESCE(v_counselor_name, ''Konselormu'') || '' menambahkan catatan baru untuk sesi konselingmu.'',
        255
      ),
      ''session'',
      NEW.counseling_session_id,
      FALSE
    );
  END IF;

  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_notify_new_counseling_note ON public.counseling_notes;
CREATE TRIGGER trg_notify_new_counseling_note
  AFTER INSERT ON public.counseling_notes
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_counseling_note_notification();

-- 5. Trigger: Voucher Baru Diterima (Notifikasi ke Client)
CREATE OR REPLACE FUNCTION public.handle_new_user_voucher_notification()
RETURNS TRIGGER AS '
DECLARE
  v_code  VARCHAR(20);
  v_title VARCHAR(100);
BEGIN
  SELECT code, title INTO v_code, v_title
  FROM public.vouchers
  WHERE id = NEW.voucher_id;

  INSERT INTO public.notifications (
    user_data_id, title, body, type, reference_id, is_read
  ) VALUES (
    NEW.user_data_id,
    ''Voucher Baru Tersedia!'',
    left(
      ''Kamu mendapatkan voucher '' || COALESCE(v_title, '''') || '' (kode: '' || COALESCE(v_code, ''-'') || '').'',
      255
    ),
    ''voucher'',
    NEW.id,
    FALSE
  );

  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_notify_new_user_voucher ON public.user_vouchers;
CREATE TRIGGER trg_notify_new_user_voucher
  AFTER INSERT ON public.user_vouchers
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user_voucher_notification();

-- 6. Trigger: Pencapaian (Achievement) Baru Diraih (Notifikasi ke Client)
CREATE OR REPLACE FUNCTION public.handle_new_user_achievement_notification()
RETURNS TRIGGER AS '
DECLARE
  v_name VARCHAR(100);
  v_desc VARCHAR(255);
BEGIN
  SELECT name, description INTO v_name, v_desc
  FROM public.achievements
  WHERE id = NEW.achievement_id;

  INSERT INTO public.notifications (
    user_data_id, title, body, type, reference_id, is_read
  ) VALUES (
    NEW.user_data_id,
    left(''Pencapaian Baru: '' || COALESCE(v_name, ''Hebat!''), 100),
    left(COALESCE(v_desc, ''Selamat atas konsistensimu merawat kesehatan mental!''), 255),
    ''achievement'',
    NEW.achievement_id,
    FALSE
  );

  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_notify_new_user_achievement ON public.user_achievements;
CREATE TRIGGER trg_notify_new_user_achievement
  AFTER INSERT ON public.user_achievements
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user_achievement_notification();

-- 7. Trigger: Hasil Verifikasi Konselor (Disetujui / Ditolak oleh Admin via verification_reviews)
CREATE OR REPLACE FUNCTION public.handle_counselor_verification_notification()
RETURNS TRIGGER AS '
DECLARE
  v_counselor_id UUID;
BEGIN
  SELECT counselor_detail_user_data_id INTO v_counselor_id
  FROM public.verification_requests
  WHERE id = NEW.verification_request_id;

  IF v_counselor_id IS NULL THEN
    RETURN NEW;
  END IF;

  IF NEW.decision = ''approved'' THEN
    INSERT INTO public.notifications (
      user_data_id, title, body, type, reference_id, is_read
    ) VALUES (
      v_counselor_id,
      ''Verifikasi Konselor Disetujui'',
      ''Selamat! Status konselor terverifikasimu kini aktif.'',
      ''verification'',
      NEW.verification_request_id,
      FALSE
    );
  ELSIF NEW.decision = ''rejected'' THEN
    INSERT INTO public.notifications (
      user_data_id, title, body, type, reference_id, is_read
    ) VALUES (
      v_counselor_id,
      ''Pengajuan Verifikasi Ditolak'',
      left(
        COALESCE(
          NULLIF(btrim(NEW.note), ''''),
          ''Pengajuan verifikasi profesi/spesialisasimu belum disetujui. Silakan periksa kembali dokumen pendukung.''
        ),
        255
      ),
      ''verification'',
      NEW.verification_request_id,
      FALSE
    );
  END IF;

  RETURN NEW;
END;
' LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_notify_counselor_verification ON public.verification_reviews;
CREATE TRIGGER trg_notify_counselor_verification
  AFTER INSERT ON public.verification_reviews
  FOR EACH ROW EXECUTE FUNCTION public.handle_counselor_verification_notification();