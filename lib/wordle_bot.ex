defmodule WordleBot do
  @moduledoc """
  Runs Wordle games and displays their statistics.
  """

  @doc """
  Registers the bot, plays the requested number of games,
  and displays the final statistics.
  """
  @spec run(String.t(), pos_integer()) :: :ok | {:error, term()}
  def run(name, count) when is_binary(name) and is_integer(count) and count > 0 do
    case WordleBot.Guess.register(name) do
      {:ok, id, cookie} ->
        play_and_report(id, cookie, count)

      {:error, reason} ->
        {:error, reason}
    end
  end

  def run(_, _), do: {:error, :invalid_input}

  defp play_and_report(id, cookie, count) do
    {results, errors} = WordleBot.Game.play_games(id, cookie, count)

    report = WordleBot.Stats.generate_report(results)

    display_report(report, errors)

    :ok
  end

  defp display_report(report, errors) do
    IO.puts("\n========== WORDLE BOT STATISTICS ==========")

    IO.puts("\n--- Overall Performance ---")
    IO.puts("Total games: #{report.total_games}")
    IO.puts("Wins: #{report.wins}")
    IO.puts("Losses: #{report.losses}")
    IO.puts("Win rate: #{Float.round(report.win_rate, 2)}%")
    IO.puts("Average guesses: #{Float.round(report.average_guesses, 2)}")
    IO.puts("Average winning guesses: #{Float.round(report.average_winning_guesses, 2)}")
    IO.puts("Median guesses: #{report.median_guesses}")

    IO.puts("\n--- Guess Distribution ---")

    Enum.each(report.guess_distribution, fn {guesses, count} ->
      IO.puts("#{guesses} guesses: #{count} games")
    end)

    IO.puts("\n--- Winning Guess Distribution ---")

    Enum.each(report.win_guess_distribution, fn {guesses, count} ->
      IO.puts("#{guesses} guesses: #{count} wins")
    end)

    IO.puts("\n--- Best and Worst Games ---")

    case report.best_game do
      nil ->
        IO.puts("Best game: No wins yet")

      best ->
        IO.puts("Best game: Game #{best.game_number} (#{best.guesses_used} guesses)")
    end

    case report.worst_game do
      nil ->
        IO.puts("Worst game: No games completed")

      worst ->
        IO.puts("Worst game: Game #{worst.game_number} (#{worst.guesses_used} guesses)")
    end

    IO.puts("\n--- Streak Statistics ---")
    IO.puts("Longest win streak: #{report.longest_win_streak}")
    IO.puts("Longest loss streak: #{report.longest_loss_streak}")

    case report.current_streak do
      nil ->
        IO.puts("Current streak: None")

      streak ->
        IO.puts("Current streak: #{streak.count} #{streak.status} games")
    end

    IO.puts("\n--- Performance Trend ---")

    Enum.each(report.performance_trend, fn game ->
      IO.puts(
        "Game #{game.game_number}: #{game.result}, " <>
          "#{game.guesses_used} guesses, " <>
          "cumulative win rate: #{Float.round(game.cumulative_win_rate, 2)}%"
      )
    end)

    IO.puts("\n--- Errors ---")
    IO.puts("Total errors: #{length(errors)}")
    IO.inspect(errors, label: "Error details")

    IO.puts("\n==========================================")
  end

  @doc """
  Returns the default greeting.
  """
  @spec hello() :: :world
  def hello do
    :world
  end
end
