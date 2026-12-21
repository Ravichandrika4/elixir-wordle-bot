
defmodule WordleBot.TestHTTPClient do
  @moduledoc false

  # Fake HTTP client. No real API request is made.
  def request(:post, {url, _headers, _content_type, _body},
              _http_options, _options) do
    case Process.get(:wordle_test_response) do
      nil ->
        default_response(List.to_string(url))

      response ->
        response
    end
  end

  defp default_response(url) do
    headers = [{'set-cookie', 'session=test-cookie; Path=/'}]

    cond do
      String.contains?(url, "/game/register") ->
        json_response(201, headers, %{"id" => "test-game-id"})

      String.contains?(url, "/game/create") ->
        json_response(200, headers, %{
          "created" => true,
          "message" => "Game created"
        })

      String.contains?(url, "/game/guess") ->
        json_response(200, headers, %{
          "feedback" => "YRRRR",
          "message" => "5 guesses left"
        })

      true ->
        {:error, :unexpected_test_url}
    end
  end

  defp json_response(status, headers, data) do
    {:ok,
     {{'HTTP/1.1', status, 'Test Response'},
      headers, Jason.encode!(data)}}
  end
end

defmodule WordleBotTest do
  use ExUnit.Case, async: false

  doctest WordleBot

  alias WordleBot.Guess

  setup do
    previous_client = Application.get_env(:wordle_bot, :http_client)

    Application.put_env(
      :wordle_bot,
      :http_client,
      WordleBot.TestHTTPClient
    )

    Process.delete(:wordle_test_response)

    on_exit(fn ->
      if previous_client do
        Application.put_env(
          :wordle_bot,
          :http_client,
          previous_client
        )
      else
        Application.delete_env(:wordle_bot, :http_client)
      end
    end)

    :ok
  end

  test "greets the world" do
    assert WordleBot.hello() == :world
  end

  # Guess validation tests

  test "accepts a valid five-letter word" do
    assert Guess.validate_guess("apple") == :ok
  end

  test "accepts uppercase letters" do
    assert Guess.validate_guess("APPLE") == :ok
  end

  test "rejects a short word" do
    assert Guess.validate_guess("cat") == {:error, :invalid_guess}
  end

  test "rejects a long word" do
    assert Guess.validate_guess("apples") == {:error, :invalid_guess}
  end

  test "rejects numbers and special characters" do
    assert Guess.validate_guess("app12") == {:error, :invalid_guess}
    assert Guess.validate_guess("app@e") == {:error, :invalid_guess}
  end

  test "rejects non-string input" do
    assert Guess.validate_guess(12345) == {:error, :invalid_guess}
  end

  # Registration tests

  test "registers a bot successfully" do
    assert {:ok, "test-game-id", "session=test-cookie"} =
             Guess.register("TestBot")
  end

  test "rejects an empty registration name" do
    assert Guess.register("") == {:error, :invalid_name}
  end

  test "rejects a non-string registration name" do
    assert Guess.register(12345) == {:error, :invalid_name}
  end

  # Game creation tests

  test "creates a game successfully" do
    assert {:ok, "Game created", "session=test-cookie"} =
             Guess.create_game(
               "test-game-id",
               "session=test-cookie"
             )
  end

  test "handles an API error during game creation" do
    Process.put(
      :wordle_test_response,
      {:ok,
       {{'HTTP/1.1', 400, 'Bad Request'}, [],
        Jason.encode!(%{"message" => "Invalid game"})}}
    )

    assert {:error, {:http_error, 400, _body}} =
             Guess.create_game("bad-id", "session=test-cookie")
  end

  # Guess submission tests

  test "submits a guess successfully" do
    assert {:ok, "YRRRR", "session=test-cookie"} =
             Guess.send_guess(
               "test-game-id",
               "apple",
               "session=test-cookie"
             )
  end

  test "does not send an invalid guess" do
    assert Guess.send_guess(
             "test-game-id",
             "cat",
             "session=test-cookie"
           ) == {:error, :invalid_guess}
  end

  test "handles an HTTP client error" do
    Process.put(:wordle_test_response, {:error, :timeout})

    assert {:error, {:http_client_error, :timeout}} =
             Guess.register("TestBot")
  end

  test "handles an invalid JSON response" do
    Process.put(
      :wordle_test_response,
      {:ok, {{'HTTP/1.1', 200, 'OK'}, [], "not valid JSON"}}
    )

    assert {:error, :invalid_response} =
             Guess.register("TestBot")
  end

  # Complete registration -> game -> guess workflow.

  test "completes the full Wordle API workflow" do
    assert {:ok, game_id, cookie} =
             Guess.register("WorkflowBot")

    assert {:ok, _message, updated_cookie} =
             Guess.create_game(game_id, cookie)

    assert {:ok, feedback, _final_cookie} =
             Guess.send_guess(
               game_id,
               "apple",
               updated_cookie
             )

    assert feedback == "YRRRR"
  end
end