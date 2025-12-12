import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import OpenAI from "openai";

admin.initializeApp();

interface WeeklyReportPayload {
    userId: string;
    weekStart: string;
    totalStudyHours: number;
    tasksCompleted: number;
    screenTimeSummary: Record<string, number>;
    badges: string[];
    userNotes?: string;
}

export const weeklyReport = functions.https.onRequest(async (req, res) => {
    // CORS support
    res.set("Access-Control-Allow-Origin", "*");
    if (req.method === "OPTIONS") {
        res.set("Access-Control-Allow-Methods", "POST");
        res.set("Access-Control-Allow-Headers", "Content-Type");
        res.status(204).send("");
        return;
    }

    if (req.method !== "POST") {
        res.status(405).send("Method Not Allowed");
        return;
    }

    try {
        const payload = req.body as WeeklyReportPayload;

        // Basic Validation
        if (!payload.userId || !payload.weekStart || payload.totalStudyHours === undefined) {
            res.status(400).json({ success: false, error: "Missing required fields" });
            return;
        }

        const apiKey = process.env.OPENAI_API_KEY;

        // Mock Response if Key Missing (for local test robustness)
        if (!apiKey) {
            console.warn("OPENAI_API_KEY not set. Returning mock response.");
            res.json({
                success: true,
                aiSummary: "This is a mock AI summary because the server lacks an OpenAI API key. Great work on your 15 hours of study this week! You are consistent.",
                suggestions: [
                    "Try to increase deep work sessions.",
                    "Reduce social media usage by 10%.",
                    "Maintain your streak!"
                ],
                mock: true
            });
            return;
        }

        const openai = new OpenAI({ apiKey });

        const prompt = `
      Analyze this user's weekly productivity data:
      Total Study Hours: ${payload.totalStudyHours}
      Tasks Completed: ${payload.tasksCompleted}
      Screen Time: ${JSON.stringify(payload.screenTimeSummary)}
      Badges Earned: ${payload.badges.join(", ")}
      User Notes: ${payload.userNotes || "None"}

      Generate a friendly, motivating summary (140-180 words) and 3 bullet point suggestions for improvement.
      Return JSON format: { "summary": "...", "suggestions": ["...", "...", "..."] }
    `;

        const completion = await openai.chat.completions.create({
            messages: [{ role: "user", content: prompt }],
            model: "gpt-3.5-turbo",
        });

        const content = completion.choices[0].message.content;
        let result;
        try {
            result = JSON.parse(content || "{}");
        } catch (e) {
            // Fallback if AI returns non-JSON text
            result = { summary: content, suggestions: [] };
        }

        res.json({
            success: true,
            aiSummary: result.summary,
            suggestions: result.suggestions
        });

    } catch (error: any) {
        console.error("Error processing weekly report:", error);
        res.status(500).json({ success: false, error: error.message });
    }
});
