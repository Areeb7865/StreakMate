"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.weeklyReport = void 0;
const functions = __importStar(require("firebase-functions"));
const admin = __importStar(require("firebase-admin"));
const openai_1 = __importDefault(require("openai"));
admin.initializeApp();
exports.weeklyReport = functions.https.onRequest(async (req, res) => {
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
        const payload = req.body;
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
        const openai = new openai_1.default({ apiKey });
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
        }
        catch (e) {
            // Fallback if AI returns non-JSON text
            result = { summary: content, suggestions: [] };
        }
        res.json({
            success: true,
            aiSummary: result.summary,
            suggestions: result.suggestions
        });
    }
    catch (error) {
        console.error("Error processing weekly report:", error);
        res.status(500).json({ success: false, error: error.message });
    }
});
//# sourceMappingURL=index.js.map