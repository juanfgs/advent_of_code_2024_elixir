defmodule ReportProcessor do
  @moduledoc """
  Processes reports of the Red Nosed Reactor
  """

  require Logger

  use GenServer

  @doc """
  The initial state is defined by a list of lists
  For example:
  [
  [7,6,4,2,1],
  [1,2,7,8,9],
  [9,7,6,2,1],
  [1,3,2,4,5],
  [8,6,4,4,1],
  [1,3,6,7,9]
  ]
  """
  @impl GenServer
  def init(state \\ []) do
    {:ok, state}
  end

  @impl GenServer
  def handle_cast({:insert_report, report}, state) do
    {:noreply, [report | state]}
  end

  @impl GenServer
  def handle_call(:calculate_safety, _from, reports) do
    safety_rate =
      reports
      |> Enum.reduce(0, fn el, acc ->
        if is_safe?(el) do
          acc + 1
        else
          acc
        end
      end)

    {:reply, safety_rate, reports}
  end

  # API
  def start_link(opts) when is_list(opts), do: GenServer.start_link(__MODULE__, opts)

  def insert(pid, report) do
    GenServer.cast(pid, {:insert_report, report})
  end

  def calculate_safety(pid) do
    GenServer.call(pid, :calculate_safety)
  end

  # private
  defp is_safe?(report) do
    {_, safe?} = do_is_safe?(report, {nil, true})
    safe?
  end

  # determines the safety of the level by keeping track of the sequence order

  defp do_is_safe?([], acc), do: acc
  defp do_is_safe?(_, {_, false} = acc), do: acc
  defp do_is_safe?([_head], acc), do: acc

  defp do_is_safe?([head | tail], {dir, _safety}) do
    next = List.first(tail)
    difference = get_diff(head, next)

    safety = 1 <= difference and difference <= 3

    new_dir =
      cond do
        head > next ->
          :desc

        head < next ->
          :asc

        head == next ->
          :equal
      end

    case dir do
      nil ->
        do_is_safe?(tail, {new_dir, safety})

      ^new_dir ->
        do_is_safe?(tail, {new_dir, safety})

      # if the level changes direction 
      _ ->
        do_is_safe?(tail, {new_dir, false})
    end
  end

  defp get_diff(head, next) do
    highest = Enum.max([head, next])
    lowest = Enum.min([head, next])
    highest - lowest
  end
end
