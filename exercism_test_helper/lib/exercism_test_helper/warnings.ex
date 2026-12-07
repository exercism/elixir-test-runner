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
      |> Enum.sort_by(&{&1["file"], &1["line"], &1["column"], &1["message"]})

    File.write!(path, JSON.encode!(warnings))
  end

  defp format(%{file: file, position: position, message: message}) do
    {line, column} =
      case position do
        {line, column} when is_integer(line) and is_integer(column) -> {line, column}
        line when is_integer(line) and line > 0 -> {line, nil}
        _ -> {nil, nil}
      end

    %{
      "message" => message,
      "file" => file && Path.relative_to_cwd(file),
      "line" => line,
      "column" => column
    }
    |> Map.reject(fn {_key, value} -> is_nil(value) end)
  end
end
