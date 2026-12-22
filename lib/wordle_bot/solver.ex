defmodule WordleBot.Solver do
  @moduledoc """
  Generates API-compatible Wordle feedback and filters possible answer words.
  """

  @type word :: String.t()
  @type feedback :: String.t()

  @doc """
  Generates feedback using the API's observed letter-matching rules.
  """
  @spec generate_feedback(word(), word()) :: feedback()
  def generate_feedback(answer, guess) do
    answer_chars = String.to_charlist(answer)
    guess_chars = String.to_charlist(guess)
    answer_letters = MapSet.new(answer_chars)

    Enum.zip(answer_chars, guess_chars)
    |> Enum.map(fn {answer_char, guess_char} ->
      cond do
        answer_char == guess_char ->
          ?G

        MapSet.member?(answer_letters, guess_char) ->
          ?Y

        true ->
          ?R
      end
    end)
    |> List.to_string()
  end

  @doc """
  Keeps candidates that produce the given feedback.
  """
  @spec filter_candidates([word()], word(), feedback()) :: [word()]
  def filter_candidates(candidates, guess, feedback) do
    Enum.filter(candidates, fn candidate ->
      generate_feedback(candidate, guess) == feedback
    end)
  end

  @doc """
  Returns the first remaining candidate as the next guess.
  """
  @spec select_guess([word()]) :: word() | nil
  def select_guess(candidates) do
    List.first(candidates)
  end

  @doc """
  Runs self-contained tests and reports their results.
  """
  @spec run_tests() :: :ok
  def run_tests do
    report(
      "exact guess gives all green",
      generate_feedback("apple", "apple") == "GGGGG"
    )

    report(
      "unknown last letter gives red",
      generate_feedback("apple", "apply") == "GGGGR"
    )

    report(
      "letter present elsewhere gives yellow",
      generate_feedback("steam", "stone") == "GGRRY"
    )

    report(
      "repeated answer letters",
      generate_feedback("speed", "erase") == "YRRYY"
    )

    report(
      "extra repeated guess letters follow API rules",
      generate_feedback("apple", "level") == "YYRYY"
    )

    report(
      "haunt and taunt match API feedback",
      generate_feedback("haunt", "taunt") == "YGGGG"
    )

    report(
      "filter keeps matching candidates",
      filter_candidates(["apply", "ample", "apple"], "apple", "GGGGR") == ["apply"]
    )

    report(
      "filter handles repeated letters",
      filter_candidates(["speed", "erase", "spree"], "erase", "YRRYY") == ["speed"]
    )

    report(
      "selects the first candidate",
      select_guess(["apple", "apply", "ample"]) == "apple"
    )

    report(
      "returns nil when no candidates remain",
      select_guess([]) == nil
    )

    :ok
  end

  defp report(label, passed) do
    IO.puts("#{if passed, do: "PASS", else: "FAIL"}: #{label}")
  end
end
