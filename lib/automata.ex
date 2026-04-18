defmodule Automata do

  #####
  # Parte 1
  #####

  # Recibimos una NFA y retornamos la DFA
  def determinize({_, alphabet, transitions, start, finals}) do
    # Inizializamos DFA desde el subset del estado NFA inicial
    start_set = MapSet.new([start])

    # Empezamos el procesamiento con estados explorados y a explorar, y las transciones de la DFA
    process([start_set], MapSet.new(), %{}, alphabet, transitions, finals)
  end

  # Caso base, sin estados a procesar
  defp process([], visited, dfa_trans, alphabet, _transitions, finals) do
    # El estado DFA es final cuando tenga un estado NFA final
    dfa_finals =
      visited
      |> Enum.filter(fn s -> not MapSet.disjoint?(s, finals) end)
      |> MapSet.new()

    {visited, alphabet, dfa_trans, hd(MapSet.to_list(visited)), dfa_finals}
  end

  # Caso recursivo para procesar el siguiente estado en cola
  defp process([current | rest], visited, dfa_trans, alphabet, transitions, finals) do
    # Saltamos si procesado
    if MapSet.member?(visited, current) do
      process(rest, visited, dfa_trans, alphabet, transitions, finals)

    else
      # For each symbol, calcular posicion del estado DFA
      {new_trans, new_states} =
        Enum.reduce(alphabet, {dfa_trans, []}, fn sym, {acc, states_acc} ->

          # Siguiente estado DFA, union de todas las transiciones de cada estado NFA
          next =
            Enum.reduce(current, MapSet.new(), fn st, sacc ->
              MapSet.union(sacc, Map.get(transitions, {st, sym}, MapSet.new()))
            end)

          {
            Map.put(acc, {current, sym}, next),

            # Andadir estado a la cola
            [next | states_acc]
          }
        end)

      process(
        rest ++ new_states,
        MapSet.put(visited, current),
        new_trans,
        alphabet,
        transitions,
        finals
      )
    end
  end

  #####
  # Parte 2
  #####

  def e_closure({_, _, transitions, _, _}, states) do
    # Cojunto a lista para procesarlo a cola
    process_closure(MapSet.to_list(states), states, transitions)
  end

  # Caso base sin estados
  defp process_closure([], visited, _transitions), do: visited

  # Recursivo, seguimos explorando estados
  defp process_closure([current | rest], visited, transitions) do
    # Obtenemos estados en alcance con transiciones epsilon desde el estado actual
    next = Map.get(transitions, {current, :e}, MapSet.new())

    # Filtramos solo estados nuevos
    new_states = MapSet.difference(next, visited)

    process_closure(
      # Agregamos a cola y visitados
      rest ++ MapSet.to_list(new_states),
      MapSet.union(visited, new_states),

      transitions
    )
  end

  #####
  # Parte 3
  #####

  def e_determinize({_, alphabet, transitions, start, finals} = nfa) do
    start_set = e_closure(nfa, MapSet.new([start]))

    process_e([start_set], MapSet.new(), %{}, alphabet, transitions, finals, nfa)
  end

  defp process_e([], visited, dfa_trans, alphabet, _transitions, finals, _nfa) do
    dfa_finals =
      visited
      |> Enum.filter(fn s -> not MapSet.disjoint?(s, finals) end)
      |> MapSet.new()

    {visited, alphabet, dfa_trans, hd(MapSet.to_list(visited)), dfa_finals}
  end

  defp process_e([current | rest], visited, dfa_trans, alphabet, transitions, finals, nfa) do
    if MapSet.member?(visited, current) do
      process_e(rest, visited, dfa_trans, alphabet, transitions, finals, nfa)
    else
      {new_trans, new_states} =
        Enum.reduce(alphabet, {dfa_trans, []}, fn sym, {acc, states_acc} ->

          # Move with symbol (like before)
          move =
            Enum.reduce(current, MapSet.new(), fn st, sacc ->
              MapSet.union(sacc, Map.get(transitions, {st, sym}, MapSet.new()))
            end)

          # Apply epsilon closure after move
          next = e_closure(nfa, move)

          {
            Map.put(acc, {current, sym}, next),
            [next | states_acc]
          }
        end)

      process_e(
        rest ++ new_states,
        MapSet.put(visited, current),
        new_trans,
        alphabet,
        transitions,
        finals,
        nfa
      )
    end
  end
end
