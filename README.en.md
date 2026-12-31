# <img src="logo.png" alt="Swarm Alarm" width="320">

[Deutsche Version](README.md) (more details, all sources)

**Website with videos and tester sign-up:** [swarm.mabu.red/en](https://swarm.mabu.red/en/)

A party game for the whole family. **One person** wears the Meta Quest and is a giant spider. **Everyone else** attacks with their iPhones or iPads as insects. A huge web hangs between the trees of a sunny forest, with the spider's five treasures stuck in it: a doughnut, a honeycomb, an apple, cheese and a strawberry. The insects want to steal them.

1. **Nibble it free:** an insect reaches a treasure and chews through the threads. The spider gets an alarm at once.
2. **Carry it home:** the treasure sits on the insect's back and slows it down. A glowing trail leads to its own nest. A red arrow shows the spider where the thief is.
3. **Caught:** if the spider stings or catches the thief, the treasure snaps back into the web. The insect hatches again in its nest a moment later.

At the start, the insects wait in their nests for six seconds so the spider can look around. If all five treasures are stolen within five minutes, the insects win. If not, the spider wins. Insects can also bite the spider. When it runs out of health, it is dizzy for five seconds and cannot catch anything.

**Status:** early prototype. Tested on a Mac with several copies on one network, not yet on a real Quest.

## Fair for young and old

- **Many against one:** the more people play, the tighter the treasures stick and the faster the spider recharges.
- **Your skill:** on the start page everyone picks "New here", "Skilled" or "Pro". On the Quest, move the right stick up or down. New players nibble faster, tap less to break free, hatch sooner and stay protected for longer.
- **It adapts:** after every round the game adjusts your skill a little. If you get caught a lot during a round, you get help right away.

The Quest and the iPhones need the same version of the game for this.

## Test mode: is the game fair?

On the start page in the Quest, press the left grip button. You play the spider while the AI plays 2, then 4, then 6 people: little kids, skilled players and pros. After every round the board tells you whether it was fair and what got in the way. Move the right stick to say how it felt to you. Real iPhones can join, and the AI only fills the empty places.

## Testers wanted

We are looking for families who play the game and tell us what to improve. Please open an [issue](https://github.com/ma3u/swarm-alarm/issues/new): which Quest and which iPhone or iPad do you have, and how many people play? Issues are public, so please do not post e-mail addresses or phone numbers.

## Spider (Quest)

| Button | What it does |
|---|---|
| Right arm | Strike with the venom claw |
| Left index finger | Shoot a thread. Whatever sticks to it is pulled in and wrapped up |
| Left hand to mouth | Eat the wrapped insect and get health back |
| A | Big jump to where you look. Press A again to be pulled back |
| X | Sticky web: all insects slow down. The peacock spider dances instead |
| Right index finger | Start, and web quake during the game |
| Left stick | Climb around the web |
| Before the start: X or right stick | Choose another spider |
| Before the start: B | English or German |
| Before the start: Y | Hear the spider's story |

| Spider | Special in the game |
|---|---|
| King Baboon Spider | when its web quakes, insects drop to the forest floor, stunned, and lose their loot |
| Peacock Spider | when it dances, all insects at the web fall in love and stop for three seconds. It also jumps often and far |
| Darwin's Bark Spider | shoots several threads and catches up to three insects at once |
| Spitting Spider | spits its sticky web twice as often |
| Bolas Spider | holds its prey the longest, even moths |

## Insects (iPhone and iPad)

Steer on the left, use your ability on the right. If you are wrapped up, tap fast to break free. The game starts in the language of your device; the button at the top left switches it.

| Animal | Ability |
|---|---|
| Green Tiger Beetle | sprints so fast that everything turns into a blur |
| Pine Chafer (rare) | screeches so loudly that the spider drops its catch |
| Minotaur Beetle | charges with three horns, the claw bounces off |
| Acorn Weevil | drills and frees treasures three times as fast |
| Streblognathus Ant | calls two helpers and then carries treasures much faster |
| Red-headed Centipede | numbs the spider's claw |
| Yellow-spotted Stink Bug | makes a cloud in which no thread sticks |
| Migratory Locust | mega jump |
| Japanese Giant Hornet | flies and dives |
| Giant Peacock Moth | flies and sheds scales, so threads slip off |

Every animal has a short story. "Hear my story" plays it. All 15 texts are in [`docs/geschichten.md`](docs/geschichten.md), in English and German. They are read by an artificial voice.

All devices must be on the same Wi-Fi and use the same version of the game.

## Try it on a Mac

You need [Godot 4.8](https://godotengine.org).

```bash
godot --path . -- --rolle=verteidiger --sprache=en
godot --path . -- --rolle=insekt --sprache=en
```

## Credits

The animals are 3D scans of real animals. Authors, links and licences are listed in the [German README](README.md#tiere). All five spiders are based on the same tarantula scan. Four of them have new colours and patterns, so the real species look different. Sounds, music and the voice in the stories were made with [ElevenLabs](https://elevenlabs.io), forest scans come from [Poly Haven](https://polyhaven.com) (CC0).
