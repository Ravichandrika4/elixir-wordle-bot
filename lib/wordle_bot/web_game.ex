defmodule WordleBot.WebGame do
  use GenServer

  # Start the game manager
  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  @impl true
  def init(state) do
    statistics =
      case File.read("data/statistics.json") do
        {:ok, content} ->
          case Jason.decode(content) do
            {:ok, data} ->
              Map.new(data, fn {name, stats} ->
                {name,
                 %{
                   games: stats["games"] || 0,
                   wins: stats["wins"] || 0,
                   losses: stats["losses"] || 0,
                   total_guesses: stats["total_guesses"] || 0
                 }}
              end)

            {:error, _reason} ->
              %{}
          end

        {:error, _reason} ->
          %{}
      end

    {:ok, Map.put(state, :statistics, statistics)}
  end

  # Create a game for a human player
  def new_game(name) when is_binary(name) do
    GenServer.call(__MODULE__, {:new_game, name})
  end

  # Submit a player's guess
  def submit_guess(token, guess) do
    GenServer.call(__MODULE__, {:submit_guess, token, guess})
  end

  # Start a new computer game
  def new_computer_game do
    GenServer.call(__MODULE__, :new_computer_game)
  end

  # Make the computer's next guess
  def computer_step(token) do
    GenServer.call(__MODULE__, {:computer_step, token})
  end

  # Get statistics for a player
  def get_player_statistics(name) do
    GenServer.call(__MODULE__, {:get_player_statistics, name})
  end

  # Get leaderboard for all players
  def get_leaderboard do
    GenServer.call(__MODULE__, :get_leaderboard)
  end

  # Create a new game for the computer
  @impl true
  def handle_call(:new_computer_game, _from, state) do
    token = generate_token()

    game = %{
      target_word: WordleBot.Words.random_word(),
      guesses: [],
      candidates: WordleBot.Words.load_words(),
      status: :playing
    }

    {:reply, {:ok, %{token: token, status: "playing"}}, Map.put(state, token, game)}
  end

  # Create a new game for a human player
  @impl true
  def handle_call({:new_game, name}, _from, state) do
    token = generate_token()

    game = %{
      target_word: WordleBot.Words.random_word(),
      player_name: name,
      guesses: [],
      candidates: WordleBot.Words.load_words(),
      status: :playing
    }

    {:reply, {:ok, %{token: token, status: "playing"}}, Map.put(state, token, game)}
  end

  # Submit a human player's guess
  @impl true
  def handle_call({:submit_guess, token, guess}, _from, state) do
    case Map.get(state, token) do
      nil ->
        {:reply, {:error, :game_not_found}, state}

      %{status: status} when status != :playing ->
        {:reply, {:error, :game_over}, state}

      game ->
        submit_local_guess(token, game, guess, state)
    end
  end

  # Computer automatically selects its next guess
  @impl true
  def handle_call({:computer_step, token}, _from, state) do
    case Map.get(state, token) do
      nil ->
        {:reply, {:error, :game_not_found}, state}

      %{status: status} when status != :playing ->
        {:reply, {:error, :game_over}, state}

      game ->
        case WordleBot.Solver.select_guess(game.candidates) do
          nil ->
            {:reply, {:error, :no_candidates}, state}

          guess ->
            submit_local_guess(token, game, guess, state)
        end
    end
  end

  # Get statistics for a particular player
  @impl true
  def handle_call({:get_player_statistics, name}, _from, state) do
    all_stats = Map.get(state, :statistics, %{})

    player_stats =
      Map.get(all_stats, name, %{
        games: 0,
        wins: 0,
        losses: 0,
        total_guesses: 0
      })

    win_percentage =
      if player_stats.games > 0 do
        Float.round(player_stats.wins / player_stats.games * 100, 2)
      else
        0.0
      end

    average_guesses =
      if player_stats.wins > 0 do
        Float.round(player_stats.total_guesses / player_stats.wins, 2)
      else
        0.0
      end

    result =
      Map.merge(player_stats, %{
        win_percentage: win_percentage,
        average_guesses: average_guesses
      })

    {:reply, {:ok, result}, state}
  end

  # Generate leaderboard rankings
  @impl true
  def handle_call(:get_leaderboard, _from, state) do
    leaderboard =
      Map.get(state, :statistics, %{})
      |> Enum.map(fn {name, stats} ->
        win_percentage =
          if stats.games > 0 do
            Float.round(stats.wins / stats.games * 100, 2)
          else
            0.0
          end

        %{
          name: name,
          games: stats.games,
          wins: stats.wins,
          losses: stats.losses,
          win_percentage: win_percentage
        }
      end)
      |> Enum.filter(fn player -> player.games > 0 end)
      |> Enum.sort_by(fn player ->
        {-player.win_percentage, -player.wins, player.name}
      end)

    {:reply, {:ok, leaderboard}, state}
  end

  # Process a guess using our own Wordle logic
  defp submit_local_guess(token, game, guess, state) do
    normalized_guess =
      if is_binary(guess) do
        String.downcase(String.trim(guess))
      else
        ""
      end

    if not WordleBot.Words.valid_word?(normalized_guess) do
      {:reply, {:error, :invalid_word}, state}
    else
      feedback =
        WordleBot.Solver.generate_feedback(
          game.target_word,
          normalized_guess
        )

      guesses = game.guesses ++ [normalized_guess]

      candidates =
        WordleBot.Solver.filter_candidates(
          game.candidates,
          normalized_guess,
          feedback
        )

      game_status =
        WordleBot.Game.check_game_status(feedback, length(guesses))

      status =
        if game_status == :continue do
          :playing
        else
          game_status
        end

      updated_game = %{
        game
        | guesses: guesses,
          candidates: candidates,
          status: status
      }

      response = %{
        guess: normalized_guess,
        feedback: feedback,
        guesses: guesses,
        guesses_used: length(guesses),
        attempts_remaining: 6 - length(guesses),
        status: to_string(status),
        possible_answer: if(status == :lost, do: [game.target_word], else: nil),
        answer: if(status in [:won, :lost], do: game.target_word, else: nil)
      }

      updated_state = Map.put(state, token, updated_game)

      updated_state =
        if status in [:won, :lost] and Map.has_key?(game, :player_name) do
          update_player_statistics(
            updated_state,
            game.player_name,
            status,
            length(guesses)
          )
        else
          updated_state
        end

      {:reply, {:ok, response}, updated_state}
    end
  end

  # Generate a unique game token
  defp generate_token do
    :crypto.strong_rand_bytes(24)
    |> Base.url_encode64(padding: false)
  end

  # Update and permanently save player statistics
  defp update_player_statistics(state, player_name, status, guesses_used) do
    all_stats = Map.get(state, :statistics, %{})

    player_stats =
      Map.get(all_stats, player_name, %{
        games: 0,
        wins: 0,
        losses: 0,
        total_guesses: 0
      })

    updated_stats = %{
      games: player_stats.games + 1,
      wins: player_stats.wins + if(status == :won, do: 1, else: 0),
      losses: player_stats.losses + if(status == :lost, do: 1, else: 0),
      total_guesses:
        player_stats.total_guesses +
          if(status == :won, do: guesses_used, else: 0)
    }

    updated_all_stats = Map.put(all_stats, player_name, updated_stats)

    updated_state = Map.put(state, :statistics, updated_all_stats)

    save_statistics(updated_all_stats)

    updated_state
  end

  # Save statistics into JSON file
  defp save_statistics(all_stats) do
    json_stats =
      Map.new(all_stats, fn {name, stats} ->
        {name,
         %{
           "games" => stats.games,
           "wins" => stats.wins,
           "losses" => stats.losses,
           "total_guesses" => stats.total_guesses
         }}
      end)

    File.write!(
      "data/statistics.json",
      Jason.encode!(json_stats, pretty: true)
    )
  end
end
