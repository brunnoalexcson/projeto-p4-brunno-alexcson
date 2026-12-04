% Projeto P4 - Caminho mínimo em labirinto - Implementação lógica [P4-ETAPA-07]
% Os 15 casos de testes/casos.md, a conferência e a impressão.
% Executar os casos: swipl -g main -t halt casos.pl
% Fazer consultas: swipl casos.pl
:- encoding(utf8).
:- ensure_loaded(labirinto).

% Fatos

% caso(Id, Titulo, Labirinto, Origem, Destino)
caso('CN-01', 'Caminho mínimo único', exemplo, (0,0), (3,4)).
caso('CN-02', 'Vários caminhos mínimos', aberto, (0,0), (2,2)).
caso('CN-03', 'Desvio por uma única passagem', passagem, (0,0), (2,0)).
caso('CN-04', 'Percurso no sentido inverso', exemplo, (3,4), (0,0)).
caso('CN-05', 'Labirinto em serpentina', serpentina, (0,0), (4,4)).
caso('CN-06', 'Escolha do menor entre dois percursos', dois_lados, (0,1), (2,1)).
caso('CN-07', 'Contorno de obstáculo', obstaculo, (1,0), (1,4)).
caso('CN-08', 'Labirinto com becos sem saída', becos, (0,0), (6,7)).
caso('CN-09', 'Destino inalcançável', dividido, (0,0), (2,2)).
caso('CN-10', 'Destino cercado por paredes', cercado, (0,0), (2,2)).
caso('CL-01', 'Origem igual ao destino', meia_parede, (0,0), (0,0)).
caso('CL-02', 'Labirinto de uma única linha', linha_unica, (0,0), (0,4)).
caso('CL-03', 'Ligação apenas pela diagonal', diagonal, (0,0), (1,1)).
caso('CI-01', 'Origem bloqueada', canto_bloqueado, (0,0), (1,1)).
caso('CI-02', 'Destino fora dos limites', dois_por_tres, (0,0), (2,0)).

% esperado(Id, Resultado)
esperado('CN-01', caminho_encontrado([(0,0), (0,1), (1,1), (1,2), (1,3), (2,3), (3,3), (3,4)])).
esperado('CN-02', caminho_encontrado([(0,0), (0,1), (0,2), (1,2), (2,2)])).
esperado('CN-03', caminho_encontrado([(0,0), (0,1), (0,2), (1,2), (2,2), (2,1), (2,0)])).
esperado('CN-04', caminho_encontrado([(3,4), (3,3), (2,3), (1,3), (1,2), (1,1), (0,1), (0,0)])).
esperado('CN-05', caminho_encontrado([(0,0), (0,1), (0,2), (0,3), (0,4), (1,4), (2,4), (2,3), (2,2), (2,1), (2,0), (3,0), (4,0), (4,1), (4,2), (4,3), (4,4)])).
esperado('CN-06', caminho_encontrado([(0,1), (0,0), (1,0), (2,0), (2,1)])).
esperado('CN-07', caminho_encontrado([(1,0), (0,0), (0,1), (0,2), (0,3), (0,4), (1,4)])).
esperado('CN-08', caminho_encontrado([(0,0), (0,1), (1,1), (2,1), (2,2), (2,3), (1,3), (0,3), (0,4), (0,5), (0,6), (0,7), (1,7), (2,7), (2,6), (2,5), (3,5), (4,5), (4,6), (4,7), (5,7), (6,7)])).
esperado('CN-09', sem_caminho).
esperado('CN-10', sem_caminho).
esperado('CL-01', caminho_encontrado([(0,0)])).
esperado('CL-02', caminho_encontrado([(0,0), (0,1), (0,2), (0,3), (0,4)])).
esperado('CL-03', sem_caminho).
esperado('CI-01', entrada_invalida('Origem bloqueada')).
esperado('CI-02', entrada_invalida('Destino fora dos limites')).

% Conferência

% O caso é aprovado quando o resultado obtido unifica com o esperado
aprovado(Id) :-
    caso(Id, _, Lab, Origem, Destino),
    resolver(Lab, Origem, Destino, Obtido),
    esperado(Id, Obtido).

% Impressão

escrever_posicao((L, C)) :-
    format("(~d,~d)", [L, C]).

% A seta só aparece entre duas posições
escrever_caminho([P]) :-
    escrever_posicao(P).
escrever_caminho([P, Q | Resto]) :-
    escrever_posicao(P),
    write(' → '),
    escrever_caminho([Q | Resto]).

escrever_resultado(caminho_encontrado(Caminho)) :-
    movimentos(Caminho, Movimentos),
    format("Resultado: Caminho encontrado~nCaminho: "),
    escrever_caminho(Caminho),
    format("~nMovimentos: ~d~n", [Movimentos]).
escrever_resultado(sem_caminho) :-
    format("Resultado: Sem caminho~n").
escrever_resultado(entrada_invalida(Motivo)) :-
    format("Resultado: Entrada inválida~nMotivo: ~w~n", [Motivo]).

separador(Simbolo) :-
    forall(between(1, 50, _), write(Simbolo)),
    nl.

% Índices das colunas, de 0 a 9 e repetindo
escrever_indices([]) :-
    nl.
escrever_indices([Primeira | _]) :-
    atom_length(Primeira, Colunas),
    write('    '),
    forall(between(1, Colunas, K), (Indice is (K - 1) mod 10, write(Indice))),
    nl.

% Número da linha alinhado à direita em 3 colunas
escrever_labirinto(Lab) :-
    labirinto(Lab, Linhas),
    escrever_indices(Linhas),
    forall(nth0(I, Linhas, Linha), format("~t~d~3| ~w~n", [I, Linha])).

escrever_conferencia(Id, Obtido) :-
    esperado(Id, Obtido),
    !,
    format("Conferência com testes/casos.md: OK~n~n").
escrever_conferencia(Id, _) :-
    esperado(Id, Esperado),
    format("Conferência com testes/casos.md: FALHOU~nSaída esperada:~n"),
    escrever_resultado(Esperado),
    nl.

executar_caso(Id) :-
    caso(Id, Titulo, Lab, Origem, Destino),
    resolver(Lab, Origem, Destino, Obtido),
    separador('='),
    format("~w - ~w~n", [Id, Titulo]),
    separador('-'),
    format("Entrada:~n"),
    escrever_labirinto(Lab),
    write('Origem: '), escrever_posicao(Origem),
    write('   Destino: '), escrever_posicao(Destino), nl,
    format("~nSaída obtida:~n"),
    escrever_resultado(Obtido),
    nl,
    escrever_conferencia(Id, Obtido).

% Só é verdadeiro se todos os casos forem aprovados; se falhar, o swipl termina com código 1
main :-
    % UTF-8 por causa da seta e dos acentos (o console do Windows recusa a troca, mas já usa Unicode)
    catch(set_stream(user_output, encoding(utf8)), _, true),
    forall(caso(Id, _, _, _, _), executar_caso(Id)),
    findall(Id, caso(Id, _, _, _, _), Casos),
    findall(Id, aprovado(Id), Aprovados),
    length(Casos, Total),
    length(Aprovados, TotalAprovados),
    separador('='),
    format("Resumo: ~d de ~d casos conferem com testes/casos.md~n", [TotalAprovados, Total]),
    TotalAprovados =:= Total.
