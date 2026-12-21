
defmodule WordleBot.Guess do
  @moduledoc """
  Handles registration, game creation and guess submission
  for the Wordle API.
  """

  @base_url "https://wordle-api.we4shakthi.in"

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

  Returns the registered game ID and session cookie.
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

  Returns the server message and updated cookie.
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

  Returns feedback and the updated session cookie.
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
          case Jason.decode(body) do
            {:ok, %{"feedback" => feedback}}
            when is_binary(feedback) ->
              {:ok, feedback, get_cookie(headers, cookie)}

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
  end

  def send_guess(_, _, _), do: {:error, :invalid_input}

  # Common HTTP POST function with timeout and error handling.
  defp post_json(path, payload, cookie) do
    url = String.to_charlist(@base_url <> path)
    body = Jason.encode!(payload)

    headers =
      [{'content-type', 'application/json'}] ++
        if cookie do
          [{'cookie', String.to_charlist(cookie)}]
        else
          []
        end

    http_client = Application.get_env(:wordle_bot, :http_client, :httpc)

    try do
      case http_client.request(
             :post,
             {url, headers, 'application/json', body},
             [timeout: 10_000, connect_timeout: 5_000],
             [body_format: :binary]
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

  # Extract the session cookie from response headers.
  # Retain the previous cookie if no new cookie is provided.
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