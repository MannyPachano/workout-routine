// Arnold Schwarzenegger's prime routine, reconstructed and regrouped as a 4-day split.
// The 4 days repeat in order, one session a day.
// reps holds one target per set, so pyramids show set by set.

import type { Move, Block } from "./lift";
import { countSets } from "./lift";

export type { Move, Block };

export type Section = { label?: string; blocks: Block[] };

export type Day = {
    key: string;
    n: number;
    title: string;
    time: string;
    sections: Section[];
};

const times = (n: number, r: string) => Array.from({ length: n }, () => r);
const list = (s: string) => s.split(",").map((r) => r.trim());

const ss = (letter: string, a: Move, b: Move): Block => ({ kind: "superset", letter, rest: 60, restLabel: "60 sec after each round", a, b });
const st = (name: string, reps: string[], rest: number, restLabel: string): Block => ({ kind: "straight", name, reps, rest, restLabel });
const extra = (name: string, reps: string, note: string): Block => ({ kind: "straight", name, reps: [reps], rest: 0, restLabel: "", extra: true, note });

// Seated calves and 3 abs, done after shoulders (day 1) and after chest and back (day 3).
const calvesAndAbs: Section[] = [
    {
        label: "calves",
        blocks: [st("Seated Calf Raises", times(4, "10"), 60, "60 sec")],
    },
    {
        label: "abs",
        blocks: [
            st("Reverse Crunches", times(4, "25"), 30, "30 sec"),
            st("Russian Twists", ["100/side"], 30, "30 sec"),
            st("Vertical Bench Crunches", times(4, "25"), 30, "30 sec"),
        ],
    },
];

export const days: Day[] = [
    {
        key: "1",
        n: 1,
        title: "shoulders, calves & abs",
        time: "70 to 100 min",
        sections: [
            {
                label: "shoulders",
                blocks: [
                    extra("Clean and Press", "20–30", "warm-up, not counted · rest 90 sec"),
                    st("Arnold Press", times(5, "6"), 120, "2 min"),
                    st("Bent-Over Lateral Raises", times(5, "8–10"), 60, "60 sec"),
                    st("Side-Lying Lateral Raises", times(5, "12"), 60, "60 sec"),
                    st("Cable Lateral Raises", times(5, "12"), 60, "60 sec"),
                    st("Dumbbell Front Raises", times(3, "12"), 60, "60 sec"),
                ],
            },
            ...calvesAndAbs,
            {
                label: "finisher",
                blocks: [st("Knuckle Push-Ups", ["10"], 0, "")],
            },
        ],
    },
    {
        key: "2",
        n: 2,
        title: "arms & forearms",
        time: "60 to 90 min",
        sections: [
            {
                label: "biceps & triceps supersets",
                blocks: [
                    ss("A", { name: "Incline Dumbbell Curls", reps: list("12, 10, 8, 6, 5") }, { name: "Cable Triceps Pushdowns", reps: times(5, "10") }),
                    ss("B", { name: "Alternating Dumbbell Curls", reps: list("12, 10, 8, 8, 8") }, { name: "Overhead Dumbbell Extensions", reps: times(5, "10") }),
                    ss("C", { name: "EZ-Bar Preacher Curls", reps: times(5, "10") }, { name: "Lying Dumbbell Extensions", reps: times(5, "10") }),
                ],
            },
            {
                label: "forearms",
                blocks: [
                    st("Reverse-Grip Preacher Curls", times(5, "10"), 60, "60 sec"),
                    st("Barbell Wrist Curls", times(5, "10"), 45, "45 sec"),
                    st("Reverse Wrist Curls", times(3, "10"), 45, "45 sec"),
                ],
            },
            {
                label: "finisher",
                blocks: [st("Knuckle Push-Ups", ["10"], 0, "")],
            },
        ],
    },
    {
        key: "3",
        n: 3,
        title: "chest & back, calves & abs",
        time: "90 to 120 min",
        sections: [
            {
                label: "warm-up",
                blocks: [
                    extra("Light Barbell Bench Press", "30–45", "warm-up, not counted"),
                    extra("Chin-Ups", "15", "warm-up, not counted"),
                ],
            },
            {
                label: "chest & back supersets",
                blocks: [
                    ss("A", { name: "Barbell Bench Press", reps: list("15, 15, 12, 8, 6") }, { name: "Wide-Grip Chin-Ups", reps: list("15, 15, 12, 8, 6") }),
                    ss("B", { name: "Incline Barbell Press", reps: list("15, 12, 12, 10, 10") }, { name: "T-Bar Rows", reps: list("15, 12, 12, 10, 10") }),
                    ss("C", { name: "Chest Dips", reps: times(5, "15") }, { name: "Close-Grip Chin-Ups", reps: times(5, "12") }),
                ],
            },
            ...calvesAndAbs,
            {
                label: "finisher",
                blocks: [st("Knuckle Push-Ups", ["10"], 0, "")],
            },
        ],
    },
    {
        key: "4",
        n: 4,
        title: "legs, calves & abs",
        time: "90 to 120 min",
        sections: [
            {
                label: "legs",
                blocks: [
                    st("Heel-Elevated Goblet Squats", times(5, "8"), 150, "2 to 3 min"),
                    st("Pistol Squats", times(5, "8–10"), 150, "2 to 3 min"),
                    st("Leg Press", times(5, "10"), 120, "2 min"),
                    st("Leg Extensions", times(5, "10"), 60, "60 sec"),
                    st("Lying Leg Curls", times(8, "10"), 60, "60 sec"),
                ],
            },
            {
                label: "calves",
                blocks: [
                    st("Donkey Calf Raises", times(4, "10"), 60, "60 sec"),
                    st("Standing Calf Raises", list("15, 10, 8, 8"), 60, "60 sec"),
                ],
            },
            {
                label: "abs",
                blocks: [
                    st("Crunches", times(3, "25"), 30, "30 sec"),
                    { kind: "straight", name: "Reverse Russian Twists", reps: ["100/side"], rest: 30, restLabel: "30 sec", note: "on the hyperextension machine" },
                    st("Machine Crunches", times(3, "25"), 30, "30 sec"),
                    st("Crunches", ["50"], 0, ""),
                ],
            },
            {
                label: "finisher",
                blocks: [st("Knuckle Push-Ups", ["10"], 0, "")],
            },
        ],
    },
];

export const daySets = (d: Day) => countSets(d.sections.flatMap((x) => x.blocks));
