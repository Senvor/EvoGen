<div align="center">

# EvoGen

**Evolution & Genesis Game**

A 2D pixel-art game made in Godot. You play a whole bloodline: explore, collect energy, have a baby before you grow old, then carry on as them.

![Hackatime](https://hackatime.hackclub.com/api/v1/badge/U0B4TE3MN1G/Senvor/EvoGen)

**[Website](https://evogen.senvor.dev)**

<a href="https://evogen.senvor.dev"><img src="site/og.png" alt="EvoGen" width="800" /></a>

</div>

---

## What is it?

EvoGen (short for Evolution & Genesis) is a top-down game made in Godot. You don't play one hero, you play a whole Family Line.

Each character ages, collects Energy and has to have a baby at a BioTech site before they die of old age. Then you carry on as the child, who inherits their parent's Traits, sometimes with a mutation.

Every run makes a new world, and the Family Tree keeps track of every life. If a character dies without a child, the Bloodline ends.

## Why I Built It

In most games, when you die you just respawn and nothing really changes. I wanted a game where death actually matters: you play as one character, they grow old, and if they have kids you carry on as the next generation. If your bloodline ends, that's it.

## Features

- **A walkable player**: a `CharacterBody2D` that moves with WASD at a fixed speed.
- **Directional animations**: idle and run animations for up, down and right (left just flips the right one), cut from a 32x32 sprite sheet.
- **A new world every run**: a 200x150 map with a village, ruins, caves, a desert and more to discover, using a temporary placeholder tileset.
- **A Character resource**: a data class for characters with a name, generation number, age, energy, traits, major events, alive/dead state with a cause of death, and links to a parent and children. The bloodline system uses it.
- **A bloodline system**: starts a bloodline with a first character, makes offspring for 100 energy, and moves to the next generation.
- **A BioTech site**: walk up, press E, name your baby and pick a trait to boost. It costs 100 energy and you carry on as the child.
- **Energy**: regenerates slowly, and orbs around the world give 10 each.
- **Traits**: speed, long life and energy saver, passed down with a 20% chance of mutation.
- **Family tree**: every generation with its traits, life events and how it ended.
- **Game over**: dying of old age without a baby ends the bloodline.
- **Saving**: autosaves, with a start menu and a pause menu.
- **Crisp pixel art**: textures use nearest-neighbour filtering so sprites don't blur.

## Controls

| Key | Action |
|---|---|
| **W** | Move up |
| **A** | Move left |
| **S** | Move down |
| **D** | Move right |
| **E** | Use the BioTech site |
| **T** | Family tree |
| **Esc** | Pause, or close a menu |

## Getting Started

### Dependencies

- To play in the browser: a modern browser with WebGL 2 (Chrome or Firefox with hardware acceleration on work well)
- To run from source: [Godot](https://godotengine.org/) 4.7 (the project uses the GL Compatibility renderer)

### Installing

No install needed to play: open **[evogen.senvor.dev](https://evogen.senvor.dev)**.

To get the source:

```
git clone https://github.com/Senvor/EvoGen.git
```

### Running it

1. Open Godot and **Import** the `project.godot` file from the cloned folder
2. Press **F5** (or the Play button) to run the main scene

## Help

- Browser says it can't run the full build? EvoGen needs WebGL 2. Try Chrome or Firefox with hardware acceleration on.
- Your bloodline ended? That's the whole point. Start a new bloodline from the start menu, and have a baby at a BioTech site before you get old next time.
- Out of energy? Pick up the orbs around the world, each one gives 10.

## Tech Stack

- **Godot 4** - game engine
- **GDScript** - all game logic: movement, bloodlines, traits, saving and menus
- **HTML5 export** - the web build on evogen.senvor.dev
- **GitHub Actions** - builds the web version and publishes it to GitHub Pages

## Project Structure

```
EvoGen/
├── .github/workflows/
│   ├── pages.yml             # builds the web version for evogen.senvor.dev
│   └── itch.yml              # optional itch.io upload
├── scenes/
│   ├── start_menu.tscn       # first screen: new bloodline or continue
│   ├── main.tscn             # the game: tile map, player and all screens
│   ├── hud.tscn              # on-screen character info and messages
│   ├── biotech_site.tscn     # the zone you press E in
│   ├── biotech_menu.tscn     # name your baby and pick a trait
│   ├── energy_orb.tscn       # energy pickup
│   ├── transition.tscn       # fade when you become the child
│   └── family_tree.tscn, game_over.tscn, pause_menu.tscn
├── scripts/                  # one script per scene above, plus:
│   ├── bloodline.gd          # energy, aging, offspring and generations
│   ├── character.gd          # Character resource (traits, events, parent/children)
│   ├── traits.gd             # trait list, inheritance and mutation
│   ├── orb_spawner.gd        # keeps energy orbs around the world
│   ├── save_game.gd          # reads and writes the save file
│   ├── map.gd                # builds a new 200x150 world every run
│   └── player.gd             # WASD movement and animations
├── sprites/
│   └── Player.png            # player sprite sheet
├── tilesets/
│   └── evogen_test_tiles.png # temporary test tiles
├── site/                     # website (evogen.senvor.dev)
├── export_presets.cfg        # web export settings
├── project.godot             # Godot project settings and input map
└── LICENSE
```

## What I Learned

- Getting started with Godot and GDScript
- Tile maps and directional player animations
- Using custom Resources to store a character's data, like age, traits, parents and children
- Building a simple aging and bloodline system that passes play to the next generation
- Trait inheritance with random mutation
- Saving and loading game state to a file
- Procedurally generating a new map every run
- Menus, scene transitions and exporting a Godot game to the web

## AI Usage

<!-- TODO: one or two lines on how you used AI here -->

## License

This project is licensed under the [MIT License](LICENSE). You're free to use, modify, and share it, as long as the original copyright notice is kept.
