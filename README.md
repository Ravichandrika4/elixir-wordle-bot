# 🎮 LexiBattle – Word Puzzle Game

**LexiBattle** is a web-based Wordle-inspired word guessing game built using **Elixir, HTML, CSS, and JavaScript**.

Challenge yourself to find the hidden five-letter word in six attempts. Play against the game, watch the computer solve puzzles, track your performance, and compete on the leaderboard!

## ✨ Features

### 🎯 User Mode
- Guess a hidden five-letter word in six attempts.
- Get instant Green, Yellow, and Grey feedback.
- Use the on-screen or physical keyboard.
- Invalid words are rejected without consuming an attempt.
- View a winning or losing completion screen.
- Start a new game using Play Again.

### 🤖 Computer Mode
- Let the computer solve Wordle puzzles automatically.
- Uses word filtering and feedback analysis to narrow down possible answers.

### 📊 Statistics
- Track games played, wins, and losses.
- View win percentage and average guesses.
- Player statistics are saved locally.

### 🏆 Leaderboard
- Displays player rankings based on win percentage.
- Uses total wins as a tie-breaker.
- Compare your performance with other players.

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Elixir | Backend programming |
| Erlang/OTP | Runtime environment |
| Plug | HTTP routing |
| Bandit | Web server |
| Jason | JSON encoding and decoding |
| HTML | Web page structure |
| CSS | Styling and layout |
| JavaScript | Game interactions |
| ExUnit | Automated testing |
| Git & GitHub | Version control |

## 📁 Project Structure

```text
elixir-wordle-bot/
│
├── data/
│   ├── words.txt
│   └── statistics.json
│
├── frontend/
│   ├── index.html
│   ├── game.html
│   ├── computer.html
│   ├── statistics.html
│   ├── how-to-play.html
│   └── style.css
│
├── lib/
│   ├── wordle_bot.ex
│   └── wordle_bot/
│       ├── words.ex
│       ├── solver.ex
│       ├── guess.ex
│       ├── game.ex
│       ├── stats.ex
│       ├── router.ex
│       └── web_game.ex
│
├── test/
│   ├── wordle_bot_test.exs
│   └── wordle_bot_stats_test.exs
│
├── server.exs
├── mix.exs
├── mix.lock
└── README.md
```

## ⚙️ Requirements

- Elixir 1.12 or later
- Erlang/OTP
- Git
- A modern web browser

## 🚀 Installation and Setup

### 1. Clone the repository

```bash
git clone https://github.com/Ravichandrika4/elixir-wordle-bot.git
cd elixir-wordle-bot
```

### 2. Install dependencies

On Windows PowerShell:

```powershell
mix.bat deps.get
```

### 3. Start the server

```powershell
mix.bat run --no-halt server.exs
```

### 4. Open the game

Visit:

```text
http://127.0.0.1:4000/
```

The LexiBattle home page will open. Choose User Mode, Computer Mode, or Statistics to explore the application.

**Note for Windows users:** If PowerShell blocks `mix.ps1` due to execution policies, use `mix.bat` instead.

## 🧪 Run Tests

```powershell
mix.bat test
```

## 🧠 How the Game Works

1. A player starts a new game.
2. The backend selects a valid five-letter target word.
3. The player submits a guess.
4. The backend validates the word and generates feedback.
5. The frontend displays colored tiles.
6. The game continues until the player wins or uses all six attempts.
7. Player statistics and leaderboard data are updated.

## 🔮 Future Improvements

- Deploy the game online for public access.
- Add more interactive animations.
- Improve computer solver strategies.
- Add additional player performance insights.

## 👩‍💻 Project Information

**Project Name:** LexiBattle  
**Language:** Elixir, JavaScript, HTML, CSS  
**Repository:** [GitHub – elixir-wordle-bot](https://github.com/Ravichandrika4/elixir-wordle-bot)

---

**Built with ❤️ using Elixir**

*Think smart. Guess wisely. Win the battle!* 🎯
