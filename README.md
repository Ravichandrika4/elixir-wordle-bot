# LexiBattle – Word Puzzle Game

**LexiBattle** is a web-based, Wordle-inspired word puzzle application developed using **Elixir** and modern web technologies. It provides an interactive environment where users can challenge themselves with word guessing games or watch the computer solve puzzles automatically.

The application combines Elixir-based game logic with a responsive frontend to deliver an engaging gaming experience.

## Features

- **User Mode:** Play the word puzzle by entering your own five-letter guesses.
- **Computer Mode:** Watch the computer automatically solve a randomly generated word.
- **Word Validation:** Accepts only valid five-letter words available in the application's word list.
- **Instant Feedback:** Provides Green, Yellow, and Red feedback to indicate correct letters and positions.
- **Game Completion Screen:** Displays the result, correct answer, and number of attempts after each game.
- **Statistics:** Tracks player games, wins, losses, win percentage, and average guesses.
- **Leaderboard:** Displays player rankings based on game performance.
- **Persistent Data:** Stores player statistics in a JSON file so that data remains available after server restarts.

## Technology Stack

| Category | Technologies |
|---|---|
| Backend | Elixir, Erlang/OTP |
| Web Server | Plug, Bandit |
| Data Handling | Jason, JSON |
| Frontend | HTML, CSS, JavaScript |
| Testing | ExUnit |
| Version Control | Git, GitHub |

## Project Structure

```text
lexibattle/
│
├── data/
│   ├── words.txt
│   └── statistics.json
│
├── frontend/
│   ├── index.html
│   ├── game.html
│   ├── computer.html
│   ├── how-to-play.html
│   ├── statistics.html
│   └── style.css
│
├── lib/
│   └── wordle_bot/
│       ├── game.ex
│       ├── guess.ex
│       ├── solver.ex
│       ├── words.ex
│       ├── stats.ex
│       ├── web_game.ex
│       └── router.ex
│
├── test/
│   └── wordle_bot_test.exs
│
├── server.exs
├── mix.exs
├── mix.lock
└── README.md
```

## Getting Started

### Prerequisites

Make sure you have the following installed:

- Elixir
- Erlang/OTP
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/Ravichandrika4/elixir-wordle-bot.git
```

### 2. Navigate to the Project

```bash
cd elixir-wordle-bot
```

### 3. Install Dependencies

**Windows PowerShell:**

```powershell
mix.bat deps.get
```

**Linux / macOS:**

```bash
mix deps.get
```

### 4. Start the Application

**Windows PowerShell:**

```powershell
mix.bat run --no-halt server.exs
```

**Linux / macOS:**

```bash
mix run --no-halt server.exs
```

### 5. Open in Browser

Visit:

```text
http://127.0.0.1:4000/
```

The application will be available locally while the server is running.

## How to Play

1. Open the application in your browser.
2. Select User Mode or Computer Mode.
3. In User Mode, enter a valid five-letter word.
4. Review the color feedback after each guess.
5. Find the correct word within six attempts.
6. View your game result and statistics.

### Feedback System

| Color | Meaning |
|---|---|
| Green | Correct letter in the correct position |
| Yellow | Correct letter in the wrong position |
| Red | Letter is not present in the target word |

## Running Tests

To execute the project's automated tests:

**Windows PowerShell:**

```powershell
mix.bat test
```

**Linux / macOS:**

```bash
mix test
```

## Key Implementation Details

- Elixir modules manage game creation, word validation, guessing, and game state.
- The solver narrows down possible answers using feedback from previous guesses.
- The Plug router handles HTTP requests and connects the frontend with backend functionality.
- JSON-based storage maintains player statistics between server sessions.
- ExUnit tests verify important application functionality.

## Future Enhancements

- Deploy the application for public access.
- Improve the computer solver's efficiency.
- Add additional game modes and difficulty levels.
- Enhance the user interface with animations and visual improvements.

## Repository

**GitHub:** https://github.com/Ravichandrika4/elixir-wordle-bot
## Live Demo

Try LexiBattle here:
https://elixir-wordle-bot.onrender.com

Deployed using Render.

---

*Developed as an Elixir-based web application to explore backend development, game logic, and frontend technologies.*
