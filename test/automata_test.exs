defmodule AutomataTest do
  use ExUnit.Case

  ######
  # Parte 1
  ######

  test "determinize" do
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

    # chequeo estructra
    assert is_struct(states, MapSet)
    assert is_struct(finals, MapSet)
    assert is_map(trans)

    # estado incial debe pertenecer a DFA
    assert MapSet.member?(states, start)

    # alfabeto
    assert alphabet == MapSet.new([:a, :b])

    # estado final > 0
    assert MapSet.size(finals) > 0
  end

  ######
  # Parte 2
  ######

  test "e_closure" do
  # Definimos NFA en transiciones epsilon seguidos
    nfa = {
      MapSet.new([0,1,2]),
      MapSet.new([:a]),
      %{
        {0, :e} => MapSet.new([1]),
        {1, :e} => MapSet.new([2])
      },
      0,
      MapSet.new([2])
    }

    # Calculamos el e-closure desde el estado incial
    result = Automata.e_closure(nfa, MapSet.new([0]))

    # Alcanzamos los estados
    assert result == MapSet.new([0,1,2])
  end

  ######
  # Parte 3
  ######

  test "e_determinize" do
    nfa = {
      MapSet.new([0,1,2]),
      MapSet.new([:a]),
      %{
        {0, :e} => MapSet.new([1]),
        {1, :a} => MapSet.new([2])
      },
      0,
      MapSet.new([2])
    }

    {states, _, _, start, finals} =
      Automata.e_determinize(nfa)

    assert MapSet.member?(states, start)
    assert MapSet.size(finals) > 0
  end

end
