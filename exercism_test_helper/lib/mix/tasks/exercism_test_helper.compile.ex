defmodule Mix.Tasks.ExercismTestHelper.Compile do
  @moduledoc """
  Runs `mix compile`, then writes the solution's compiler warnings to
  `warnings.json` (see `ExercismTestHelper.Warnings`).

  `bin/run-with-mix.sh` runs this in place of `mix compile`, with this helper's
  ebin in the code path. Mix prints the same output and exits with the same
  status as `mix compile`.
  """

  use Mix.Task

  @impl Mix.Task
  def run(args) do
    # `mix compile` used to run without this helper in the code path. Take it
    # out again, so that the solution compiles exactly as before.
    Code.ensure_loaded!(ExercismTestHelper.Warnings)
    Code.delete_path(:filename.dirname(:code.which(__MODULE__)))

    case Mix.Task.run("compile", args) do
      {:error, _diagnostics} ->
        exit({:shutdown, 1})

      {_status, diagnostics} ->
        ExercismTestHelper.Warnings.write(diagnostics)
    end
  end
end
