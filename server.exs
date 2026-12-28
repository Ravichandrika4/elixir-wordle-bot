{:ok, _pid} =
{:ok, _game_pid} = WordleBot.WebGame.start_link([])
  Bandit.start_link(
    plug: WordleBot.Router,
    port: 4000,
    ip: {127, 0, 0, 1}
  )

IO.puts("LexiBattle server running at http://127.0.0.1:4000")

Process.sleep(:infinity)