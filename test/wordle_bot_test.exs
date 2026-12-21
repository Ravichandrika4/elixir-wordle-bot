defmodule WordleBotTest do
  use ExUnit.Case
  doctest WordleBot

  test "greets the world" do
    assert WordleBot.hello() == :world
  end
end
