defmodule WordleBot.Game do
  @moduledoc """
  Handles Wordle game execution.
  """

  @doc """
  Checks whether a game is won, lost, or should continue.
  """
  @spec check_game_status(String.t(), non_neg_integer()) ::
          :won | :lost | :continue | {:error, :invalid_input}
  def check_game_status(feedback, guesses_used)
      when is_binary(feedback) and is_integer(guesses_used) and guesses_used >= 0 do
    if Regex.match?(~r/\A[RGY]{5}\z/, feedback) do
      cond do
        feedback == "GGGGG" -> :won
        guesses_used >= 6 -> :lost
        true -> :continue
      end
    else
      {:error, :invalid_input}
    end
  end

  def check_game_status(_, _), do: {:error, :invalid_input}

  @doc """
  Filters candidates using the feedback received for a guess.
  """
  @spec process_feedback([String.t()], String.t(), String.t()) ::
          [String.t()] | {:error, :invalid_input}
  def process_feedback(candidates, guess, feedback)
      when is_list(candidates) and is_binary(guess) and is_binary(feedback) do
    valid_candidates =
      Enum.all?(candidates, fn word ->
        WordleBot.Words.valid_word?(word)
      end)

    valid_guess = WordleBot.Guess.validate_guess(guess) == :ok
    valid_feedback = Regex.match?(~r/\A[RGY]{5}\z/, feedback)

    if valid_candidates and valid_guess and valid_feedback do
      WordleBot.Solver.filter_candidates(candidates, guess, feedback)
    else
      {:error, :invalid_input}
    end
  end

  def process_feedback(_, _, _), do: {:error, :invalid_input}

  @doc """
  Builds the result of a completed game.
  """
  @spec build_game_result(:won | :lost, [String.t()]) ::
          map() | {:error, :invalid_input}
  def build_game_result(status, guesses)
      when status in [:won, :lost] and is_list(guesses) do
    valid_guesses =
      Enum.all?(guesses, fn guess ->
        WordleBot.Guess.validate_guess(guess) == :ok
      end)

    if valid_guesses and length(guesses) <= 6 do
      %{
        status: status,
        guesses_used: length(guesses),
        guesses: guesses
      }
    else
      {:error, :invalid_input}
    end
  end

  def build_game_result(_, _), do: {:error, :invalid_input}

  @doc """
  Plays one complete Wordle game.
  """
  @spec play_game(String.t(), String.t()) :: map() | {:error, term()}
  def play_game(id, cookie) when is_binary(id) and is_binary(cookie) do
    case play_game_session(id, cookie) do
      {:ok, result, _updated_cookie} -> result
      {:error, reason} -> {:error, reason}
    end
  end

  def play_game(_, _), do: {:error, :invalid_input}

  @doc """
  Plays multiple games and collects results and errors.
  """
  @spec play_games(String.t(), String.t(), pos_integer()) ::
          {[map()], [term()]} | {:error, :invalid_input}
  def play_games(id, cookie, count)
      when is_binary(id) and is_binary(cookie) and is_integer(count) and count > 0 do
    {results, errors, _final_cookie} =
      Enum.reduce(1..count, {[], [], cookie}, fn _, {results, errors, current_cookie} ->
        case play_game_session(id, current_cookie) do
          {:ok, result, updated_cookie} ->
            {results ++ [result], errors, updated_cookie}

          {:error, reason} ->
            {results, errors ++ [reason], current_cookie}
        end
      end)

    {results, errors}
  end

  def play_games(_, _, _), do: {:error, :invalid_input}

  @doc false
  @spec play_turn(String.t(), String.t(), [String.t()], [String.t()]) ::
          {:ok, map(), String.t()} | {:error, term()}

  defp play_turn(_id, cookie, _candidates, guesses)
       when length(guesses) >= 6 do
    {:ok, build_game_result(:lost, guesses), cookie}
  end

  defp play_turn(_id, cookie, _candidates, guesses)
       when length(guesses) >= 6 do
    {:ok, build_game_result(:lost, guesses), cookie}
  end

  defp play_turn(id, cookie, candidates, guesses) do
    case WordleBot.Solver.select_guess(candidates) do
      guess when is_binary(guess) ->
        case WordleBot.Guess.send_guess(id, guess, cookie) do
          {:ok, feedback, updated_cookie} ->
            updated_guesses = guesses ++ [guess]
            status = check_game_status(feedback, length(updated_guesses))

            case status do
              :won ->
                {:ok, build_game_result(:won, updated_guesses), updated_cookie}

              :lost ->
                {:ok, build_game_result(:lost, updated_guesses), updated_cookie}

              :continue ->
                case process_feedback(candidates, guess, feedback) do
                  updated_candidates when is_list(updated_candidates) ->
                    if updated_candidates == [] do
                      {:error, :no_candidates}
                    else
                      play_turn(id, updated_cookie, updated_candidates, updated_guesses)
                    end

                  error ->
                    error
                end

              error ->
                error
            end

          {:error, reason} ->
            {:error, reason}
        end

      _ ->
        {:error, :no_candidates}
    end
  end

  defp play_game_session(id, cookie) do
    with {:ok, _message, updated_cookie} <-
           WordleBot.Guess.create_game(id, cookie),
         words when is_list(words) and words != [] <- WordleBot.Words.load_words() do
      play_turn(id, updated_cookie, words, [])
    else
      [] ->
        {:error, :no_words}

      {:error, reason} ->
        {:error, reason}

      _ ->
        {:error, :invalid_word_list}
    end
  end

  @doc """
  Runs self-contained tests for game status, filtering, and results.
  """
  @spec run_tests() :: :ok
  def run_tests do
    tests = [
      {"winning feedback", check_game_status("GGGGG", 4) == :won},
      {"game continues", check_game_status("GYRRY", 3) == :continue},
      {"game lost", check_game_status("RRRRR", 6) == :lost},
      {"invalid feedback", check_game_status("ABCDE", 2) == {:error, :invalid_input}},
      {"filter candidates", process_feedback(["apple", "apply"], "apple", "GGGGR") == ["apply"]},
      {"invalid guess", process_feedback(["crane"], "abc", "GGGGG") == {:error, :invalid_input}},
      {"invalid feedback format",
       process_feedback(["crane"], "slate", "ABCDE") == {:error, :invalid_input}},
      {"invalid candidates",
       process_feedback(["abc"], "slate", "GGGGG") == {:error, :invalid_input}},
      {"build winning result",
       build_game_result(:won, ["crane", "slate"]) ==
         %{status: :won, guesses_used: 2, guesses: ["crane", "slate"]}},
      {"reject invalid result",
       build_game_result(:unknown, ["crane"]) == {:error, :invalid_input}},
      {"reject invalid game count", play_games("id", "cookie", 0) == {:error, :invalid_input}}
    ]

    passed = Enum.count(tests, fn {_name, result} -> result == true end)

    Enum.each(tests, fn {name, result} ->
      IO.puts("#{name}: #{if result, do: "PASSED", else: "FAILED"}")
    end)

    IO.puts("Passed: #{passed}")
    IO.puts("Failed: #{length(tests) - passed}")

    :ok
  end
end
