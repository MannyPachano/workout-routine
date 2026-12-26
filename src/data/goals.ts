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
        when: "Right after you wake up",
    },
    {
        key: "guitar",
        name: "Guitar",
        target: "20 min",
        minimum: "5 min",
        steps: ["5 min technique", "10 min new material", "5 min songs you know"],
        note: "Record yourself playing once a month.",
    },
    {
        key: "hermetics",
        name: "Hermetics",
        target: "20 min",
        minimum: "5 min",
        when: "Study or practical exercises",
        note: "Write the exercises, experiences and progress in your journal. Move on only when you meet the exercise's mastery criteria.",
        phases: [
            { from: 1, to: 3, text: "Thought observation and self-analysis" },
            { from: 4, to: 6, text: "Concentration and character development" },
            { from: 7, to: 9, text: "Sensory visualization exercises" },
            { from: 10, to: 12, text: "Consolidation and further progression" },
        ],
    },
    {
        key: "thai",
        name: "Thai",
        target: "1 podcast",
        minimum: "5 min",
        when: "Listen to a Thai podcast. On a hard day, 5 min of any Thai audio.",
    },
];
