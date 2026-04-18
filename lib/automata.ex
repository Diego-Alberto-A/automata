defmodule Automata do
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
end
