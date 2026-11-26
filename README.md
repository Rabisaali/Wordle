# Wordle - COAL Semester Project

A console-based implementation of the popular Wordle word-guessing game, developed using x86 Assembly Language (MASM) and the Irvine32 Library as part of the Computer Organization and Assembly Language (COAL) course.

## About the Project

Wordle is a word-guessing game in which the player has to identify a randomly selected five-letter word within six attempts. After each guess, the game provides colour-coded feedback to help the player determine which letters are correct and whether they are in the right positions.

## Features

* **Random Word Selection:** Selects a secret word randomly from an external word bank (`Words.txt`).
* **Six Attempts:** Players get a maximum of six attempts to guess the correct word.
* **Input Validation:** Validates user input to ensure guesses meet the required format.
* **Colour-Coded Feedback:** Uses green, yellow, and grey to indicate letter correctness and position.
* **On-Screen Keyboard:** Displays the alphabet and updates letter statuses based on previous guesses.
* **Animations:** Includes visual effects for a more interactive gameplay experience.
* **External Word Bank:** Stores words separately in `Words.txt`.

## Technologies Used

* x86 Assembly Language
* MASM (Microsoft Macro Assembler)
* Irvine32 Library
* Microsoft Visual Studio

## Project Structure

```text
Wordle/
├── Wordle/
│   ├── Wordle.asm             # Main Assembly source code
│   ├── Wordle.vcxproj         # Visual Studio project file
│   ├── Wordle.vcxproj.filters # Visual Studio solution folder filters
│   └── Words.txt              # External word bank
├── Wordle.slnx                # Visual Studio solution file
└── README.md                  # Project documentation
```

## Requirements

* Windows Operating System
* Microsoft Visual Studio (with MASM enabled)
* Irvine32 Library installed at `C:\Irvine`

## How to Run

1. Download or clone this repository and extract the files.
2. Open `Wordle.slnx` in Visual Studio and make sure the solution platform is set to **x86** (not x64).
3. Verify MASM is enabled under **Project > Build Dependencies > Build Customizations... > masm**.
4. In **Project > Properties**, ensure:
   * **Microsoft Macro Assembler > General > Include Paths** includes `C:\Irvine`
   * **Linker > General > Additional Library Directories** includes `C:\Irvine`
   * **Linker > Input > Additional Dependencies** includes `Irvine32.lib`
5. Ensure `Words.txt` is in your working/project folder so the program can load the word bank.
6. Build and run the project.

## How to Play

1. The game randomly selects a five-letter secret word.
2. Enter a valid five-letter word as your guess.
3. The game provides colour-coded feedback:
   - 🟩 **Green:** Correct letter in the correct position.
   - 🟨 **Yellow:** Correct letter in the wrong position.
   - ⬜ **Grey:** Letter does not appear in the secret word.
4. Use the feedback and on-screen keyboard to make your next guess.
5. Guess the secret word within six attempts to win!

## Course Information

* **Course:** Computer Organization and Assembly Language (COAL)
* **Project:** Wordle
* **Programming Language:** x86 Assembly

*Developed as a semester project for the COAL course.*
