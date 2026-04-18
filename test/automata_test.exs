defmodule AutomataTest do
  use ExUnit.Case

  test "determinize works" do
    nfa = {
      MapSet.new([0,1,2,3]),
      MapSet.new([:a, :b]),
      %{
        {0, :a} => MapSet.new([0,1]),
        {0, :b} => MapSet.new([0]),
        {1, :b} => MapSet.new([2]),
        {2, :b} => MapSet.new([3])
      },
      0,
      MapSet.new([3])
    }

    {states, alphabet, trans, start, finals} =
      Automata.determinize(nfa)

    # basic structure checks
    assert is_struct(states, MapSet)
    assert is_struct(finals, MapSet)
    assert is_map(trans)

    # start state must be part of DFA states
    assert MapSet.member?(states, start)

    # alphabet preserved
    assert alphabet == MapSet.new([:a, :b])

    # there should be at least one final state
    assert MapSet.size(finals) > 0
  end
end
