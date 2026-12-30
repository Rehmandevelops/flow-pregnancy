// WeekData.swift — week-by-week general information, weeks 4–40.
// Sizes are commonly quoted approximations for the fruit comparison;
// every baby grows at their own rate. General information only —
// not medical advice for an individual. Review with a clinician
// before any real release.

import Foundation

struct WeekInfo: Equatable, Identifiable {
    var week: Int
    var fruit: String
    var lengthCm: Double   // approx. crown–rump to week 19, head–heel after
    var weightGrams: Double
    var note: String
    var tip: String
    var id: Int { week }
}

enum WeekData {
    static let all: [WeekInfo] = [
        WeekInfo(week: 4, fruit: "poppy seed", lengthCm: 0.2, weightGrams: 0.5,
                 note: "Very early days. The embryo is tiny and the pregnancy test may only just turn positive.",
                 tip: "Folic acid is commonly recommended before and in early pregnancy — ask your doctor or midwife what is right for you."),
        WeekInfo(week: 5, fruit: "sesame seed", lengthCm: 0.3, weightGrams: 0.5,
                 note: "The heart tube and early brain and spinal cord are forming.",
                 tip: "Rest when you can; tiredness is common in these weeks."),
        WeekInfo(week: 6, fruit: "lentil", lengthCm: 0.6, weightGrams: 0.5,
                 note: "Facial features and tiny limb buds begin to appear.",
                 tip: "Small, frequent meals help some people with nausea."),
        WeekInfo(week: 7, fruit: "blueberry", lengthCm: 1.0, weightGrams: 0.5,
                 note: "Arms and legs are growing, and the brain is developing quickly.",
                 tip: "Write down questions for your first appointment."),
        WeekInfo(week: 8, fruit: "raspberry", lengthCm: 1.6, weightGrams: 1,
                 note: "Fingers and toes are forming. Most major organs have begun to develop.",
                 tip: "Book your first antenatal appointment if you have not yet."),
        WeekInfo(week: 9, fruit: "cherry", lengthCm: 2.3, weightGrams: 2,
                 note: "The embryo is now called a fetus. Tiny movements begin, too small to feel.",
                 tip: "Keep a note of symptoms to mention at appointments."),
        WeekInfo(week: 10, fruit: "strawberry", lengthCm: 3.1, weightGrams: 4,
                 note: "Elbows can bend and the fingers and toes are separating.",
                 tip: "Screening tests are often offered around now — ask what your options are."),
        WeekInfo(week: 11, fruit: "lime", lengthCm: 4.1, weightGrams: 7,
                 note: "Tooth buds and hair follicles are forming.",
                 tip: "Gentle movement, as advised by your care provider, can help energy."),
        WeekInfo(week: 12, fruit: "plum", lengthCm: 5.4, weightGrams: 14,
                 note: "Reflexes are developing and the kidneys make urine.",
                 tip: "Many people share their news around the end of the first trimester."),
        WeekInfo(week: 13, fruit: "lemon", lengthCm: 7.4, weightGrams: 23,
                 note: "Fingerprints are forming and the vocal cords develop.",
                 tip: "This is the last week of the first trimester."),
        WeekInfo(week: 14, fruit: "peach", lengthCm: 8.7, weightGrams: 43,
                 note: "The baby can make facial expressions and may suck a thumb.",
                 tip: "Energy often improves in the second trimester."),
        WeekInfo(week: 15, fruit: "apple", lengthCm: 10.1, weightGrams: 70,
                 note: "The baby senses light through closed eyelids.",
                 tip: "Ask about any vaccinations recommended in pregnancy where you live."),
        WeekInfo(week: 16, fruit: "avocado", lengthCm: 11.6, weightGrams: 100,
                 note: "The eyes move slowly and the ears are nearly in place.",
                 tip: "Some people feel first flutters in the coming weeks."),
        WeekInfo(week: 17, fruit: "pear", lengthCm: 13.0, weightGrams: 140,
                 note: "The skeleton is hardening and a protective coating forms on the skin.",
                 tip: "A pregnancy pillow can make side-sleeping more comfortable."),
        WeekInfo(week: 18, fruit: "bell pepper", lengthCm: 14.2, weightGrams: 190,
                 note: "The baby may hear sounds from outside the womb.",
                 tip: "The mid-pregnancy scan is usually offered around 18–22 weeks."),
        WeekInfo(week: 19, fruit: "mango", lengthCm: 15.3, weightGrams: 240,
                 note: "A waxy coating called vernix protects the skin.",
                 tip: "Note when you first feel movements — a nice date for the notebook."),
        WeekInfo(week: 20, fruit: "banana", lengthCm: 25.7, weightGrams: 300,
                 note: "Halfway there. The baby swallows and produces meconium.",
                 tip: "Length is now measured head-to-heel, so the number jumps."),
        WeekInfo(week: 21, fruit: "carrot", lengthCm: 26.7, weightGrams: 360,
                 note: "Movements become more coordinated and may feel stronger.",
                 tip: "A regular pattern of movement matters more than a set count."),
        WeekInfo(week: 22, fruit: "papaya", lengthCm: 27.8, weightGrams: 430,
                 note: "Lips and eyebrows are distinct; eyes are formed but fused shut.",
                 tip: "Iron-rich foods are often discussed at appointments around now."),
        WeekInfo(week: 23, fruit: "grapefruit", lengthCm: 28.9, weightGrams: 500,
                 note: "The baby can hear your heartbeat and voice.",
                 tip: "Talking or reading aloud is a lovely habit to start."),
        WeekInfo(week: 24, fruit: "cantaloupe melon", lengthCm: 30.0, weightGrams: 600,
                 note: "Lungs are developing branches and air sacs.",
                 tip: "A glucose screening test is often offered around 24–28 weeks."),
        WeekInfo(week: 25, fruit: "cauliflower", lengthCm: 34.6, weightGrams: 660,
                 note: "The baby responds to familiar voices with movement.",
                 tip: "Keep logging sleep and water — patterns help at appointments."),
        WeekInfo(week: 26, fruit: "head of lettuce", lengthCm: 35.6, weightGrams: 760,
                 note: "Eyelids begin to open and the lungs keep maturing.",
                 tip: "Ask your provider what to do if movements seem reduced."),
        WeekInfo(week: 27, fruit: "cabbage", lengthCm: 36.6, weightGrams: 875,
                 note: "The baby sleeps and wakes in cycles.",
                 tip: "This is the last week of the second trimester."),
        WeekInfo(week: 28, fruit: "eggplant", lengthCm: 37.6, weightGrams: 1005,
                 note: "The baby can blink and may dream during sleep cycles.",
                 tip: "Third trimester: appointments usually become more frequent."),
        WeekInfo(week: 29, fruit: "butternut squash", lengthCm: 38.6, weightGrams: 1153,
                 note: "Muscles and lungs continue to mature; bones are fully formed but soft.",
                 tip: "Short walks can ease backache for many people."),
        WeekInfo(week: 30, fruit: "cabbage", lengthCm: 39.9, weightGrams: 1319,
                 note: "The brain develops grooves and wrinkles as it grows.",
                 tip: "Start thinking about your hospital bag list."),
        WeekInfo(week: 31, fruit: "coconut", lengthCm: 41.1, weightGrams: 1502,
                 note: "The baby can turn the head and process signals from all five senses.",
                 tip: "Write your birth preferences, if you want them, and discuss them."),
        WeekInfo(week: 32, fruit: "squash", lengthCm: 42.4, weightGrams: 1702,
                 note: "Toenails are visible and the baby practises breathing movements.",
                 tip: "Ask about signs of labour and when to call."),
        WeekInfo(week: 33, fruit: "pineapple", lengthCm: 43.7, weightGrams: 1918,
                 note: "Bones harden, except the skull, which stays flexible for birth.",
                 tip: "Pack the hospital bag and leave it by the door."),
        WeekInfo(week: 34, fruit: "cantaloupe melon", lengthCm: 45.0, weightGrams: 2146,
                 note: "The nervous system and lungs continue to mature.",
                 tip: "Confirm who to call, day and night, and save the numbers."),
        WeekInfo(week: 35, fruit: "honeydew melon", lengthCm: 46.2, weightGrams: 2383,
                 note: "Kidneys are fully developed and the liver processes waste.",
                 tip: "Rest with feet up can help swollen ankles."),
        WeekInfo(week: 36, fruit: "romaine lettuce", lengthCm: 47.4, weightGrams: 2622,
                 note: "The baby may settle head-down in preparation for birth.",
                 tip: "A group B strep test is offered around now in some places — ask."),
        WeekInfo(week: 37, fruit: "bunch of Swiss chard", lengthCm: 48.6, weightGrams: 2859,
                 note: "Early term. The baby practises grasping and turning toward light.",
                 tip: "Keep the car seat and bag ready."),
        WeekInfo(week: 38, fruit: "rhubarb", lengthCm: 49.8, weightGrams: 3083,
                 note: "The baby has a firm grasp and organs are ready for life outside.",
                 tip: "Know your route to the hospital or birth place."),
        WeekInfo(week: 39, fruit: "mini watermelon", lengthCm: 50.7, weightGrams: 3288,
                 note: "Full term. The chest is more prominent and fat keeps building.",
                 tip: "Movements should continue as usual — call if they change."),
        WeekInfo(week: 40, fruit: "small pumpkin", lengthCm: 51.2, weightGrams: 3462,
                 note: "Due-date week. Only a small share of babies arrive on the exact day.",
                 tip: "If you pass your due date, your provider will discuss next steps."),
    ]

    static func info(forWeek week: Int) -> WeekInfo {
        let clamped = PregnancyLogic.clampedWeek(week)
        return all.first { $0.week == clamped } ?? all[0]
    }
}
