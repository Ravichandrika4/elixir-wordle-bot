defmodule WordleBotStatsTest do
  use ExUnit.Case

  alias WordleBot.Stats

  @results [
    %{status: :won, guesses_used: 3},
    %{status: :won, guesses_used: 4},
    %{status: :lost, guesses_used: 6},
    %{status: :won, guesses_used: 2}
  ]

  test "calculates total wins and losses" do
    assert Stats.calculate_wins(@results) == 3
    assert Stats.calculate_losses(@results) == 1
  end

  test "calculates win rate" do
    assert Stats.calculate_win_rate(@results) == 75.0
  end

  test "calculates average guesses" do
    assert Stats.calculate_average_guesses(@results) == 3.75
  end

  test "calculates average winning guesses" do
    assert Stats.calculate_average_winning_guesses(@results) == 3.0
  end

  test "calculates median guesses" do
    assert Stats.calculate_median_guesses(@results) == 3.5
  end

  test "calculates guess distribution" do
    assert Stats.guess_distribution(@results) == %{
             1 => 0,
             2 => 1,
             3 => 1,
             4 => 1,
             5 => 0,
             6 => 1
           }
  end

  test "calculates winning guess distribution" do
    assert Stats.win_guess_distribution(@results) == %{
             1 => 0,
             2 => 1,
             3 => 1,
             4 => 1,
             5 => 0,
             6 => 0
           }
  end

  test "identifies best and worst games" do
    assert Stats.best_game(@results) == %{
             game_number: 4,
             status: :won,
             guesses_used: 2
           }

    assert Stats.worst_game(@results) == %{
             game_number: 3,
             status: :lost,
             guesses_used: 6
           }
  end

  test "calculates streak statistics" do
    assert Stats.streak_statistics(@results) == %{
             current_streak: %{status: :won, count: 1},
             longest_win_streak: 2,
             longest_loss_streak: 1
           }
  end

  test "calculates performance trend" do
    trend = Stats.performance_trend(@results)

    assert length(trend) == 4
    assert List.last(trend).cumulative_win_rate == 75.0
  end

  test "handles empty results" do
    report = Stats.generate_report([])

    assert report.total_games == 0
    assert report.wins == 0
    assert report.losses == 0
    assert report.win_rate == 0.0
    assert report.average_guesses == 0.0
    assert report.average_winning_guesses == 0.0
    assert report.median_guesses == 0.0
    assert report.best_game == nil
    assert report.worst_game == nil
    assert report.current_streak == nil
  end
end
