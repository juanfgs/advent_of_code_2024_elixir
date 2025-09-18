defmodule LocationList do
  use GenServer

  @doc """
  defines state
  {left_list, right_list}
  """
  @impl true
  def init(_params) do
    {:ok, %{left: [], right: []}}
  end

  @impl true
  def handle_call(:get_distance, _from, %{left: left_list, right: right_list} = state) do
    distance = Enum.zip_reduce(left_list, right_list, 0, &calculate_distance/3)

    {:reply, distance, state}
  end

  @impl true
  def handle_cast({:store, side, element}, %{left: _, right: _} = state) do
    new_state = Map.put(state, side, [element | state[side]])
    {:noreply, sort_lists(new_state)}
  end

  defp sort_lists(%{left: left_list, right: right_list}) do
    %{left: Enum.sort(left_list), right: Enum.sort(right_list)}
  end

  ## API

  def start_link(default) when is_list(default) do
    GenServer.start_link(__MODULE__, default)
  end

  def store(pid, side, element) do
    GenServer.cast(pid, {:store, side, element})
  end

  def get_distance(pid) do
    GenServer.call(pid, :get_distance)
  end

  ## Private function

  defp calculate_distance(left, right, acc) when left >= right, do: acc + (left - right)

  defp calculate_distance(left, right, acc) when left < right, do: acc + (right - left)
end
