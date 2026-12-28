defmodule WordleBot.Stats do
  @moduledoc """
  Calculates detailed statistics for completed Wordle games.
  """

  @type game_result :: %{
          required(:status) => :won | :lost,
          required(:guesses_used) => non_neg_integer()
        }

  @doc "Counts won games."
  def calculate_wins(results) do
    Enum.count(results, fn game -> game.status == :won end)
  end

  @doc "Counts lost games."
  def calculate_losses(results) do
    Enum.count(results, fn game -> game.status == :lost end)
  end

  @doc "Calculates win percentage."
  def calculate_win_rate(results) do
    total = length(results)

    if total == 0 do
      0.0
    else
      calculate_wins(results) / total * 100
    end
  end

  @doc "Calculates average guesses across all games."
  def calculate_average_guesses(results) do
    average(results)
  end

  @doc "Calculates average guesses for won games only."
  def calculate_average_winning_guesses(results) do
    results
    |> Enum.filter(fn game -> game.status == :won end)
    |> average()
  end

  defp average([]), do: 0.0

  defp average(results) do
    total =
      Enum.reduce(results, 0, fn game, sum ->
        sum + game.guesses_used
      end)

    total / length(results)
  end

  @doc "Calculates median guesses."
  def calculate_median_guesses(results) do
    values =
      results
      |> Enum.map(& &1.guesses_used)
      |> Enum.sort()

    case values do
      [] ->
        0.0

      _ ->
        middle = div(length(values), 2)

        if rem(length(values), 2) == 1 do
          Enum.at(values, middle) * 1.0
        else
          (Enum.at(values, middle - 1) + Enum.at(values, middle)) / 2
        end
    end
  end

  @doc "Counts games by number of guesses, including losses."
  def guess_distribution(results) do
    distribution = Map.new(1..6, fn n -> {n, 0} end)

    Enum.reduce(results, distribution, fn game, acc ->
      guesses = game.guesses_used

      if guesses in 1..6 do
        Map.update!(acc, guesses, &(&1 + 1))
      else
        acc
      end
    end)
  end

  @doc "Counts won games by number of guesses."
  def win_guess_distribution(results) do
    results
    |> Enum.filter(fn game -> game.status == :won end)
    |> guess_distribution()
  end

  @doc "Finds the game with the fewest guesses among wins."
  def best_game(results) do
    results
    |> Enum.with_index(1)
    |> Enum.filter(fn {game, _number} -> game.status == :won end)
    |> find_extreme(:min)
  end

  @doc "Finds the game with the most guesses."
  def worst_game(results) do
    results
    |> Enum.with_index(1)
    |> find_extreme(:max)
  end

  defp find_extreme([], _direction), do: nil

  defp find_extreme(games, direction) do
    finder =
      if direction == :min do
        &Enum.min_by/2
      else
        &Enum.max_by/2
      end

    {game, number} = finder.(games, fn {result, _} -> result.guesses_used end)

    %{
      game_number: number,
      status: game.status,
      guesses_used: game.guesses_used
    }
  end

  @doc "Calculates current and longest win/loss streaks."
  def streak_statistics(results) do
    initial = %{
      current_status: nil,
      current_count: 0,
      longest_win_streak: 0,
      longest_loss_streak: 0
    }

    final =
      Enum.reduce(results, initial, fn game, acc ->
        count =
          if game.status == acc.current_status do
            acc.current_count + 1
          else
            1
          end

        %{
          current_status: game.status,
          current_count: count,
          longest_win_streak:
            if(game.status == :won,
              do: max(acc.longest_win_streak, count),
              else: acc.longest_win_streak
            ),
          longest_loss_streak:
            if(game.status == :lost,
              do: max(acc.longest_loss_streak, count),
              else: acc.longest_loss_streak
            )
        }
      end)

    current_streak =
      if final.current_status == nil do
        nil
      else
        %{status: final.current_status, count: final.current_count}
      end

    %{
      current_streak: current_streak,
      longest_win_streak: final.longest_win_streak,
      longest_loss_streak: final.longest_loss_streak
    }
  end

  @doc "Tracks cumulative performance after each game."
  def performance_trend(results) do
    results
    |> Enum.with_index(1)
    |> Enum.map_reduce(0, fn {game, number}, wins ->
      new_wins = if game.status == :won, do: wins + 1, else: wins

      trend = %{
        game_number: number,
        result: game.status,
        guesses_used: game.guesses_used,
        cumulative_win_rate: new_wins / number * 100
      }

      {trend, new_wins}
    end)
    |> elem(0)
  end

  @doc "Generates a complete statistics report."
  def generate_report(results) do
    streaks = streak_statistics(results)

    %{
      total_games: length(results),
      wins: calculate_wins(results),
      losses: calculate_losses(results),
      win_rate: calculate_win_rate(results),
      average_guesses: calculate_average_guesses(results),
      average_winning_guesses: calculate_average_winning_guesses(results),
      median_guesses: calculate_median_guesses(results),
      guess_distribution: guess_distribution(results),
      win_guess_distribution: win_guess_distribution(results),
      best_game: best_game(results),
      worst_game: worst_game(results),
      current_streak: streaks.current_streak,
      longest_win_streak: streaks.longest_win_streak,
      longest_loss_streak: streaks.longest_loss_streak,
      performance_trend: performance_trend(results)
    }
  end

  @doc "Runs basic self-tests."
  def run_tests do
    results = [
      %{status: :won, guesses_used: 3},
      %{status: :won, guesses_used: 4},
      %{status: :lost, guesses_used: 6},
      %{status: :won, guesses_used: 2}
    ]

    IO.puts("Wins: #{calculate_wins(results)}")
    IO.puts("Losses: #{calculate_losses(results)}")
    IO.puts("Win rate: #{calculate_win_rate(results)}%")
    IO.puts("Average guesses: #{calculate_average_guesses(results)}")
    IO.puts("Median guesses: #{calculate_median_guesses(results)}")

    :ok
  end
end
