
defmodule WordleBot.Solver do
  @moduledoc """
  Generates Wordle feedback and filters possible answer words.
  """

  @type word :: String.t()
  @type feedback :: String.t()

  @doc """
  Generates R, Y, G feedback for a guess against an answer.
  """
  @spec generate_feedback(word(), word()) :: feedback()
  def generate_feedback(answer, guess) do
    answer_chars = String.to_charlist(answer)
    guess_chars = String.to_charlist(guess)

    green_flags = green_flags(answer_chars, guess_chars)
    remaining = remaining_letters(answer_chars, green_flags)

    {marks, _remaining} =
      guess_chars
      |> Enum.with_index()
      |> Enum.map_reduce(remaining, fn {char, index}, acc ->
        next_mark(char, index, green_flags, acc)
      end)

    List.to_string(marks)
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
    report("exact guess gives all green", generate_feedback("apple", "apple") == "GGGGG")
    report("unknown last letter gives red", generate_feedback("apple", "apply") == "GGGGR")

    report(
      "letter present elsewhere gives yellow",
      generate_feedback("steam", "stone") == "GGRRY"
    )

    report(
      "repeated answer letters allow repeated yellows",
      generate_feedback("speed", "erase") == "YRRYY"
    )

    report(
      "extra repeated guess letter gives red",
      generate_feedback("apple", "level") == "YYRRR"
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

  defp green_flags(answer_chars, guess_chars) do
    Enum.zip(answer_chars, guess_chars)
    |> Enum.map(fn {answer_char, guess_char} -> answer_char == guess_char end)
  end

  defp remaining_letters(answer_chars, green_flags) do
    answer_chars
    |> Enum.zip(green_flags)
    |> Enum.reject(fn {_char, green} -> green end)
    |> Enum.map(fn {char, _green} -> char end)
    |> Enum.frequencies()
  end

  defp next_mark(char, index, green_flags, remaining) do
    cond do
      Enum.at(green_flags, index) ->
        {?G, remaining}

      Map.get(remaining, char, 0) > 0 ->
        {?Y, Map.update!(remaining, char, &(&1 - 1))}

      true ->
        {?R, remaining}
    end
  end

  defp report(label, passed) do
    IO.puts("#{if passed, do: "PASS", else: "FAIL"}: #{label}")
  end
end
