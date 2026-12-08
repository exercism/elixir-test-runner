defmodule ExercismTestHelper.Warnings do
  @moduledoc """
  Writes the compiler warnings for the solution's code to `warnings.json`, as
  the analyzer used to report them. `CombineJSON` then adds them to
  results.json under `warnings`.

  Both ways of running the tests use this: `ExercismTestHelper.Runner`, and
  `mix exercism_test_helper.compile` in `bin/run-with-mix.sh`.
  """

  # Uses Elixir's own JSON module, because Jason isn't in the code path while
  # Mix compiles the solution.
  def write(diagnostics, path \\ "warnings.json") do
    warnings =
      diagnostics
      |> Enum.filter(&(&1.severity == :warning))
      |> Enum.map(&format/1)
      |> Enum.sort_by(&{&1["file"], &1["start_line"], &1["start_column"], &1["message"]})

    File.write!(path, JSON.encode!(warnings))
  end

  # Lines and columns count from 1, and the span is the position just after
  # the last character, as in the test runner interface.
  defp format(%{file: file, position: position, message: message} = diagnostic) do
    %{
      "message" => message,
      "file" => file && Path.relative_to_cwd(file)
    }
    |> Map.merge(positions(position, Map.get(diagnostic, :span)))
    |> Map.reject(fn {_key, value} -> is_nil(value) end)
  end

  defp positions({line, column}, {end_line, end_column})
       when is_integer(line) and is_integer(column) and is_integer(end_line) and
              is_integer(end_column) do
    %{
      "start_line" => line,
      "start_column" => column,
      "end_line" => end_line,
      "end_column" => end_column
    }
  end

  defp positions({line, column}, _span) when is_integer(line) and is_integer(column),
    do: %{"start_line" => line, "start_column" => column}

  defp positions(line, _span) when is_integer(line) and line > 0, do: %{"start_line" => line}
  defp positions(_position, _span), do: %{}
end
