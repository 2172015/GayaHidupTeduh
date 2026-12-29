import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function cleanPlainText(raw: string): string {
  return raw
    .replace(/\*\*/g, "")
    .replace(/^#+\s*/gm, "")
    .replace(/^\s*[-*•]\s+/gm, "")
    .replace(/\s+/g, " ")
    .trim();
}

function sleep(ms: number) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function isRetryableError(status: number, message: string): boolean {
  if ([429, 500, 502, 503, 504].includes(status)) return true;
  const lower = message.toLowerCase();
  return (
    lower.includes("high demand") ||
    lower.includes("overloaded") ||
    lower.includes("unavailable") ||
    lower.includes("try again") ||
    lower.includes("rate limit")
  );
}

/**
 * Hook RAG-ready untuk membatasi scope saran LLM.
 * Ke depannya fungsi ini tinggal diganti dengan query similarity search (pgvector)
 * ke tabel modul/pengetahuan resmi dari konselor Gaya Hidup Teduh.
 */
async function retrieveCounselorContext(params: {
  attentionLabels: string[];
  positiveLabels: string[];
}): Promise<string> {
  const guidelines: string[] = [
    "Gunakan bahasa Indonesia yang hangat, empatik, singkat, dan tidak menghakimi.",
    "Dilarang mendiagnosis gangguan mental, menyebut nama penyakit klinis, atau menyarankan obat-obatan.",
    "Batasi saran hanya pada langkah pemulihan harian yang ringan, aman, dan konkret (misalnya teknik napas perlahan, grounding 5-4-3-2-1, jeda dari layar gawai, istirahat tidur cukup, aktivitas fisik ringan, atau menulis refleksi di Me & My Everyday Story).",
    "Jika ada emosi positif yang sedang rendah (seperti Bahagia, Tenang, Puas, atau Energi), berikan apresiasi atas kejujuran pengguna dan sarankan satu langkah kecil yang ramah untuk memulihkan daya atau menumbuhkan rasa cukup.",
    "Jika beberapa dimensi menunjukkan beban emosional yang berat secara bersamaan, ingatkan dengan lembut bahwa pengguna dapat menjadwalkan sesi konseling bersama konselor profesional di aplikasi Gaya Hidup Teduh.",
  ];

  if (params.attentionLabels.length > 0) {
    guidelines.push(
      `Fokus perhatian hari ini: ${params.attentionLabels.join(", ")}.`
    );
  }
  if (params.positiveLabels.length > 0) {
    guidelines.push(
      `Kekuatan/penopang hari ini: ${params.positiveLabels.join(", ")}.`
    );
  }

  return guidelines.map((g, i) => `${i + 1}. ${g}`).join("\n");
}

async function callGeminiModelOnce(params: {
  apiKey: string;
  model: string;
  systemPrompt: string;
  userPrompt: string;
  thinkingMode: "minimal" | "budget0" | "none";
}): Promise<{
  ok: boolean;
  status: number;
  text: string;
  errorMessage: string;
  finishReason: string;
}> {
  const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(
    params.model
  )}:generateContent?key=${encodeURIComponent(params.apiKey)}`;

  const generationConfig: Record<string, unknown> = {
    temperature: 0.4,
    maxOutputTokens: 4096,
  };

  if (params.thinkingMode === "minimal") {
    generationConfig.thinkingConfig = { thinkingLevel: "minimal" };
  } else if (params.thinkingMode === "budget0") {
    generationConfig.thinkingConfig = { thinkingBudget: 0 };
  }

  const res = await fetch(endpoint, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      systemInstruction: {
        parts: [{ text: params.systemPrompt }],
      },
      contents: [
        {
          role: "user",
          parts: [{ text: params.userPrompt }],
        },
      ],
      generationConfig,
    }),
  });

  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    return {
      ok: false,
      status: res.status,
      text: "",
      errorMessage:
        data?.error?.message ?? `Gemini API error (HTTP ${res.status})`,
      finishReason: "",
    };
  }

  const candidate = data?.candidates?.[0];
  const finishReason = String(candidate?.finishReason ?? "");
  const parts = candidate?.content?.parts;

  const rawText = Array.isArray(parts)
    ? parts
        .filter((p: Record<string, unknown>) => !p?.thought)
        .map((p: Record<string, unknown>) =>
          typeof p?.text === "string" ? p.text : ""
        )
        .join(" ")
    : "";

  const cleaned = cleanPlainText(rawText);
  if (!cleaned) {
    console.warn(
      `Gemini empty text (model=${
        params.model
      }, finishReason=${finishReason}, usage=${JSON.stringify(
        data?.usageMetadata ?? {}
      )})`
    );
  }

  return {
    ok: true,
    status: res.status,
    text: cleaned,
    errorMessage: "",
    finishReason,
  };
}

async function callGemini(params: {
  systemPrompt: string;
  userPrompt: string;
}): Promise<string> {
  const apiKey = (Deno.env.get("GEMINI_API_KEY") ?? "").trim();
  if (!apiKey) {
    throw new Error("GEMINI_API_KEY belum dikonfigurasi di Supabase Secrets.");
  }

  const primaryModel = (
    Deno.env.get("GEMINI_MODEL") ?? "gemini-4-hydrogen"
  ).trim();
  const fallbackEnv = (Deno.env.get("GEMINI_FALLBACK_MODELS") ?? "")
    .split(",")
    .map((m) => m.trim())
    .filter(Boolean);

  const modelsToTry = Array.from(new Set([primaryModel, ...fallbackEnv]));
  let lastError = "Gagal menghasilkan ringkasan Gemini.";

  for (const model of modelsToTry) {
    // Urutan mode thinking: coba minimal -> jika 400 (tidak didukung) coba budget0 -> none
    let thinkingMode: "minimal" | "budget0" | "none" = "minimal";

    for (let attempt = 1; attempt <= 3; attempt++) {
      const result = await callGeminiModelOnce({
        apiKey,
        model,
        systemPrompt: params.systemPrompt,
        userPrompt: params.userPrompt,
        thinkingMode,
      });

      if (result.ok && result.text) {
        return result.text;
      }

      // Jika model menolak parameter thinkingConfig (HTTP 400), turunkan mode tanpa buang retry
      if (!result.ok && result.status === 400 && thinkingMode !== "none") {
        const lowerErr = result.errorMessage.toLowerCase();
        if (
          lowerErr.includes("thinking") ||
          lowerErr.includes("unknown name")
        ) {
          thinkingMode = thinkingMode === "minimal" ? "budget0" : "none";
          attempt -= 1;
          continue;
        }
      }

      lastError = result.ok
        ? `Teks ringkasan Gemini kosong (finishReason=${
            result.finishReason || "unknown"
          }).`
        : result.errorMessage;

      const shouldRetry =
        (result.ok && !result.text) ||
        isRetryableError(result.status, result.errorMessage);

      if (shouldRetry && attempt < 3) {
        await sleep(attempt * 1200);
        continue;
      }

      break;
    }
  }

  throw new Error(lastError);
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  let adminClient: ReturnType<typeof createClient> | null = null;
  let callerId = "";
  let targetDiaryCreatedAt = "";
  let targetMoodCreatedAt = "";

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) return jsonResponse({ error: "Unauthorized" }, 401);

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

    const userClient = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: authData, error: authErr } = await userClient.auth.getUser();
    if (authErr || !authData.user) {
      return jsonResponse({ error: "Sesi login tidak valid." }, 401);
    }
    callerId = authData.user.id;

    const body = await req.json();
    const type = String(body?.type ?? "")
      .trim()
      .toLowerCase();
    adminClient = createClient(supabaseUrl, serviceRoleKey);

    // =========================================================================
    // 1. RINGKASAN DIARY (ME & MY EVERYDAY STORY) — MINIMAL 2 ASPEK TERISI
    // =========================================================================
    if (type === "diary") {
      const diaryCreatedAt = String(body?.diary_created_at ?? "").trim();
      if (!diaryCreatedAt) {
        return jsonResponse({ error: "diary_created_at wajib diisi." }, 400);
      }
      targetDiaryCreatedAt = diaryCreatedAt;

      const { data: diary, error: diaryErr } = await adminClient
        .from("diaries")
        .select(
          `
            created_at, user_data_id, title,
            diary_details(
              content,
              diary_aspects(aspect_category, question)
            )
          `
        )
        .eq("created_at", diaryCreatedAt)
        .eq("user_data_id", callerId)
        .is("deleted_at", null)
        .single();

      if (diaryErr || !diary) {
        return jsonResponse({ error: "Catatan diary tidak ditemukan." }, 404);
      }

      const rawDetails = Array.isArray(diary.diary_details)
        ? diary.diary_details
        : [];

      const filledEntries = rawDetails
        .map((d: Record<string, unknown>) => {
          const content = String(d?.content ?? "").trim();
          const aspectRaw = d?.diary_aspects;
          const aspect = Array.isArray(aspectRaw)
            ? (aspectRaw[0] as Record<string, unknown> | undefined)
            : (aspectRaw as Record<string, unknown> | undefined);
          return {
            category: String(aspect?.aspect_category ?? "Aspek"),
            content,
          };
        })
        .filter((e) => e.content.length > 0);

      if (filledEntries.length < 2) {
        await adminClient
          .from("diaries")
          .update({ ai_summary: null })
          .eq("created_at", diaryCreatedAt)
          .eq("user_data_id", callerId);

        return jsonResponse({
          skipped: true,
          reason: "MIN_ASPECTS_NOT_MET",
          filled_count: filledEntries.length,
          ai_summary: null,
        });
      }

      const diaryBlock = filledEntries
        .map((e) => `- ${e.category}: ${e.content}`)
        .join("\n");

      const systemPrompt = [
        "Kamu adalah pendamping refleksi harian yang hangat dan objektif pada fitur Me & My Everyday Story di aplikasi Gaya Hidup Teduh.",
        "Tugasmu HANYA menyimpulkan keseharian pengguna berdasarkan catatan diary yang tertulis.",
        "Aturan wajib:",
        "1. Tulis dalam Bahasa Indonesia yang alami, hangat, dan suportif.",
        "2. Buat tepat 1 paragraf ringkas berisi 2 hingga 4 kalimat (maksimal 75 kata).",
        "3. Hanya rangkum fakta, perasaan, atau aktivitas yang benar-benar ditulis pengguna; dilarang mengarang atau berspekulasi.",
        "4. Dilarang memberikan diagnosis medis/psikologis atau nasihat klinis.",
        "5. Keluarkan teks polos tanpa markdown (tanpa tanda bintang, bullet, atau judul).",
      ].join("\n");

      const userPrompt = [
        `Judul Diary: ${diary.title || "Catatan Hari Ini"}`,
        "Isi Aspek Diary:",
        diaryBlock,
        "",
        "Buat ringkasan keseharian dari catatan di atas dalam 1 paragraf Bahasa Indonesia.",
      ].join("\n");

      const summary = await callGemini({ systemPrompt, userPrompt });

      await adminClient
        .from("diaries")
        .update({ ai_summary: summary })
        .eq("created_at", diaryCreatedAt)
        .eq("user_data_id", callerId);

      return jsonResponse({
        skipped: false,
        filled_count: filledEntries.length,
        ai_summary: summary,
      });
    }

    // =========================================================================
    // 2. RINGKASAN MOOD TRACKER (POHON KEHIDUPAN) — RAG-READY
    // =========================================================================
    if (type === "mood") {
      const moodCreatedAt = String(body?.mood_record_created_at ?? "").trim();
      const recordedDate = String(body?.recorded_date ?? "").trim();

      if (!moodCreatedAt && !recordedDate) {
        return jsonResponse(
          { error: "mood_record_created_at atau recorded_date wajib diisi." },
          400
        );
      }
      targetMoodCreatedAt = moodCreatedAt;

      let query = adminClient
        .from("mood_records")
        .select(
          `
            created_at, user_data_id, recorded_date,
            mood_details(
              score,
              mood_dimensions(id, dimension, is_negative)
            )
          `
        )
        .eq("user_data_id", callerId);

      if (moodCreatedAt) {
        query = query.eq("created_at", moodCreatedAt);
      } else {
        query = query.eq("recorded_date", recordedDate);
      }

      const { data: moodRecord, error: moodErr } = await query.single();

      if (moodErr || !moodRecord) {
        return jsonResponse({ error: "Catatan mood tidak ditemukan." }, 404);
      }
      targetMoodCreatedAt = String(moodRecord.created_at ?? moodCreatedAt);

      const rawDetails = Array.isArray(moodRecord.mood_details)
        ? moodRecord.mood_details
        : [];

      const scores = rawDetails
        .map((d: Record<string, unknown>) => {
          const score = Number(d?.score ?? 3);
          const dimRaw = d?.mood_dimensions;
          const dim = Array.isArray(dimRaw)
            ? (dimRaw[0] as Record<string, unknown> | undefined)
            : (dimRaw as Record<string, unknown> | undefined);
          return {
            dimension: String(dim?.dimension ?? "Emosi"),
            isNegative: Boolean(dim?.is_negative),
            score,
          };
        })
        .filter((s) => s.dimension.length > 0);

      if (scores.length === 0) {
        return jsonResponse({ error: "Detail skor mood kosong." }, 400);
      }

      const attentionItems = scores.filter(
        (s) => (!s.isNegative && s.score <= 2) || (s.isNegative && s.score >= 4)
      );
      const positiveSupportItems = scores.filter(
        (s) => !s.isNegative && s.score >= 4
      );

      const ragContext = await retrieveCounselorContext({
        attentionLabels: attentionItems.map(
          (a) =>
            `${a.dimension} (${a.score}/5, ${
              a.isNegative
                ? "emosi negatif tinggi"
                : "emosi positif sedang rendah"
            })`
        ),
        positiveLabels: positiveSupportItems.map(
          (p) => `${p.dimension} (${p.score}/5)`
        ),
      });

      const scoreLines = scores
        .map(
          (s) =>
            `- ${s.dimension} (${s.isNegative ? "negatif" : "positif"}): ${
              s.score
            }/5`
        )
        .join("\n");

      const attentionBlock =
        attentionItems.length > 0
          ? attentionItems
              .map(
                (a) =>
                  `- ${a.dimension} (${a.score}/5 — ${
                    a.isNegative
                      ? "intensitas emosi negatif sedang tinggi"
                      : "dimensi positif sedang rendah/menurun"
                  })`
              )
              .join("\n")
          : "- Tidak ada dimensi yang menunjukkan tekanan ekstrem hari ini.";

      const systemPrompt = [
        "Kamu adalah pendamping kesejahteraan emosional pada fitur Pohon Kehidupan di aplikasi Gaya Hidup Teduh.",
        "Gunakan panduan resmi berikut sebagai batas ruang lingkup jawabanmu (jangan berspekulasi di luar panduan):",
        ragContext,
        "",
        "Format jawaban wajib:",
        "- Bahasa Indonesia saja, teks polos 1 paragraf (3 hingga 4 kalimat, maksimal 90 kata), tanpa markdown/bullet/judul.",
        "- Kalimat pertama merangkum kondisi suasana hati keseluruhan hari ini.",
        "- Kalimat berikutnya membahas dimensi yang perlu perhatian (baik emosi positif yang sedang rendah maupun emosi negatif yang sedang tinggi) beserta 1–2 langkah praktis yang aman dan bisa langsung dilakukan hari ini.",
        "- Jika semua dimensi relatif seimbang atau baik, apresiasi kondisi tersebut dan berikan 1 saran ringan untuk merawatnya.",
      ].join("\n");

      const userPrompt = [
        `Tanggal Check-In: ${moodRecord.recorded_date}`,
        "Skor Dimensi Emosi (skala 1 sampai 5):",
        scoreLines,
        "",
        "Dimensi yang Perlu Perhatian:",
        attentionBlock,
        "",
        "Buat ringkasan suasana hati beserta saran praktis yang aman dalam 1 paragraf Bahasa Indonesia.",
      ].join("\n");

      const summary = await callGemini({ systemPrompt, userPrompt });

      await adminClient
        .from("mood_records")
        .update({ ai_summary: summary })
        .eq("created_at", moodRecord.created_at)
        .eq("user_data_id", callerId);

      return jsonResponse({
        ai_summary: summary,
      });
    }

    return jsonResponse(
      { error: `Tipe ringkasan tidak dikenal: ${type}` },
      400
    );
  } catch (err) {
    console.error("ai-summary error:", err);

    // Bersihkan penanda 'pending' agar UI tidak terjebak loading selamanya
    if (adminClient && callerId) {
      try {
        if (targetDiaryCreatedAt) {
          await adminClient
            .from("diaries")
            .update({ ai_summary: null })
            .eq("created_at", targetDiaryCreatedAt)
            .eq("user_data_id", callerId)
            .eq("ai_summary", "pending");
        }
        if (targetMoodCreatedAt) {
          await adminClient
            .from("mood_records")
            .update({ ai_summary: null })
            .eq("created_at", targetMoodCreatedAt)
            .eq("user_data_id", callerId)
            .eq("ai_summary", "pending");
        }
      } catch (cleanupErr) {
        console.error("ai-summary pending cleanup error:", cleanupErr);
      }
    }

    return jsonResponse(
      { error: err instanceof Error ? err.message : "Internal server error" },
      500
    );
  }
});
