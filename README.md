# Super Mario - x86 Assembly Game

A classic Super Mario-inspired platformer game written in x86 Assembly language (MASM32) with sound effects, multiple levels, enemies, power-ups, and a timer system.

## Table of Contents
- [Overview](#overview)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [How to Play](#how-to-play)
- [Game Mechanics](#game-mechanics)
- [File Structure](#file-structure)
- [Technical Details](#technical-details)
- [Troubleshooting](#troubleshooting)

## Overview

This is a console-based platformer game inspired by Super Mario Bros, implemented in x86 Assembly language. The game features multiple level sections, enemy AI, collectibles, power-ups, a timer system, and a final boss battle against Bowser.

**Student ID:** 24i-0519

## Features

### Gameplay Features
- **Two Levels**: 1 main level (World 1-1) + 1 boss level
- **Enemy Types**:
  - Goomba (G) - Brown enemies with basic patrol
  - Koopa Troopa (K) - Green enemies with patrol behavior
  - Bowser (B) - Boss enemy with zigzag movement pattern
- **Power-ups**:
  - Coins (0) - Collect for points
  - Mushrooms (*) - Grant 2 extra lives and temporary invincibility
  - Coin Magnet - Attracts nearby coins automatically
- **Mechanics**:
  - Jumping and falling physics
  - Collision detection
  - Lives system (starts with 3)
  - Score tracking with time bonus
  - Timer system (120 seconds per level)
  - High score persistence
  - Flying cheat code with limited uses (3 times)

### Technical Features
- Level loading from external text files
- Background music and sound effects
- Pause menu functionality
- High score system with file persistence
- Player name registration
- Color-coded graphics using text mode
- Time bonus calculation on level completion

## Prerequisites

### Required Software
- **MASM32 SDK** - Microsoft Macro Assembler
- **Irvine32 Library** - For console I/O operations
- **Windows OS** - Required for WinAPI sound functions

### Required Files
- `Irvine32.inc` - Irvine library include file
- `Irvine32.lib` - Irvine library file
- `macros.inc` - Macro definitions
- `winmm.lib` - Windows Multimedia library

### Sound Files (WAV format)
Place these in the same directory as the executable:
- `Title BGM.wav` - Main menu music
- `jumpMario.wav` - Jump sound effect
- `Coin.wav` - Coin collection sound
- `enemyDie.wav` - Enemy defeat sound
- `Player Down.wav` - Player death sound
- `helicopter.wav` - Flying cheat sound
- `flag.wav` - Level completion sound
- `level1.wav` - Level 1 background music
- `bosslvl.wav` - Boss level music
- `powerUp.wav` - Power-up collection sound

### Map Files (TXT format)
- `l1m1.txt` - Level 1 (World 1-1) - Part 1
- `l1m2.txt` - Level 1 (World 1-1) - Part 2
- `l1m3.txt` - Level 1 (World 1-1) - Part 3
- `fm1.txt` - Final boss level map

**Note**: The three l1m files (l1m1, l1m2, l1m3) represent different sections of the same level (World 1-1). The player progresses through these sections by moving right/left at screen boundaries.

### Score File
- `score.txt` - High scores storage (auto-created)

## Installation

1. **Install MASM32 SDK**
   - Download from: http://www.masm32.com/
   - Install to default directory (C:\masm32)

2. **Install Irvine32 Library**
   - Place `Irvine32.inc` and `Irvine32.lib` in your project directory
   - Or add to MASM32 include/lib paths

3. **Prepare Game Files**
   ```
   YourGameFolder/
   ├── mario.asm          (your source code)
   ├── l1m1.txt           (level 1-1 map)
   ├── l1m2.txt           (level 1-2 map)
   ├── l1m3.txt           (level 1-3 map)
   ├── fm1.txt            (boss level map)
   ├── Title BGM.wav      (sound files)
   ├── jumpMario.wav
   ├── Coin.wav
   └── ... (other sound files)
   ```

4. **Compile the Game**
   ```batch
   ml /c /coff /Cp mario.asm
   link /SUBSYSTEM:CONSOLE mario.obj Irvine32.lib winmm.lib
   ```

5. **Run**
   ```batch
   mario.exe
   ```

## How to Play

### Main Menu Controls
- **W** - Move selection up
- **S** - Move selection down
- **Enter** - Select option

### Menu Options
1. **Start Game** - Begin new game
2. **View High Scores** - Display saved scores
3. **Instructions** - View game controls
4. **Exit Game** - Quit

### In-Game Controls

| Key | Action |
|-----|--------|
| **W** | Jump (5 blocks high) |
| **A** | Move Left |
| **D** | Move Right |
| **C** | Activate Coin Magnet (3x3 radius, 80 ticks duration) |
| **F** | Flying Cheat (15 blocks up, 60 tick hover) - Limited to 3 uses |
| **P** | Pause Game |
| **X** | Exit to Menu (from pause) |

### Pause Menu
- **R** - Resume game
- **X** - Exit to main menu

## Game Mechanics

### Movement & Physics
- **Jumping**: Jump 5 blocks high, press A/D while jumping to move horizontally
- **Falling**: Automatic gravity when not on solid ground
- **Collision**: Cannot pass through walls, poles, stairs, or stones
- **Flying Cheat**: Press F to fly up 15 blocks and hover for 60 ticks (limited to 3 uses per game)

### Timer System
- Each level starts with **120 seconds**
- Timer decreases every second
- **Time Bonus**: Remaining time × 50 points awarded upon level completion
- **Time's Up**: Lose all lives when timer reaches 0

### Scoring System
- **Coin Collection**: +300 points per coin
- **Goomba Defeat**: +100 points (jump on enemy)
- **Koopa Defeat**: +150 points (jump on enemy)
- **Bowser Defeat**: +5000 points
- **Flag Touch**: Level completion
- **Time Bonus**: Remaining seconds × 50 points

### Lives & Damage
- Start with **3 lives**
- Lose 1 life when:
  - Touching enemy from the side or below
  - Hitting fire rods (R)
  - Time runs out (instant game over)
- Falling in lava (F) - instant death (all lives lost)
- Gain 2 lives from mushroom power-up

### Power-Ups

#### Mushroom (*)
- Grants 2 extra lives
- Provides temporary invincibility
- Single use per collection
- Enemies die on contact while powered up

#### Coin Magnet (Press C)
- Attracts all coins within 3 blocks radius
- Duration: 80 game ticks (~16 seconds)
- Auto-collects coins in range
- Unlimited uses per game

#### Flying Power (Press F)
- Flies up 15 blocks
- Hovers for 60 ticks
- Limited to **3 uses per game**
- Can move left/right while hovering

### Enemies

#### Goomba (G)
- Brown colored
- Patrols between defined boundaries
- Defeated by jumping on top
- Worth 100 points

#### Koopa Troopa (K)
- Green colored
- Patrols between defined boundaries
- Defeated by jumping on top
- Worth 150 points

#### Bowser (B) - Boss
- Red colored (Boss Level only)
- Zigzag movement pattern (horizontal + vertical)
- Appears after touching the flag at the end of World 1-1
- Worth 5000 points
- Requires precise timing to defeat

### Level Progression
1. **World 1-1**: Main level divided into 3 connected sections
   - Section 1 (l1m1.txt): 4 enemies (2 Goombas, 2 Koopas)
   - Section 2 (l1m2.txt): 4 enemies (2 Goombas, 2 Koopas)
   - Section 3 (l1m3.txt): 5 enemies (3 Koopas, 2 Goombas)
   - Move right at screen edge to advance to next section
   - Move left at screen edge to return to previous section
   - Touch the flag at the end of Section 3 to complete the level
   - **Time Bonus**: Remaining time × 50 points added to score
2. **Boss Level**: Bowser battle (triggered after touching flag in World 1-1)
   - Timer resets to 120 seconds
   - Defeat Bowser to win the game

### Map Elements

| Symbol | Element | Description |
|--------|---------|-------------|
| X | Player | Your character |
| 0 | Coin | Collectible (+300 points) |
| G | Goomba | Enemy (jump to defeat) |
| K | Koopa | Enemy (jump to defeat) |
| B | Bowser | Boss enemy |
| * | Mushroom | Power-up (+2 lives) |
| = | Flag | Level completion |
| \| | Pole | Obstacle |
| - | Stair | Platform |
| (space) | Ground | Various terrain |
| S | Stone | Solid block |
| R | Fire Rod | Damage zone |
| F | Lava | Instant death |

### Game Over Conditions
- **Win**: Defeat Bowser in the boss level
- **Lose**: Lives reach 0 or time runs out

## File Structure

### Map File Format (.txt)
Maps are 120x30 character grids with the following encoding:
- `0` = Sky/empty space
- `s` = Soil
- `g` = Grass
- `p` = Pole
- `b` = Stair block
- `c` = Coin
- `l` = Cloud
- `f` = Flag
- `G` = Goomba spawn
- `K` = Koopa spawn
- `S` = Stone
- `B` = Black background
- `F` = Lava
- `R` = Fire rod
- `M` = Mushroom

### Score File Format (score.txt)
```
PlayerName1: 5000
PlayerName2: 3500
PlayerName3: 1200
```

## Technical Details

### Memory Layout
- **Screen Grid**: 120 columns × 30 rows (3600 bytes)
- **Max Enemies**: 10 per level
- **Player Name**: 50 character buffer
- **File Buffers**: 4096 bytes (maps), 5000 bytes (scores)

### Color Scheme
Uses Windows console colors:
- Blue background for sky
- Green for grass
- Brown for soil and Goombas
- White for clouds
- Yellow for coins
- Red for lava and Bowser
- Black background for boss level

### Enemy AI
- **Patrol Logic**: Enemies move between MinX and MaxX boundaries
- **Direction Toggle**: Reverses when reaching boundary
- **Bowser AI**: Zigzag pattern with vertical oscillation (Y: 7-14)

### Collision Detection
- Grid-based collision system
- Checks adjacent cells for obstacles
- Enemy collision uses exact position matching
- Jump victory requires hitting from above (ebx=1)

### Timer Implementation
- Timer counter increments with each game loop iteration
- Every 10 counter increments = 1 second
- Timer decreases by 1 every second
- Game over when timer reaches 0

### Sound System
- Uses Windows Multimedia API (`PlaySound`)
- Supports async playback (SND_ASYNC)
- Background music loops (SND_LOOP)
- Multiple sound channels

## Troubleshooting

### Common Issues

**Game won't compile**
- Ensure MASM32 is installed correctly
- Check that Irvine32 library is in the correct path
- Verify all include files are present

**No sound playing**
- Check that all WAV files are in the executable directory
- Ensure file names match exactly (case-sensitive)
- Verify WAV files are valid and not corrupted

**Map not loading**
- Verify map files (l1m1.txt, l1m2.txt, l1m3.txt, fm1.txt) exist
- Check file permissions
- Ensure files are in the same directory as the executable

**High scores not saving**
- Check write permissions in game directory
- Ensure score.txt is not read-only
- Verify sufficient disk space

**Game crashes**
- Make sure all required DLLs are present (Irvine32, winmm)
- Check that map files are properly formatted
- Verify enemy data arrays are correctly initialized

**Player falls through platforms**
- Check map file for proper ground markers (s, g, S)
- Ensure collision detection is functioning
- Verify grid coordinates are within bounds

**Timer not working**
- Ensure UpdateTimer is called in game loop
- Check that timerCounter and timeLeft are initialized
- Verify timer display on screen

**Flying cheat not working**
- Check if you've already used all 3 fly attempts
- Verify flyCount variable is initialized to 3
- Ensure F key is being detected properly

## Educational Value

This project demonstrates:
- Low-level game programming concepts
- Assembly language programming
- Memory management and data structures
- File I/O operations
- WinAPI integration
- Game physics implementation
- Collision detection algorithms
- State management
- Sound integration
- Timer implementation
- Resource management (limited power-ups)

## Notes

- The game runs in Windows Console mode (text-based graphics)
- Performance depends on CPU speed and Delay values
- Screen size must be at least 120x30 characters
- Some terminals may not support all color combinations
- Flying power is limited to 3 uses to balance gameplay
- Time bonus encourages fast completion

## Credits

**Developer**: Student 24i-0519  
**Course Project**: Assembly Language Programming  
**Libraries Used**: Irvine32, MASM32  
**Inspired by**: Super Mario Bros (Nintendo)

## License

This is an educational project. All rights to Super Mario characters and concepts belong to Nintendo.

---

**Enjoy the game!**
