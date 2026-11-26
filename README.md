
# Wordle - COAL Semester Project

A console-based implementation of the popular Wordle word-guessing game, developed using x86 Assembly Language (MASM) and the Irvine32 Library as part of the Computer Organization and Assembly Language (COAL) course.

## About the Project

Wordle is a word-guessing game in which the player has to identify a randomly selected five-letter word within six attempts.

After each guess, the game provides colour-coded feedback to help the player determine which letters are correct and whether they are in the right positions.

## Features

- **Random Word Selection:** Selects a secret word randomly from an external word bank (`Words.txt`).
- **Six Attempts:** Players get a maximum of six attempts to guess the correct word.
- **Input Validation:** Validates user input to ensure guesses meet the required format.
- **Colour-Coded Feedback:** Uses green, yellow, and grey to indicate letter correctness and position.
- **On-Screen Keyboard:** Displays the alphabet and updates letter statuses based on previous guesses.
- **Animations:** Includes visual effects for a more interactive gameplay experience.
- **External Word Bank:** Stores words separately in `Words.txt`.

## Technologies Used

- x86 Assembly Language
- MASM (Microsoft Macro Assembler)
- Irvine32 Library
- Microsoft Visual Studio

## Project Structure

```text
COAL-Wordle/
│
├── wordle.asm       # Main Assembly source code
├── Words.txt        # External word bank
└── README.md        # Project documentation
```

## Requirements

- Windows Operating System
- Microsoft Visual Studio
- MASM Assembler
- Irvine32 Library

## How to Run

1. Clone or download this repository.
2. Open the project in Visual Studio with MASM and Irvine32 configured.
3. Ensure that `Words.txt` is accessible from the program's working directory.
4. Build and run the project.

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

- **Course:** Computer Organization and Assembly Language (COAL)
- **Project:** Wordle
- **Programming Language:** x86 Assembly

*Developed as a semester project for the COAL course.*
