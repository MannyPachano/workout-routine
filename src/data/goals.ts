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
    // Weekends and US federal holidays neither count against the streak nor break it.
    skipDaysOff?: boolean;
};

export const goals: Goal[] = [
    { key: "meditation", name: "Meditation", kind: "daily", target: "25 min", minimum: "5 min" },
    { key: "guitar", name: "Guitar", kind: "daily", target: "20 min", minimum: "5 min" },
    { key: "hermetics", name: "Hermetics", kind: "daily", target: "20 min", minimum: "5 min" },
    { key: "thai", name: "Thai", kind: "daily", target: "1 podcast", minimum: "5 min" },
    { key: "money-mind", name: "Money in Your Mind", kind: "daily", target: "1 audio track" },
    { key: "stretch", name: "Stretch", kind: "daily", target: "30 min", minimum: "5 min" },
    { key: "calls", name: "Sales calls", kind: "count", perDay: 41, minPerDay: 8, unit: "calls", skipDaysOff: true },
    { key: "bjj", name: "Brazilian Jiu-Jitsu", kind: "weekly", perWeek: 6, minPerWeek: 4 },
];

// Everything done each day: ticked goals and daily counts.
export const dailyGoals = goals.filter((g) => g.kind !== "weekly");

// US federal holidays (observed dates), skipped by goals with skipDaysOff.
export const holidays: Record<string, string> = {
    "2026-01-01": "New Year's Day",
    "2026-01-19": "Martin Luther King Jr. Day",
    "2026-02-16": "Presidents' Day",
    "2026-05-25": "Memorial Day",
    "2026-06-19": "Juneteenth",
    "2026-07-03": "Independence Day",
    "2026-09-07": "Labor Day",
    "2026-10-12": "Columbus Day",
    "2026-11-11": "Veterans Day",
    "2026-11-26": "Thanksgiving",
    "2026-12-25": "Christmas",
    "2027-01-01": "New Year's Day",
    "2027-01-18": "Martin Luther King Jr. Day",
    "2027-02-15": "Presidents' Day",
    "2027-05-31": "Memorial Day",
    "2027-06-18": "Juneteenth",
    "2027-07-05": "Independence Day",
    "2027-09-06": "Labor Day",
    "2027-10-11": "Columbus Day",
    "2027-11-11": "Veterans Day",
    "2027-11-25": "Thanksgiving",
    "2027-12-24": "Christmas",
    "2027-12-31": "New Year's Day",
    "2028-01-17": "Martin Luther King Jr. Day",
    "2028-02-21": "Presidents' Day",
    "2028-05-29": "Memorial Day",
    "2028-06-19": "Juneteenth",
    "2028-07-04": "Independence Day",
    "2028-09-04": "Labor Day",
    "2028-10-09": "Columbus Day",
    "2028-11-10": "Veterans Day",
    "2028-11-23": "Thanksgiving",
    "2028-12-25": "Christmas",
};
