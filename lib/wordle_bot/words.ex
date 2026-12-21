
defmodule WordleBot.Words do
  @moduledoc """
  Loads and validates the five-letter word list used by the bot.
  """

  @type word :: String.t()

  @word_pattern ~r/^[a-z]{5}$/
  @words_path "data/words.txt"

  @doc """
  Returns true when the given text is exactly five lowercase letters.
  """
  @spec valid_word?(String.t()) :: boolean()
  def valid_word?(text) do
    Regex.match?(@word_pattern, text)
  end

  @doc """
  Keeps only the valid five-letter words from the given list.
  """
  @spec keep_valid([String.t()]) :: [word()]
  def keep_valid(words) do
    Enum.filter(words, &valid_word?/1)
  end

  @doc """
  Reads the word list file and returns its valid five-letter words.
  """
  @spec load_words() :: [word()]
  def load_words do
    @words_path
    |> File.read!()
    |> String.split(~r/\R/, trim: true)
    |> keep_valid()
  end

  @doc """
  Runs self-contained tests for word validation.
  """
  @spec run_tests() :: :ok
  def run_tests do
    report("valid_word? accepts a five-letter word", valid_word?("apple") == true)
    report("valid_word? rejects a short word", valid_word?("cat") == false)
    report("valid_word? rejects a long word", valid_word?("bananas") == false)
    report("valid_word? rejects uppercase letters", valid_word?("Apple") == false)
    report("valid_word? rejects digits", valid_word?("appl3") == false)

    report(
      "keep_valid removes invalid words",
      keep_valid(["apple", "cat", "grape", "bananas"]) == ["apple", "grape"]
    )

    :ok
  end

  defp report(label, passed) do
    if passed do
      IO.puts("PASS: " <> label)
    else
      IO.puts("FAIL: " <> label)
    end
  end
end
