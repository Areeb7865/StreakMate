# Cloud Functions for StreakMate

## Setup

1.  Navigate to `functions/`
2.  `npm install`
3.  Set your OpenAI Key:
    *   **Linux/Mac**: `export OPENAI_API_KEY="sk-..."`
    *   **Windows (PowerShell)**: `$env:OPENAI_API_KEY="sk-..."`

## Running Locally

1.  Start the emulator:
    ```bash
    npm run build
    firebase emulators:start --only functions
    ```
2.  The function will be available at: `http://localhost:5001/streakmate/us-central1/weeklyReport`

## Test with CURL

```bash
curl -X POST -H "Content-Type: application/json" -d '{
    "userId": "user123",
    "weekStart": "2023-10-23",
    "totalStudyHours": 15,
    "tasksCompleted": 42,
    "screenTimeSummary": {"instagram": 120, "vscode": 900},
    "badges": ["Streak Master"]
}' http://localhost:5001/streakmate/us-central1/weeklyReport
```
