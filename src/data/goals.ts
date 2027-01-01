// Goals for 2027: only what to do, not the yearly targets.
// Daily goals are ticked once a day. Weekly goals count sessions toward a weekly target.

export type Goal = {
    key: string;
    name: string;
    kind: "daily" | "weekly" | "count";
    // Daily goals
    target?: string;
    minimum?: string;
    // Weekly goals: ideal and minimum sessions per week
    perWeek?: number;
    minPerWeek?: number;
    // Count goals: ideal and minimum per day
    perDay?: number;
    minPerDay?: number;
    unit?: string;
};

export const goals: Goal[] = [
    { key: "meditation", name: "Meditation", kind: "daily", target: "25 min", minimum: "5 min" },
    { key: "guitar", name: "Guitar", kind: "daily", target: "20 min", minimum: "5 min" },
    { key: "hermetics", name: "Hermetics", kind: "daily", target: "20 min", minimum: "5 min" },
    { key: "thai", name: "Thai", kind: "daily", target: "1 podcast", minimum: "5 min" },
    { key: "stretch", name: "Stretch", kind: "daily", target: "30 min", minimum: "5 min" },
    { key: "calls", name: "Sales calls", kind: "count", perDay: 41, minPerDay: 8, unit: "calls" },
    { key: "bjj", name: "Brazilian Jiu-Jitsu", kind: "weekly", perWeek: 6, minPerWeek: 4 },
];

// Everything done each day: ticked goals and daily counts.
export const dailyGoals = goals.filter((g) => g.kind !== "weekly");
