# Bullet Bee 🐝

A 2D bullet hell game built with **Godot 4**, where you play as a bee fighting against waves of enemies and bullet patterns.

## Preview
<p align="center">
  <img src="https://github.com/user-attachments/assets/8291fefb-ac3a-404b-93ac-e1c1a3c3ea50" width="49%" />
  <img src="https://github.com/user-attachments/assets/da9427b0-2658-43dc-93be-f8817b84b685" width="49%" />
</p>

## How to Play

Take control of a bee, dodge incoming enemy bullets, and shoot back to survive.

<!-- Update these controls to match your actual input settings -->
| Action | Control |
|---|---|
| Move | WASD / Arrow Keys |
| Shoot | Space |
| Pause | Escape |

## How to Run

### Requirements

- [Godot Engine 4.7.1](https://godotengine.org/)

### Run from the Godot Editor

1. Clone the repository:

   ```bash
   git clone https://github.com/bellpy/bullet-bee.git
   ```

2. Open Godot.
3. Select **Import** and navigate to the cloned repository.
4. Select `project.godot`.
5. Press **F6** to run the current scene or **F5** to run the main project.

### Run from the Terminal

If you have Godot installed and available in your PATH:

```bash
godot --path .
```

If you installed Godot through Flatpak:

```bash
flatpak run org.godotengine.Godot --path .
```

## Project Structure

```text
bullet-bee/
├── assets/
│   ├── background/     # Backgrounds and UI graphics
│   └── sprites/        # Player, enemy and bullet sprites
├── autoload/
│   └── game.gd         # Global game state
├── entities/
│   ├── boss/           # Boss entity
│   ├── bullet/         # Player and enemy projectiles
│   ├── enemy1/         # Enemy entity
│   └── player/         # Player entity
├── scenes/
│   ├── level1.tscn     # Level 1
│   ├── level2.tscn     # Level 2
│   ├── level3.tscn     # Level 3
│   ├── level.gd        # Level logic
│   └── overlay.gd      # Game UI overlay
├── LICENSE
├── project.godot
└── README.md
```

## Built With

- [Godot Engine 4](https://godotengine.org/)
- GDScript
- 2D sprites and scene-based game architecture

## License

See [LICENSE](LICENSE) for details.
