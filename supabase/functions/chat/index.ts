// Edge Function: /chat — Proksi Gemini API untuk chat & koreksi
// Deploy: supabase functions deploy chat
// Secrets needed:
//   GEMINI_API_KEY — Google AI Studio / Gemini API key

import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const GEMINI_API_KEY = Deno.env.get("GEMINI_API_KEY")!;
const GEMINI_MODEL = "gemini-2.5-flash";

interface ChatRequest {
  message: string;
  personality_id: string;
  system_prompt: string;
  history?: Array<{ role: string; content: string }>;
  custom_api_key?: string;
  custom_endpoint?: string;
}

interface Correction {
  original: string;
  corrected: string;
  explanation: string;
  type: "grammar" | "vocabulary" | "spelling" | "punctuation";
}

serve(async (req) => {
  // CORS headers
  const corsHeaders = {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Headers":
      "authorization, x-client-info, apikey, content-type",
  };

  // Handle preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // Validate auth
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Missing auth" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_ANON_KEY")!,
      {
        global: { headers: { Authorization: authHeader } },
      }
    );

    // Verify user
    const {
      data: { user },
      error: authError,
    } = await supabase.auth.getUser();
    if (authError || !user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Parse request body
    const body: ChatRequest = await req.json();
    const { message, personality_id, system_prompt, history, custom_api_key, custom_endpoint } = body;

    if (!message || !personality_id || !system_prompt) {
      return new Response(
        JSON.stringify({ error: "Missing required fields" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Build Gemini conversation
    const contents: Array<{ role: string; parts: Array<{ text: string }> }> =
      [];

    // Add history
    if (history && history.length > 0) {
      for (const msg of history) {
        contents.push({
          role: msg.role === "user" ? "user" : "model",
          parts: [{ text: msg.content }],
        });
      }
    }

    // Add current message
    contents.push({
      role: "user",
      parts: [{ text: message }],
    });

    // Call Gemini API (or Custom API)
    const apiKey = custom_api_key && custom_api_key.trim() !== "" ? custom_api_key : GEMINI_API_KEY;
    const baseUrl = custom_endpoint && custom_endpoint.trim() !== "" 
      ? custom_endpoint 
      : `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent?key=${apiKey}`;

    // If custom_endpoint is provided, we might still need to append the key if it's a Gemini compatible endpoint
    const url = baseUrl.includes("?") || !custom_endpoint ? baseUrl : `${baseUrl}?key=${apiKey}`;

    const geminiResponse = await fetch(
      url,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents,
          systemInstruction: {
            parts: [{ text: system_prompt }],
          },
          generationConfig: {
            temperature: 0.8,
            topP: 0.95,
            topK: 40,
            maxOutputTokens: 1024,
          },
        }),
      }
    );

    if (!geminiResponse.ok) {
      const errText = await geminiResponse.text();
      console.error("Gemini API error:", errText);
      return new Response(
        JSON.stringify({ error: "AI service unavailable" }),
        { status: 502, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const geminiData = await geminiResponse.json();
    let reply =
      geminiData?.candidates?.[0]?.content?.parts?.[0]?.text ??
      "Sorry, I couldn't generate a response.";

    // Try to extract corrections from the response
    let corrections: Correction[] = [];
    try {
      // Look for JSON corrections block in the response
      const correctionMatch = reply.match(
        /\{[\s\S]*"corrections"[\s\S]*\{[\s\S]*\}[\s\S]*\}[\s\S]*\}/
      );
      if (correctionMatch) {
        const parsed = JSON.parse(correctionMatch[0]);
        corrections = parsed.corrections || [];
        // Remove the JSON corrections block from the display text
        reply = reply.replace(correctionMatch[0], "").trim();
      }
    } catch {
      // If parsing fails, just return the plain text — no corrections
    }

    return new Response(
      JSON.stringify({
        reply: reply.trim(),
        corrections: corrections.length > 0 ? corrections : null,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error) {
    console.error("Chat function error:", error);
    return new Response(JSON.stringify({ error: "Internal server error" }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
