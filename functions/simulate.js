// Simulating the Cloud Function invocation
const { weeklyReport } = require('./lib/index');

const mockReq = {
    method: 'POST',
    body: {
        userId: 'user123',
        weekStart: '2023-10-23',
        totalStudyHours: 15,
        tasksCompleted: 42,
        screenTimeSummary: { 'instagram': 120 },
        badges: ['Streak Master']
    }
};

const mockRes = {
    set: (k, v) => { },
    status: (code) => ({
        send: (msg) => console.log('STATUS ' + code + ':', msg),
        json: (obj) => console.log('STATUS ' + code + ' JSON:', JSON.stringify(obj))
    }),
    json: (obj) => {
        console.log('RESPONSE:', JSON.stringify(obj, null, 2));
    },
    send: (msg) => console.log('RESPONSE SEND:', msg)
};

console.log('--- Running Local Simulation ---');
weeklyReport(mockReq, mockRes);
