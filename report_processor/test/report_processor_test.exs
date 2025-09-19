defmodule ReportProcessorTest do
  use ExUnit.Case

  require Logger

  setup do
    {:ok, pid} = ReportProcessor.start_link([])
    %{pid: pid}
  end

  test "it parses a report", %{pid: pid} do
    [
      [7, 6, 4, 2, 1],
      [1, 2, 7, 8, 9],
      [9, 7, 6, 2, 1],
      [1, 3, 2, 4, 5],
      [8, 6, 4, 4, 1],
      [1, 3, 6, 7, 9]
    ]
    |> Enum.each(&ReportProcessor.insert(pid, &1))

    assert ReportProcessor.calculate_safety(pid) == 2
  end

  test "it solves the challenge", %{pid: pid} do
    File.stream!("test/support/input")
    |> Stream.each(fn line ->
      report =
        line
        |> String.split(" ")
        |> Enum.map(&String.trim/1)
        |> Enum.map(&String.to_integer/1)

      ReportProcessor.insert(pid, report)
    end)
    |> Stream.run()

    safety = ReportProcessor.calculate_safety(pid)
    Logger.info("Safety score is : #{safety}")
    assert 0 < safety
  end
end
