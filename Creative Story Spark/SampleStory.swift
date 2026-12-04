import Foundation

struct SampleSection: Hashable {
    let heading: String
    let paragraphs: [String]
}

struct SampleStory {
    let title: String
    let imageName: String
    let sections: [SampleSection]

    static func story(for level: ReadingLevel) -> SampleStory {
        switch level {
        case .emerging:
            return SampleStory(
                title: #"The Little Fox and the Lost Star"#,
                imageName: "sample_emerging",
                sections: [
                    SampleSection(heading: #"Beginning – Meet the character and setting"#, paragraphs: [
                        #"Once upon a time, a little fox named Finn lived in a magical forest. He had soft orange fur and a fluffy tail. Every night, Finn loved to look at the stars."#,
                        #"One evening, a bright star fell from the sky and landed near his home."#,
                        #""Oh no! Are you lost?" Finn asked."#,
                        #""I can't find my way home," the little star replied sadly."#
                    ]),
                    SampleSection(heading: #"Middle – A problem and an adventure"#, paragraphs: [
                        #"Finn decided to help the little star. He carried it through the dark forest."#,
                        #"Soon, they reached a wide river. Finn was afraid of the deep water."#,
                        #"Suddenly, a friendly turtle appeared."#,
                        #""Climb onto my shell. I can help you!" said the turtle."#,
                        #"They crossed the river safely. Then, Finn climbed to the top of a tall hill and lifted the little star toward the sky."#
                    ]),
                    SampleSection(heading: #"End – Solve the problem"#, paragraphs: [
                        #"The little star began to glow brightly. It floated into the sky and joined the other stars."#,
                        #""Thank you, Finn!" the star called happily."#,
                        #"Finn smiled and returned home. He felt proud because he had helped a new friend."#,
                        #"From that night on, the little star shone especially brightly above Finn's home."#
                    ])
                ]
            )
        case .intermediate:
            return SampleStory(
                title: #"The Secret of the Moonlight Garden"#,
                imageName: "sample_intermediate",
                sections: [
                    SampleSection(heading: #"Beginning"#, paragraphs: [
                        #"One evening, a curious girl named Luna discovered a mysterious silver key behind her grandmother's bookshelf. A tiny moon was carved into the key, and it glowed softly in the darkness."#,
                        #"As Luna stepped into the backyard, she noticed a hidden wooden door covered with green vines. She slowly turned the key."#,
                        #"Behind the door was a magical garden filled with glowing flowers, sparkling butterflies, and enormous mushrooms."#,
                        #"“What a beautiful place!” Luna whispered in amazement."#
                    ]),
                    SampleSection(heading: #"Middle"#, paragraphs: [
                        #"Suddenly, Luna heard someone crying. Under a giant mushroom sat a small blue dragon named Milo."#,
                        #"“The Moonlight Crystal is missing,” Milo explained. “Without it, our garden will lose its magic forever.”"#,
                        #"Luna decided to help him."#,
                        #"Together, they followed a trail of silver footprints into a dark cave. Cold wind rushed past them, and strange shadows danced across the walls."#,
                        #"Although Luna was frightened, she took a deep breath and continued walking."#,
                        #"At last, they discovered the crystal trapped beneath a heavy rock. Luna used a strong branch to lift the rock while Milo pulled the crystal free."#,
                        #"“We did it!” they shouted excitedly."#
                    ]),
                    SampleSection(heading: #"End"#, paragraphs: [
                        #"When Luna and Milo returned the crystal to the garden, golden light spread across the ground. The flowers opened, butterflies danced, and the trees sparkled like diamonds."#,
                        #"“You saved our home!” Milo said, hugging Luna."#,
                        #"Before leaving, Luna promised to visit her new friend again."#,
                        #"As she walked home beneath the shining moon, she realized that being brave did not mean having no fear. It meant doing the right thing even when she was afraid."#
                    ])
                ]
            )
        case .advanced:
            return SampleStory(
                title: #"The City Above the Clouds"#,
                imageName: "sample_advanced",
                sections: [
                    SampleSection(heading: #"Beginning"#, paragraphs: [
                        #"High above the mountains, hidden among the clouds, floated a magnificent city called Aetheria. Its golden towers shimmered in the sunlight, and enormous crystal engines kept the city suspended in the sky."#,
                        #"Fourteen-year-old Aria had always dreamed of exploring the world beyond its silver gates. However, her grandfather, the city's oldest engineer, warned her that the skies were becoming increasingly dangerous."#,
                        #"One midnight, Aria awoke to a thunderous roar. The ground trembled beneath her feet, and the city's glowing towers suddenly went dark."#,
                        #"The Heart Crystal, which had powered Aetheria for centuries, was slowly losing its energy."#
                    ]),
                    SampleSection(heading: #"Middle"#, paragraphs: [
                        #"Determined to save her home, Aria boarded an abandoned flying ship with her loyal companion, a mechanical owl named Orion."#,
                        #"According to an ancient map, a powerful crystal lay hidden inside a mysterious temple beyond the Storm Mountains."#,
                        #"As they approached the mountains, violent winds shook the ship. Lightning flashed across the sky, tearing through the darkness."#,
                        #"“Turn back!” Orion cried."#,
                        #"“If we turn back now, our city will fall,” Aria replied, gripping the controls tightly."#,
                        #"After narrowly escaping the storm, they reached the temple. Inside, a magnificent crystal floated above a stone platform."#,
                        #"However, an ancient guardian appeared before them."#,
                        #"“Power belongs not to those who desire it, but to those who understand its responsibility,” the guardian declared."#,
                        #"Aria realized that taking the crystal would destroy the beautiful forest surrounding the temple. Rather than sacrificing another home to save her own, she asked the guardian to help her find another solution."#,
                        #"Impressed by her compassion, the guardian revealed how she could restore Aetheria's crystal using energy from the storm itself."#
                    ]),
                    SampleSection(heading: #"End"#, paragraphs: [
                        #"Aria and Orion returned just as the city began sinking beneath the clouds."#,
                        #"With her grandfather's assistance, Aria connected the flying ship's energy collector to the Heart Crystal. Brilliant blue light surged through the ancient engines, and the city slowly rose again."#,
                        #"Cheers echoed through the streets as sunlight broke through the clouds."#,
                        #"Her grandfather smiled proudly."#,
                        #"“You have discovered something more valuable than power,” he said. “Wisdom.”"#,
                        #"Standing beneath the golden towers, Aria gazed toward the endless horizon. She finally understood that true heroism was not simply about saving one's own world, but protecting the worlds of others as well."#,
                        #"Her greatest adventure had only just begun."#
                    ])
                ]
            )
        }
    }
}
