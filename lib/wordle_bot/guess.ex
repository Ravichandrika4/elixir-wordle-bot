defmodule WordleBot.Guess do
  @moduledoc """
  Handles registration, game creation and guess submission
  for the Wordle API.
  """

  @base_url "https://wordle-api.we4shakthi.in"
  @ca_certs :public_key.cacerts_get()

  @type cookie :: String.t()
  @type api_error ::
          {:http_error, integer(), term()}
          | {:api_error, String.t()}
          | {:http_client_error, term()}
          | {:http_client_exception, String.t()}
          | {:http_client_failure, atom(), term()}
          | {:unexpected_http_response, term()}
          | :invalid_response
          | :invalid_name
          | :invalid_input
          | term()

  @doc """
  Registers a bot with the Wordle server.
  """
  @spec register(term()) ::
          {:ok, String.t(), cookie()} | {:error, api_error()}
  def register(name) when is_binary(name) and byte_size(name) > 0 do
    payload = %{
      mode: "wordle",
      name: name
    }

    case post_json("/game/register", payload, nil) do
      {:ok, status, headers, body} when status in 200..299 ->
        with {:ok, %{"id" => game_id}} <- Jason.decode(body),
             true <- is_binary(game_id),
             cookie when is_binary(cookie) <- get_cookie(headers, nil) do
          {:ok, game_id, cookie}
        else
          _ -> {:error, :invalid_response}
        end

      {:ok, status, _, body} ->
        {:error, {:http_error, status, body}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  def register(_name), do: {:error, :invalid_name}

  @doc """
  Creates a new Wordle game using the registered game ID
  and session cookie.
  """
  @spec create_game(String.t(), cookie()) ::
          {:ok, String.t(), cookie()} | {:error, api_error()}
  def create_game(game_id, cookie)
      when is_binary(game_id) and is_binary(cookie) do
    payload = %{
      id: game_id,
      overwrite: true
    }

    case post_json("/game/create", payload, cookie) do
      {:ok, status, headers, body} when status in 200..299 ->
        IO.inspect(body, label: "WORDLE API RESPONSE")

        case Jason.decode(body) do
          {:ok, %{"created" => true, "message" => message}}
          when is_binary(message) ->
            {:ok, message, get_cookie(headers, cookie)}

          {:ok, %{"message" => message}} when is_binary(message) ->
            {:error, {:api_error, message}}

          _ ->
            {:error, :invalid_response}
        end

      {:ok, status, _, body} ->
        {:error, {:http_error, status, body}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  def create_game(_, _), do: {:error, :invalid_input}

  @doc """
  Checks whether a guess contains exactly five English letters.
  """
  @spec validate_guess(term()) :: :ok | {:error, :invalid_guess}
  def validate_guess(guess) when is_binary(guess) do
    if Regex.match?(~r/^[a-zA-Z]{5}$/, guess) do
      :ok
    else
      {:error, :invalid_guess}
    end
  end

  def validate_guess(_), do: {:error, :invalid_guess}

  @doc """
  Sends a five-letter guess to the Wordle server.
  """
  @spec send_guess(String.t(), String.t(), cookie()) ::
          {:ok, String.t(), cookie()} | {:error, api_error()}
  def send_guess(game_id, guess, cookie)
      when is_binary(game_id) and is_binary(cookie) do
    with :ok <- validate_guess(guess) do
      payload = %{
        id: game_id,
        guess: String.downcase(guess)
      }

      case post_json("/game/guess", payload, cookie) do
        {:ok, status, headers, body} when status in 200..299 ->
          IO.inspect(body, label: "WORDLE API RESPONSE")

          case Jason.decode(body) do
            {:ok, %{"feedback" => feedback}}
            when is_binary(feedback) ->
              {:ok, feedback, get_cookie(headers, cookie)}

            {:ok, %{"message" => message}} when is_binary(message) ->
              {:error, {:api_error, message}}

            _ ->
              {:error, :invalid_response}
          end

        {:ok, 422, headers, body} ->
          case Jason.decode(body) do
            {:ok, %{"feedback" => feedback, "message" => message}}
            when is_binary(feedback) and is_binary(message) ->
              if Regex.match?(~r/\A[RGY]{5}\z/, feedback) and
                   String.contains?(message, "exceeded") do
                {:ok, feedback, get_cookie(headers, cookie)}
              else
                {:error, {:api_error, message}}
              end

            _ ->
              {:error, {:http_error, 422, body}}
          end

        {:ok, status, _, body} ->
          {:error, {:http_error, status, body}}

        {:error, reason} ->
          {:error, reason}
      end
    end
  end

  def send_guess(_, _, _), do: {:error, :invalid_input}

  defp post_json(path, payload, cookie) do
    url = String.to_charlist(@base_url <> path)
    body = Jason.encode!(payload)

    headers =
      [{~c"content-type", ~c"application/json"}] ++
        if cookie do
          [{~c"cookie", String.to_charlist(cookie)}]
        else
          []
        end

    http_client = Application.get_env(:wordle_bot, :http_client, :httpc)

    request_options = [
      timeout: 10_000,
      connect_timeout: 5_000,
      ssl: [
        verify: :verify_peer,
        cacerts: @ca_certs
      ]
    ]

    try do
      case http_client.request(
             :post,
             {url, headers, ~c"application/json", body},
             request_options,
             body_format: :binary
           ) do
        {:ok, {{_, status, _}, response_headers, response_body}} ->
          {:ok, status, response_headers, response_body}

        {:error, reason} ->
          {:error, {:http_client_error, reason}}

        other ->
          {:error, {:unexpected_http_response, other}}
      end
    rescue
      error ->
        {:error, {:http_client_exception, Exception.message(error)}}
    catch
      kind, reason ->
        {:error, {:http_client_failure, kind, reason}}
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
