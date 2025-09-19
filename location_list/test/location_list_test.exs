defmodule LocationListTest do
  use ExUnit.Case, async: true
  require Logger

  setup do
    {:ok, pid} = LocationList.start_link([])
    %{pid: pid}
  end

  test "stores elements and sorts lists", %{pid: pid} do
    LocationList.store(pid, :left, 3)
    LocationList.store(pid, :left, 1)
    LocationList.store(pid, :right, 2)
    LocationList.store(pid, :right, 5)
    # Because casts are async, we may need a short call to sync state
    3 = LocationList.get_distance(pid)

    state = :sys.get_state(pid)
    assert state.left == [1, 3]
    assert state.right == [2, 5]
  end

  test "advent of code example", %{pid: pid} do
    LocationList.store(pid, :left, 3)
    LocationList.store(pid, :left, 4)
    LocationList.store(pid, :left, 2)
    LocationList.store(pid, :left, 1)
    LocationList.store(pid, :left, 3)
    LocationList.store(pid, :left, 3)

    LocationList.store(pid, :right, 4)
    LocationList.store(pid, :right, 3)
    LocationList.store(pid, :right, 5)
    LocationList.store(pid, :right, 3)
    LocationList.store(pid, :right, 9)
    LocationList.store(pid, :right, 3)

    assert 11 == LocationList.get_distance(pid)
  end

  test "Challenge input", %{pid: pid} do
    File.stream!("test/support/input")
    |> Stream.each(fn line ->
      [left, right] =
        line |> String.split("   ") |> Enum.map(&String.trim/1) |> Enum.map(&String.to_integer/1)

      LocationList.store(pid, :left, left)
      LocationList.store(pid, :right, right)
    end)
    |> Stream.run()

    distance = LocationList.get_distance(pid)
    Logger.info(distance)
    assert 0 < distance
  end

  test "it calculates similarity score", %{pid: pid} do
    File.stream!("test/support/input")
    |> Stream.each(fn line ->
      [left, right] =
        line |> String.split("   ") |> Enum.map(&String.trim/1) |> Enum.map(&String.to_integer/1)

      LocationList.store(pid, :left, left)
      LocationList.store(pid, :right, right)
    end)
    |> Stream.run()

    similarity_score = LocationList.get_similarity_score(pid)
    Logger.info("#{similarity_score}")
    assert 0 < similarity_score
  end
end
