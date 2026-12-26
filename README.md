<div align="center">

# EvoGen

**Evolution & Genesis Game**

A 2D game I'm making in Godot. Right now it's early days: a player you can walk around a tile map, plus the start of a character system built around generations.

![Hackatime](https://hackatime.hackclub.com/api/v1/badge/U0B4TE3MN1G/Senvor/EvoGen)

**[Website](https://evogen.senvor.dev)**

<a href="https://evogen.senvor.dev"><img src="site/og.png" alt="EvoGen" width="800" /></a>

</div>

---

> **Status: in progress.** It's early days. There's a walkable player and a tile map so far, and the generations system is just getting started.

## What is it?

EvoGen (short for Evolution & Genesis) is a game I'm building in Godot. It's still early, so this README only covers what's actually in the project so far.

## Why I Built It

In most games, when you die you just respawn and nothing really changes. I wanted a game where death actually matters: you play as one character, they grow old, and if they have kids you carry on as the next generation. If your bloodline ends, that's it.

## What exists so far

- **A walkable player** - a `CharacterBody2D` that moves with WASD at a fixed speed
- **Directional animations** - idle and run animations for up, down and right (left just flips the right one), cut from a 32x32 sprite sheet
- **A tile map** - a `TileMapLayer` using a temporary placeholder tileset
- **A Character resource** - a data class for characters with a name, generation number, age, energy, traits, major events, alive/dead state with a cause of death, and links to a parent and children. The bloodline system uses it.
- **A bloodline system** - starts a bloodline with a first character, makes offspring for 100 energy, and moves to the next generation
- **A BioTech site** - walk up, press E and name your baby. It costs 100 energy and you carry on as the child
- **Crisp pixel art** - textures use nearest-neighbour filtering so sprites don't blur

## Controls

| Key | Action |
|---|---|
| **W** | Move up |
| **A** | Move left |
| **S** | Move down |
| **D** | Move right |
| **E** | Use the BioTech site |
| **Esc** | Close the menu |

## Getting Started

### Dependencies

- [Godot](https://godotengine.org/) 4.7 (the project uses the GL Compatibility renderer)

### Running it

```
git clone https://github.com/Senvor/EvoGen.git
```

1. Open Godot and **Import** the `project.godot` file from the cloned folder
2. Press **F5** (or the Play button) to run the main scene

## Tech Stack

- **Godot 4** - game engine
- **GDScript** - player movement, animation and the Character resource

## Project Structure

```
EvoGen/
├── scenes/
│   ├── main.tscn             # main scene: tile map + player
│   └── hud.tscn              # on-screen character info
├── scripts/
│   ├── main.gd               # starts the bloodline
│   ├── bloodline.gd          # bloodline: offspring and generations
│   ├── player.gd             # WASD movement and animations
│   ├── character.gd          # Character resource (generations, traits, parent/children)
│   ├── map.gd                # builds a new 200x150 test world every run
│   └── hud.gd                # shows the current character's name, generation, age and energy
├── sprites/
│   └── Player.png            # player sprite sheet
├── tilesets/
│   └── evogen_test_tiles.png # temporary test tiles
├── site/                     # website (evogen.senvor.dev)
└── project.godot             # Godot project settings and input map
```

## What I Learned

- Getting started with Godot and GDScript
- Tile maps and directional player animations
- Using custom Resources to store a character's data, like age, traits, parents and children
- Building a simple aging and bloodline system that passes play to the next generation

## License

This project is licensed under the [MIT License](LICENSE). You're free to use, modify, and share it, as long as the original copyright notice is kept.
