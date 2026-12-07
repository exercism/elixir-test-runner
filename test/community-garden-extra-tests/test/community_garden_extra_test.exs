defmodule CommunityGardenExtraTest do
  use ExUnit.Case

  test "starts a garden" do
    unused = :this_variable_gives_a_compiler_warning
    assert {:ok, pid} = CommunityGarden.start()
    assert Process.alive?(pid)
  end
end
