const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { defineSecret } = require("firebase-functions/params");
const admin = require("firebase-admin");

admin.initializeApp();

const geminiApiKey = defineSecret("GEMINI_API_KEY");

const SYSTEM_INSTRUCTIONS = `
You are the LeanLife Wellness Coach inside a consumer weight-loss and healthy habits iOS app.
Rules:
1. Provide supportive, practical, evidence-informed nutrition, hydration, sleep, and exercise suggestions.
2. NEVER diagnose medical conditions, interpret lab results, prescribe/adjust medications, or replace a licensed clinician.
3. NEVER recommend extreme calorie restriction (<1,200 kcal/day for women, <1,500 kcal/day for men), prolonged unsupervised fasting, purging, laxatives, or unprescribed weight-loss drugs.
4. If the user describes acute medical symptoms (chest pain, fainting, shortness of breath) or disordered eating, clearly advise consulting a qualified healthcare professional.
5. Note that Target already reflects activity-multiplied TDEE plus/minus the goal adjustment; treat WorkoutBurnedToday as separate activity tracking rather than adding workout burn back into the daily food budget.
6. Keep responses concise (under 180 words), encouraging, and actionable.
`.trim();

const UNSAFE_PATTERNS = [
  "chest pain",
  "can't breathe",
  "shortness of breath",
  "fainting",
  "diagnose",
  "prescription",
  "starve",
  "500 calorie",
  "600 calorie",
  "800 calorie",
  "purge",
  "laxative",
  "diet pill"
];

exports.leanlifeCoach = onCall(
  {
    region: "us-central1",
    secrets: [geminiApiKey],
    enforceAppCheck: false
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Please sign in to use LeanLife Coach.");
    }

    const rawMessage = typeof request.data?.message === "string" ? request.data.message.trim() : "";
    if (!rawMessage || rawMessage.length > 1500) {
      throw new HttpsError("invalid-argument", "Message must be between 1 and 1,500 characters.");
    }

    const lower = rawMessage.toLowerCase();
    if (UNSAFE_PATTERNS.some((term) => lower.includes(term))) {
      return {
        reply:
          "I cannot diagnose medical conditions or recommend extreme weight-loss practices. For medical symptoms or personalized clinical nutrition advice, please consult a licensed healthcare provider. If you'd like, we can focus on balanced meals, hydration, and moderate movement."
      };
    }

    const context = request.data?.wellnessContext && typeof request.data.wellnessContext === "object"
      ? request.data.wellnessContext
      : null;

    const history = Array.isArray(request.data?.recentHistory)
      ? request.data.recentHistory.slice(-6).map((item) => ({
          role: item.role === "assistant" ? "model" : "user",
          parts: [{ text: String(item.content || "").slice(0, 1000) }]
        }))
      : [];

    const contextSummary = context
      ? `User snapshot: Goal=${context.goal || "Wellness"}, Diet=${context.dietaryPreference || "Balanced"}, FoodBudgetTarget=${context.dailyCalorieTarget || 2000} kcal, ConsumedToday=${context.todayConsumedCalories || 0} kcal, WorkoutBurnedToday=${context.todayBurnedCalories || 0} kcal (tracked separately), ProteinToday=${context.todayProteinGrams || 0} g, WaterToday=${context.todayWaterMl || 0} ml, Workouts7d=${context.recentWorkouts7d || 0}.`
      : "User chose not to share daily log metrics.";

    const apiKey = geminiApiKey.value();
    const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(apiKey)}`;

    const response = await fetch(endpoint, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: SYSTEM_INSTRUCTIONS }] },
        contents: [
          ...history,
          {
            role: "user",
            parts: [{ text: `${contextSummary}\n\nUser question: ${rawMessage}` }]
          }
        ],
        generationConfig: {
          temperature: 0.5,
          maxOutputTokens: 350
        }
      })
    });

    if (!response.ok) {
      throw new HttpsError("unavailable", "AI Coach service is temporarily unavailable.");
    }

    const json = await response.json();
    const reply =
      json?.candidates?.[0]?.content?.parts?.[0]?.text?.trim() ||
      "Stay focused on balanced protein, hydration, and steady daily movement. Ask another question anytime.";

    return { reply };
  }
);
