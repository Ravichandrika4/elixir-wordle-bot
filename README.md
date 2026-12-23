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
### Module Overview

| Module | Responsibility |
|---|---|
| `WordleBot` | Main entry point and statistics |
| `Words` | Loads and validates the word list |
| `Solver` | Generates feedback and filters candidates |
| `Guess` | Handles API registration and guesses |
| `Game` | Manages automated gameplay |
| `Stats` | Calculates performance statistics |

## How It Works

1. Registers the bot with the Wordle API.
2. Creates a new game.
3. Selects a candidate word.
4. Submits the guess to the API.
5. Analyzes the returned feedback.
6. Filters out invalid candidate words.
7. Repeats until the game ends.
8. Displays performance statistics.

## Requirements

- Elixir 1.12 or later
- Erlang/OTP
- Internet connection

## Installation

Clone the repository:

```bash
git clone <git@repo.we4shakthi.in:bvrit/wise-lab-2/wise_5_batch2.git>
cd wise_5_batch2
```

## Running the Project on Windows

### 1. Install Dependencies

```powershell
mix.bat deps.get
```

### 2. Run a Single Game

Create a demo file:

```powershell
@'
WordleBot.run("Demo Bot", 1)
'@ | Set-Content demo.exs
```

Execute the bot:

```powershell
mix.bat run demo.exs
```

### 3. Run Multiple Games (100 Games)

```powershell
@'
WordleBot.run("Demo Bot", 100)
'@ | Set-Content demo.exs
```

```powershell
mix.bat run demo.exs
```

### 4. Run Tests

```powershell
mix.bat test
```

### Note for Windows Users

If PowerShell blocks `mix.ps1` due to execution policies, use `mix.bat` instead. This allows Elixir Mix commands to run without changing PowerShell security settings.

## Run the Demo

Run one automated Wordle game:

```bash
mix run demo.exs
```

The `demo.exs` script contains:

```elixir
WordleBot.run("Demo Bot", 1)
```

The bot registers and plays one game using the Wordle API.

### Example Output

```text
Wordle Bot Statistics
---------------------
Total games: 1
Wins: 1
Losses: 0
Win rate: 100.0%
Average guesses: 6.0
Errors: 0
Error details: []
```

*This is an example from one successful execution. Actual results may vary.*

## Performance Evaluation

Recorded results from a 100-game execution:

| Metric | Result |
|---|---:|
| Total Games | 100 |
| Wins | 86 |
| Losses | 14 |
| Win Rate | 86.0% |
| Average Guesses | 4.76 |
| Errors | 0 |

## Run Tests

```bash
mix test
```

Latest verified result:

```text
17 tests, 0 failures
```

## Wordle API

The project uses:

https://wordle-api.we4shakthi.in

An active internet connection is required for gameplay.

## Future Improvements

- Improve candidate selection strategies.
- Reduce average guesses.
- Add more solver test cases.
- Build a visual statistics dashboard.

## Project Status

Core implementation, API integration, automated gameplay, and statistics reporting are completed.

---

**Built with Elixir | Automated Wordle Solver**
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
