
defmodule WordleBot.Guess do

  @url 'https://wordle-api.we4shakthi.in/game/guess'

  def validate_guess(guess) when is_binary(guess) do
    if Regex.match?(~r/^[a-zA-Z]{5}$/, guess) do
      :ok
    else
      {:error, :invalid_guess}
    end
  end

  def validate_guess(_), do: {:error, :invalid_guess}

  def send_guess(game_id, guess, cookie) do
    with :ok <- validate_guess(guess) do

      body = Jason.encode!(%{
        id: game_id,
        guess: String.downcase(guess)
      })

      headers = [
        {'content-type', 'application/json'},
        {'cookie', String.to_charlist(cookie)}
      ]

      case :httpc.request(
        :post,
        {@url, headers, 'application/json', body},
        [],
        [body_format: :binary]
      ) do

        {:ok, {{_, 200, _}, response_headers, response_body}} ->
          new_cookie = get_cookie(response_headers, cookie)

          case Jason.decode(response_body) do
            {:ok, %{"feedback" => feedback}} when is_binary(feedback) ->
              {:ok, feedback, new_cookie}

            {:ok, %{"message" => message}} ->
              {:error, {:api_error, message}}

            _ ->
              {:error, :invalid_response}
          end

        {:ok, {{_, status, _}, _, response_body}} ->
          {:error, {:http_error, status, response_body}}

        {:error, reason} ->
          {:error, reason}
      end
    end
  end

  defp get_cookie(headers, old_cookie) do
    Enum.find_value(headers, old_cookie, fn {name, value} ->
      if String.downcase(to_string(name)) == "set-cookie" do
        value
        |> to_string()
        |> String.split(";", parts: 2)
        |> hd()
      else
        nil
      end
    end)
  end

end
