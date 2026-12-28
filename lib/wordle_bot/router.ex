defmodule WordleBot.Router do
  use Plug.Router

  plug(Plug.Static,
    at: "/",
    from: Path.expand("../../frontend", __DIR__),
    index: "index.html",
    pass_through: true
  )

  plug(Plug.Parsers,
    parsers: [:json],
    pass: ["application/json"],
    json_decoder: Jason
  )

  plug(:match)
  plug(:dispatch)

  get "/" do
    conn
    |> put_resp_content_type("text/html")
    |> send_file(
      200,
      Path.expand("../../frontend/index.html", __DIR__)
    )
  end

  post "/api/computer/new" do
    case WordleBot.WebGame.new_computer_game() do
      {:ok, result} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, Jason.encode!(result))

      {:error, reason} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(400, Jason.encode!(%{error: inspect(reason)}))
    end
  end

  post "/api/computer/step" do
    token = conn.body_params["token"]

    case WordleBot.WebGame.computer_step(token) do
      {:ok, result} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, Jason.encode!(result))

      {:error, reason} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(400, Jason.encode!(%{error: inspect(reason)}))
    end
  end

  post "/api/game/new" do
    name = conn.body_params["name"] || "Player"

    case WordleBot.WebGame.new_game(name) do
      {:ok, result} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, Jason.encode!(result))

      {:error, reason} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(400, Jason.encode!(%{error: inspect(reason)}))
    end
  end

  post "/api/game/guess" do
    token = conn.body_params["token"]
    guess = conn.body_params["guess"]

    case WordleBot.WebGame.submit_guess(token, guess) do
      {:ok, result} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, Jason.encode!(result))

      {:error, reason} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(400, Jason.encode!(%{error: inspect(reason)}))
    end
  end

  post "/api/statistics" do
    name = conn.body_params["name"]

    case WordleBot.WebGame.get_player_statistics(name) do
      {:ok, result} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, Jason.encode!(result))

      {:error, reason} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(400, Jason.encode!(%{error: inspect(reason)}))
    end
  end

  # Leaderboard API
  get "/api/leaderboard" do
    case WordleBot.WebGame.get_leaderboard() do
      {:ok, result} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, Jason.encode!(result))

      {:error, reason} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(400, Jason.encode!(%{error: inspect(reason)}))
    end
  end

  get "/api/health" do
    response = %{
      status: "ok",
      application: "LexiBattle",
      backend: "Elixir"
    }

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, Jason.encode!(response))
  end

  match _ do
    conn
    |> put_resp_content_type("text/plain")
    |> send_resp(404, "Page not found")
  end
end
