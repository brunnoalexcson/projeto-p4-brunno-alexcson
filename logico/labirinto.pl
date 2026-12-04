% Projeto P4 - Caminho mínimo em labirinto - Implementação lógica [P4-ETAPA-07]
% Base de conhecimento: fatos e regras do problema. Os casos de teste estão em casos.pl.
:- encoding(utf8).

% Fatos

% estado(Simbolo, Estado)
estado('.', livre).
estado('#', bloqueada).

% direcao(Nome, DeltaLinha, DeltaColuna)
% O Prolog tenta os fatos nesta ordem (cima, direita, baixo, esquerda), a mesma das outras versões
direcao(cima, -1, 0).
direcao(direita, 0, 1).
direcao(baixo, 1, 0).
direcao(esquerda, 0, -1).

% labirinto(Nome, Linhas): cada caractere de uma linha é uma célula
labirinto(exemplo, ['..###', '#...#', '###.#', '.....']).
labirinto(aberto, ['...', '...', '...']).
labirinto(passagem, ['....', '##.#', '....']).
labirinto(serpentina, ['.....', '####.', '.....', '.####', '.....']).
labirinto(dois_lados, ['.......', '.#####.', '.......']).
labirinto(obstaculo, ['.....', '..#..', '.....']).
labirinto(becos, ['..#.....', '#.#.###.', '#...#...', '###.#.##', '#...#...', '#.###.#.', '#....##.']).
labirinto(dividido, ['..#', '###', '#..']).
labirinto(cercado, ['.....', '.###.', '.#.#.', '.###.', '.....']).
labirinto(meia_parede, ['...', '##.', '...']).
labirinto(linha_unica, ['.....']).
labirinto(diagonal, ['.#', '#.']).
labirinto(canto_bloqueado, ['#.', '..']).
labirinto(dois_por_tres, ['...', '...']).
% Usados só nas consultas (consultas.md)
labirinto(vazio, []).
labirinto(defeituoso, ['..', '.x.']).

% Regras: células e movimentos

% Com a posição sem valor, enumera todas as células; fora da grade, falha
celula(Lab, (L, C), Simbolo) :-
    labirinto(Lab, Linhas),
    nth0(L, Linhas, Linha),
    atom_chars(Linha, Simbolos),
    nth0(C, Simbolos, Simbolo).

livre(Lab, P) :-
    celula(Lab, P, Simbolo),
    estado(Simbolo, livre).

bloqueada(Lab, P) :-
    celula(Lab, P, Simbolo),
    estado(Simbolo, bloqueada).

% Negação por falha: fora dos limites é a posição que não é célula
fora_dos_limites(Lab, P) :-
    \+ celula(Lab, P, _).

vizinha((L, C), (L2, C2)) :-
    direcao(_, DL, DC),
    L2 is L + DL,
    C2 is C + DC.

% livre(Lab, P) vem primeiro para a consulta funcionar também com P sem valor
movimento(Lab, P, Q) :-
    livre(Lab, P),
    vizinha(P, Q),
    livre(Lab, Q).

% Regras: caminho e caminho mínimo

% Lista de posições da Origem ao Destino, ligadas por movimentos, sem repetir posição
caminho(Lab, Origem, Destino, [Origem | Resto]) :-
    percurso(Lab, Origem, Destino, [Origem], Resto).

percurso(_, Destino, Destino, _, []).
percurso(Lab, Atual, Destino, Visitadas, [Proxima | Resto]) :-
    movimento(Lab, Atual, Proxima),
    \+ member(Proxima, Visitadas),
    percurso(Lab, Proxima, Destino, [Proxima | Visitadas], Resto).

alcancavel(Lab, Origem, Destino) :-
    caminho(Lab, Origem, Destino, _).

% Tenta listas de 1, 2, 3, ... posições: o primeiro caminho encontrado é mínimo.
% O limite é o número de células livres, porque um caminho não repete posição.
% O corte fica com esse primeiro caminho.
caminho_minimo(Lab, Origem, Destino, Caminho) :-
    findall(P, livre(Lab, P), Livres),
    length(Livres, Maximo),
    between(1, Maximo, N),
    length(Caminho, N),
    caminho(Lab, Origem, Destino, Caminho),
    !.

movimentos(Caminho, Movimentos) :-
    length(Caminho, Posicoes),
    Movimentos is Posicoes - 1.

% Regras: validação da entrada

% Na ordem da tabela 4.3 do README; por backtracking, aparecem todos os motivos violados
motivo_invalido(Lab, _, _, 'Labirinto vazio') :-
    vazio(Lab).
motivo_invalido(Lab, _, _, 'Linhas irregulares') :-
    linhas_irregulares(Lab).
motivo_invalido(Lab, _, _, 'Célula desconhecida') :-
    celula_desconhecida(Lab).
motivo_invalido(Lab, Origem, _, 'Origem fora dos limites') :-
    fora_dos_limites(Lab, Origem).
motivo_invalido(Lab, _, Destino, 'Destino fora dos limites') :-
    fora_dos_limites(Lab, Destino).
motivo_invalido(Lab, Origem, _, 'Origem bloqueada') :-
    bloqueada(Lab, Origem).
motivo_invalido(Lab, _, Destino, 'Destino bloqueado') :-
    bloqueada(Lab, Destino).

% Nenhuma linha tem conteúdo
vazio(Lab) :-
    labirinto(Lab, Linhas),
    \+ (member(Linha, Linhas), Linha \== '').

% Duas linhas com tamanhos diferentes; o corte (verde) evita repetir a resposta
linhas_irregulares(Lab) :-
    labirinto(Lab, Linhas),
    member(A, Linhas),
    member(B, Linhas),
    atom_length(A, TamanhoA),
    atom_length(B, TamanhoB),
    TamanhoA =\= TamanhoB,
    !.

celula_desconhecida(Lab) :-
    celula(Lab, _, Simbolo),
    \+ estado(Simbolo, _),
    !.

entrada_valida(Lab, Origem, Destino) :-
    \+ motivo_invalido(Lab, Origem, Destino, _).

% Regra principal

% Os três resultados não se sobrepõem. Na entrada inválida, o corte fica com o primeiro motivo;
% em sem_caminho, o corte é verde (a última cláusula falharia de qualquer jeito).
resolver(Lab, Origem, Destino, entrada_invalida(Motivo)) :-
    motivo_invalido(Lab, Origem, Destino, Motivo),
    !.
resolver(Lab, Origem, Destino, sem_caminho) :-
    entrada_valida(Lab, Origem, Destino),
    \+ alcancavel(Lab, Origem, Destino),
    !.
resolver(Lab, Origem, Destino, caminho_encontrado(Caminho)) :-
    entrada_valida(Lab, Origem, Destino),
    caminho_minimo(Lab, Origem, Destino, Caminho).
