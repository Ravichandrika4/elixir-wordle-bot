defmodule WordleBot.Stats do
  @moduledoc """
  Calculates statistics for completed Wordle games.
  """

  @type game_result :: %{
          required(:status) => :won | :lost,
          required(:guesses_used) => non_neg_integer()
        }

  @doc """
  Counts the number of won games.
  """
  @spec calculate_wins([game_result()]) :: non_neg_integer()
  def calculate_wins(results) do
    Enum.count(results, fn game -> game.status == :won end)
  end

  @doc """
  Counts the number of lost games.
  """
  @spec calculate_losses([game_result()]) :: non_neg_integer()
  def calculate_losses(results) do
    Enum.count(results, fn game -> game.status == :lost end)
  end

  @doc """
  Calculates the win percentage.
  """
  @spec calculate_win_rate([game_result()]) :: float()
  def calculate_win_rate(results) do
    total = length(results)

    if total == 0 do
      0.0
    else
      calculate_wins(results) / total * 100
    end
  end

  @doc """
  Calculates the average number of guesses per game.
  """
  @spec calculate_average_guesses([game_result()]) :: float()
  def calculate_average_guesses(results) do
    total = length(results)

    if total == 0 do
      0.0
    else
      total_guesses =
        Enum.reduce(results, 0, fn game, sum ->
          sum + game.guesses_used
        end)

      total_guesses / total
    end
  end

  @doc """
  Generates a report containing all game statistics.
  """
  @spec generate_report([game_result()]) :: map()
  def generate_report(results) do
    %{
      total_games: length(results),
      wins: calculate_wins(results),
      losses: calculate_losses(results),
      win_rate: calculate_win_rate(results),
      average_guesses: calculate_average_guesses(results)
    }
  end

  @doc """
  Runs self-contained tests for statistics calculations.
  """
  @spec run_tests() :: :ok
  def run_tests do
    results = [
      %{status: :won, guesses_used: 3},
      %{status: :won, guesses_used: 4},
      %{status: :lost, guesses_used: 6},
      %{status: :won, guesses_used: 2}
    ]

    report("counts wins", calculate_wins(results) == 3)
    report("counts losses", calculate_losses(results) == 1)
    report("calculates win rate", calculate_win_rate(results) == 75.0)
    report("calculates average guesses", calculate_average_guesses(results) == 3.75)

    report(
      "handles empty results",
      generate_report([]) == %{
        total_games: 0,
        wins: 0,
        losses: 0,
        win_rate: 0.0,
        average_guesses: 0.0
      }
    )

    :ok
  end

  defp report(label, passed) do
    IO.puts("#{if passed, do: "PASS", else: "FAIL"}: #{label}")
  end
end
