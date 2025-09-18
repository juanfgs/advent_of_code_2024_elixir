defmodule LocationListTest do
  use ExUnit.Case, async: true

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
end
