defmodule WordleBot.Words do
  @moduledoc """
  Loads and validates the five-letter word list used by the bot.
  """

  @type word :: String.t()

  @word_pattern ~r/^[a-z]{5}$/
  @words_path "data/words.txt"

  def valid_word?(text) when is_binary(text) do
    Regex.match?(@word_pattern, text) and
      text in load_words()
  end

  def valid_word?(_text), do: false

  def keep_valid(words) do
    Enum.filter(words, &Regex.match?(@word_pattern, &1))
  end

  def load_words do
    @words_path
    |> File.read!()
    |> String.split(~r/\R/, trim: true)
    |> keep_valid()
    |> Enum.uniq()
  end

  def random_word do
    load_words()
    |> Enum.random()
  end
end
