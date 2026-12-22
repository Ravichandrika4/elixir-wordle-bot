# Wordle Bot – Automated Word Puzzle Solver

An automated Wordle solver built using **Elixir**. The bot communicates with a Wordle REST API, analyzes feedback, filters possible words, automatically plays games, and generates performance statistics.

## Features

- **Automated Gameplay:** Registers the bot, creates games, and submits guesses automatically.
- **Word Filtering:** Narrows down possible answers using Wordle feedback.
- **Feedback Analysis:** Uses Green (G), Yellow (Y), and Red (R) feedback.
- **REST API Integration:** Communicates with the Wordle API.
- **Performance Statistics:** Reports wins, losses, win rate, average guesses, and errors.
- **Automated Testing:** Includes a test suite for verifying core functionality.

## Technology Stack

| Technology | Purpose |
|---|---|
| Elixir | Main programming language |
| Erlang/OTP | Runtime environment |
| Jason | JSON encoding and decoding |
| REST API | Game communication |
| ExUnit | Automated testing |
| Git & GitLab | Version control and collaboration |

## Project Structure

```text
wise_5_batch2/
├── data/
│   └── words.txt
├── lib/
│   ├── wordle_bot.ex
│   └── wordle_bot/
│       ├── words.ex
│       ├── solver.ex
│       ├── guess.ex
│       ├── game.ex
│       └── stats.ex
├── test/
│   └── wordle_bot_test.exs
├── demo.exs
├── mix.exs
├── mix.lock
└── README.md
