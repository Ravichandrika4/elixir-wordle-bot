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
    IO.puts("\nWordle Bot Statistics")
    IO.puts("---------------------")
    IO.puts("Total games: #{report.total_games}")
    IO.puts("Wins: #{report.wins}")
    IO.puts("Losses: #{report.losses}")
    IO.puts("Win rate: #{report.win_rate}%")
    IO.puts("Average guesses: #{report.average_guesses}")
    IO.puts("Errors: #{length(errors)}")
    IO.inspect(errors, label: "Error details")
  end

  @doc """
  Returns the default greeting.
  """
  @spec hello() :: :world
  def hello do
    :world
  end
end
