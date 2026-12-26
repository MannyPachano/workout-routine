// Daily goals for 2027: only what to do each day, not the yearly targets.

export type Goal = {
    key: string;
    name: string;
    target: string;
    minimum: string;
    when?: string;
    steps?: string[];
    note?: string;
    // Shown only during these months (1 = January).
    phases?: { from: number; to: number; text: string }[];
};

export const goals: Goal[] = [
    {
        key: "meditation",
        name: "Meditation",
        target: "25 min",
        minimum: "5 min",
    },
    {
        key: "guitar",
        name: "Guitar",
        target: "20 min",
        minimum: "5 min",
    },
    {
        key: "hermetics",
        name: "Hermetics",
        target: "20 min",
        minimum: "5 min",
    },
    {
        key: "thai",
        name: "Thai",
        target: "1 podcast",
        minimum: "5 min",
    },
];
