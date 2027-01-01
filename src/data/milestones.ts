// The line under the daily count on the Goals tab: what the practice logged so far usually lines up with.
// Every message is tied to a study, a large survey, a published benchmark or a first-hand account (see src).
// Researched Jan 2, 2027. Assumptions: a BJJ class is 60 minutes, a Thai lesson about 20 minutes.
// Manny's starting point: BJJ blue belt with 5 to 6 years on the mat, guitar beginner,
// Thai basics (greetings, numbers, ordering food), meditation on and off for years.
export type Metric = "sessions" | "hours" | "days" | "calls";
export type Milestone = { at: number; text: string; src: string };
// label: how the amount reads for 1 and for more, with # standing for the number.
// fullMinutes: minutes a Done day counts for when the goal's target is not written in minutes.
export type Track = { goal: string; metric: Metric; label: [string, string]; fullMinutes?: number; steps: Milestone[] };

export const tracks: Track[] = [
    {
        goal: "bjj",
        metric: "sessions",
        label: ["# BJJ session", "# BJJ sessions"],
        steps: [
            { at: 6, text: "In the largest survey of grapplers (about 2,000 people), purple belt came at 5.6 years of training on average. You're training inside that window right now.", src: "Gold BJJ State of Jiu Jitsu survey 2024-25, via bjjmore.com and bjjdoc.com" },
            { at: 12, text: "12 mat hours. Coaches consistently name training frequency as the biggest factor in how fast people progress.", src: "trein.club, denysdarzibjj.com" },
            { at: 25, text: "25 mat hours. Coaches describe the step from blue to purple as strategy: setting the pace with your own game. A good time to choose the positions that game is built on.", src: "kingz.com, How instructors decide when to promote" },
            { at: 75, text: "75 mat hours. That's a tenth of the 755 hours one black belt logged between his blue and purple belts.", src: "journal.onward-llc.com, What's in a symbol" },
            { at: 100, text: "100 mat hours. Two common purple belt goals to test yourself against: a dangerous guard, and attacks that chain into combinations.", src: "jiujitsu.com belt progression roadmap" },
            { at: 200, text: "200 mat hours. A 3-times-a-week student takes about 15 months to log that.", src: "arithmetic at 60 minutes a class" },
            { at: 300, text: "300 mat hours, a full year at 6 a week. That's as much as most people log in their entire white belt (300 to 400 hours).", src: "jiujitsu-news.com belt system guide" },
            { at: 600, text: "600 mat hours. That's the low end of the 600 to 750 hours often quoted for going from blue to purple.", src: "jiujitsu-news.com purple belt guide" },
            { at: 750, text: "750 mat hours. That matches the 755 hours one black belt logged between blue and purple.", src: "journal.onward-llc.com, What's in a symbol" },
        ],
    },
    {
        goal: "guitar",
        metric: "hours",
        label: ["# hour of guitar", "# hours of guitar"],
        steps: [
            { at: 2, text: "At 20 minutes a day, a first clean open chord usually arrives within 5 to 10 days: every string ringing, and your fingers finding the shape again without looking.", src: "digitalnpq.org milestone table" },
            { at: 5, text: "About two weeks of daily playing. This is when fingertip soreness drops off as calluses form (2 to 4 weeks is typical).", src: "TrueFire, How to build guitar calluses; hellosimply.com" },
            { at: 10, text: "You're in the 10 to 20 hour range where most beginners play their first full song: three or four chords with a simple down-strum.", src: "digitalnpq.org hours table" },
            { at: 20, text: "Around 20 hours is when most players say the guitar starts to feel normal in their hands.", src: "classicalguitarshed.com" },
            { at: 40, text: "The 20 to 80 hour range is where players typically have a few simple songs with basic chords. JustinGuitar's test for song-ready chord changes is 60 changes a minute.", src: "JustinGuitar community hours table; JustinGuitar One Minute Changes" },
            { at: 50, text: "Chord fluency usually arrives between 50 and 100 hours: moving between chords in time with a slow metronome, without pausing.", src: "digitalnpq.org hours table" },
            { at: 80, text: "Most players start barre chords somewhere between 80 and 150 hours.", src: "JustinGuitar community hours table" },
            { at: 100, text: "Most people who pick up a guitar stop before 100 hours. This is also the mark where a hobby player can usually learn and play favorite songs.", src: "JustinGuitar community; TrueFire timeline table" },
            { at: 150, text: "A common benchmark for introductory level. A clean F barre chord, held through a full bar of strumming, typically lands between 100 and 200 hours.", src: "digitalnpq.org; TrueFire (156 hours)" },
            { at: 300, text: "Most amateur players become good enough for casual playing between 150 and 300 hours.", src: "JustinGuitar community" },
        ],
    },
    {
        goal: "thai",
        metric: "hours",
        fullMinutes: 20,
        label: ["# hour of Thai lessons", "# hours of Thai lessons"],
        steps: [
            { at: 15, text: "That's as much Thai audio as the entire Pimsleur Thai course (30 half-hour lessons).", src: "pimsleur.com, Thai Premium: about 15 hours in 30 lessons" },
            { at: 40, text: "One student's account from tutoring: by 40 hours they had covered every consonant, every vowel and the tone marks, and had started basic reading.", src: "Preply student review of a Thai tutor" },
            { at: 100, text: "Level 2 on the listening-hours roadmap that was built from thousands of students learning Thai at AUA in Bangkok (hours doubled for a language far from English): common words are now familiar.", src: "Dreaming Spanish roadmap and FAQ; r/dreaminglanguages wiki" },
            { at: 200, text: "The low end of a first year of intensive university Thai (200 to 500 hours). Goals for that year include counting to a million, telling time, following a simple map and comparing things.", src: "Northern Illinois University SEAsite, ACTFL-based goals for Thai" },
            { at: 300, text: "Level 3 on the same AUA-based roadmap: you can follow topics when the speaker adapts them for learners.", src: "Dreaming Spanish roadmap, doubled" },
            { at: 600, text: "Level 4 on the AUA-based roadmap: you can understand a patient speaker.", src: "Dreaming Spanish roadmap, doubled" },
            { at: 1100, text: "The class hours the US Foreign Service Institute budgets for professional working proficiency in Thai.", src: "FSI, about 1,100 class hours over 44 weeks" },
        ],
    },
    {
        goal: "meditation",
        metric: "hours",
        label: ["# hour of meditation", "# hours of meditation"],
        steps: [
            { at: 1.5, text: "In a controlled study, four 20-minute sessions were enough to lower fatigue and anxiety and improve working memory in people who had never meditated.", src: "Zeidan et al. 2010, Consciousness and Cognition" },
            { at: 12, text: "About the dose in a trial of 13 minutes a day for 8 weeks. New meditators showed better mood, attention and memory, and less anxiety under a stress test.", src: "Basso et al. 2019, Behavioural Brain Research" },
            { at: 25, text: "About the home practice logged in an 8-week Mass General study (27 minutes a day, alongside weekly classes) that measured more gray matter in the hippocampus.", src: "Holzel et al. 2011, Psychiatry Research: Neuroimaging" },
            { at: 50, text: "Roughly the total practice in a full 8-week MBSR course: eight weekly classes, a day-long retreat and about 30 minutes a day at home.", src: "Parsons et al. 2017; standard MBSR format" },
            { at: 100, text: "About the sitting time in a 10-day silent Vipassana course (roughly 10 hours a day).", src: "dhamma.org course Q&A" },
        ],
    },
    {
        goal: "stretch",
        metric: "days",
        label: ["# day of stretching", "# days of stretching"],
        steps: [
            { at: 1, text: "One session already gives a measurable short-term gain in range of motion. That effect tops out at about 4 minutes per muscle group.", src: "Ingram et al. 2025, Sports Medicine" },
            { at: 7, text: "Lasting flexibility gains top out at about 10 minutes per muscle group per week. A week of 30-minute sessions covers that for every major muscle group.", src: "Ingram et al. 2025, Sports Medicine" },
            { at: 14, text: "Two weeks of regular stretching is the point where studies start finding lasting increases in range of motion.", src: "Konrad et al. 2024, J Sport Health Sci meta-analysis" },
            { at: 56, text: "Eight weeks. Studies find that gains up to here come mostly from your nervous system tolerating a deeper stretch. Longer programs are where researchers measure muscles getting less stiff.", src: "Freitas et al. meta-analysis; Takeuchi et al. 2023" },
        ],
    },
    {
        goal: "calls",
        metric: "calls",
        label: ["# sales call", "# sales calls"],
        steps: [
            { at: 50, text: "At typical B2B cold-call pickup rates (5 to 10% of dials), that's about 3 to 5 live conversations.", src: "Gong Labs 300M calls; Belkins 175,000 dials" },
            { at: 200, text: "About 10 to 20 live pickups at typical rates. That's 10 to 20 real runs of your opener.", src: "Gong Labs; Belkins" },
            { at: 400, text: "This is the volume at which an average B2B cold caller has booked one meeting (one per 370 to 400 dials).", src: "Belkins 2026 benchmarks; Gong Labs" },
            { at: 1000, text: "At benchmark rates that's 55 to 100 live pickups and 2 to 3 meetings booked.", src: "Gong Labs; Belkins" },
            { at: 2600, text: "About three months of workdays at 41 a day. Three months is the average time a new sales rep takes to reach full productivity.", src: "SDR ramp benchmarks, 3.1 to 3.2 months" },
            { at: 5000, text: "Halfway to 10,000. At average benchmark rates, this many dials books 12 to 14 meetings.", src: "Gong Labs; Belkins" },
            { at: 10000, text: "The year's target. An average B2B cold caller books about 25 meetings from 10,000 dials, and top-quartile callers book about 220.", src: "Gong Labs 300M calls: 5.4% and 4.6% average, 13.3% and 16.7% top quartile" },
        ],
    },
];
