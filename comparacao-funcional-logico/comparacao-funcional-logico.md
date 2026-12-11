# Comparação entre funcional e lógico - Etapa 08

**Tag:** `P4-ETAPA-08`

Comparação entre a versão funcional, em Haskell (funcional/), e a lógica, em Prolog (logico/). As duas resolvem o mesmo problema, executam os mesmos 15 casos e imprimem o mesmo texto (15 de 15). O que muda é a forma de pensar: em Haskell, a pergunta foi "que transformações levam a entrada ao resultado?"; em Prolog, foi "que relações precisam ser verdadeiras?".

## Aspectos

| Aspecto | Funcional (Haskell) | Lógico (Prolog) |
|---|---|---|
| Representação | A grade é convertida no conjunto das posições livres (type Labirinto = Set.Set Posicao). O resultado é um tipo com três construtores (data Resultado), e a validação devolve Either String Labirinto. | A grade fica como fato, labirinto(Nome, Linhas), e é consultada direto por celula/3. Símbolos e direções também são fatos (estado/2 e direcao/3). O resultado é um termo, sem tipo declarado. |
| Controle | O programador define a ordem: resolverLabirinto chama validarEntrada, depois buscarCaminho, e o case decide o resultado. | O programador define relações (resolver/4 tem uma cláusula por resultado), e o motor do Prolog escolhe a ordem por unificação e backtracking. O programador só interfere pela ordem das cláusulas e pelo corte. |
| Busca | BFS explícita: buscar mantém a fila e o conjunto de posições ainda não visitadas, e cada posição entra na fila uma única vez. | caminho/4 só diz o que é um caminho; o backtracking tenta os movimentos e volta nos becos. O mínimo vem de length/2, que testa listas de 1, 2, 3, ... posições. |
| Recursão | buscar é recursiva de cauda, com a fila e o conjunto como acumuladores. Os outros laços são funções de alta ordem (all, filter, map, foldr). | percurso/5 é recursiva, com a lista de visitadas como acumulador, e escrever_caminho/1 percorre a lista. As repetições usam between, forall e findall. |
| Determinismo | Tudo é determinístico: a mesma entrada dá sempre um único resultado. | Várias relações têm várias respostas. O corte deixa caminho_minimo e resolver com uma só. |

## 1. Representação

Em Haskell, o tipo diz o que existe: a Posicao é uma tupla, o labirinto é um Set e um Resultado só pode ser um dos três construtores. Uma posição fora da grade não está no Set, então nunca há acesso inválido. Em Prolog, o problema é descrito como está: os labirintos são fatos com as linhas originais, e uma posição fora da grade é só uma célula que não se prova (fora_dos_limites usa negação por falha, sem comparar limites).

## 2. Controle

No funcional, o controle é do programador. Em validarEntrada, as 7 guardas são testadas de cima para baixo, e a busca avança porque buscar chama a si mesma com a fila nova. No lógico, o controle é do motor de inferência. resolver/4 descreve as três situações, e o Prolog tenta as cláusulas em ordem. O programador só ajusta o caminho da prova: a ordem dos fatos direcao/3 dá a ordem dos movimentos, livre(Lab, P) vem primeiro em movimento/3 para a consulta funcionar com P sem valor, e o corte em resolver fica com o primeiro motivo.

## 3. Busca

Em Haskell, a busca é um algoritmo escrito à mão: a BFS explora em camadas, e o primeiro caminho que chega ao destino é mínimo. Em Prolog, a busca já vem da linguagem: basta definir caminho/4, e o backtracking faz uma busca em profundidade sobre todos os caminhos sem repetição. A diferença aparece no custo, fora dos 15 casos (que rodam em 0,03 s no Prolog). Numa grade aberta, do canto (0,0) ao canto oposto, o Prolog levou 0,56 s com lado 8, 3,4 s com lado 9 e 23 s com lado 10. A BFS em Haskell faz lado 50 em 0,012 s e lado 400 em 0,8 s. Quando não há caminho, é pior: com o destino cercado, o Prolog levou 14 s numa grade 6 × 6 e passou de 60 s na 7 × 7, porque precisa provar que nenhum caminho existe. Isso não é limite do Prolog, e sim da modelagem escolhida: uma BFS com fila também pode ser escrita em Prolog, mas perderia a definição declarativa de caminho.

## 4. Recursão

Nas duas versões, a recursão substitui os laços. Em Haskell, buscar tem um caso base (fila vazia dá Nothing, destino alcançado dá o caminho) e um passo de cauda com acumuladores novos a cada chamada, sem nada mudar de valor. Em Prolog, percurso/5 tem o caso base percurso(_, Destino, Destino, _, []) e o passo que escolhe um movimento e continua. A diferença é que, em Prolog, a recursão também volta atrás: se o passo falha, o Prolog desfaz a escolha e tenta outro movimento.

## 5. Determinismo

Em Haskell, nada produz várias respostas. No caso CN-02, existem seis caminhos mínimos, e a BFS devolve só o primeiro, pela ordem de vizinhas. Em Prolog, são determinísticos os fatos consultados com tudo conhecido, movimentos/2, os cortes verdes de linhas_irregulares e celula_desconhecida, caminho_minimo e resolver. Podem produzir várias soluções celula/3, livre/2, movimento/3, caminho/4, alcancavel/3 e motivo_invalido/4. As consultas de consultas.md mostram isso: a consulta 8 encontra os seis caminhos mínimos do CN-02, e a consulta 11 mostra os três motivos de uma entrada, enquanto resolver (consulta 12) informa só o primeiro.

## 6. Legibilidade

O Prolog expressa melhor as definições do problema: movimento/3 é quase a frase "P e Q são livres e vizinhas", cada motivo de rejeição é uma cláusula de motivo_invalido/4, e sem_caminho é "não é alcançável". O Haskell expressa melhor o procedimento e as garantias: a ordem dos 7 motivos fica visível nas guardas, a BFS mostra por que o caminho é mínimo, e a assinatura de cada função diz o que ela recebe e devolve. Em Prolog, os cortes exigem atenção: resolver e caminho_minimo só funcionam por causa deles, e isso não aparece na leitura das relações.

## 7. Manutenção

Para mudanças nas regras do problema, as duas são fáceis: uma nova direção é um fato em direcao/3 ou um item na lista de vizinhas, e um novo motivo é uma cláusula em motivo_invalido/4 ou uma guarda em validarEntrada. Para perguntas novas, o Prolog ganha: listar as posições alcançáveis ou contar os caminhos mínimos foram só consultas (7 e 8), sem mudar o código; em Haskell, cada pergunta seria uma função nova. Para mudar o algoritmo ou o desempenho (labirintos grandes, movimentos com custo), o Haskell ganha, porque a busca está escrita explicitamente. O Haskell também confere tipos ao compilar (com -Wall -Werror), enquanto em Prolog um erro de digitação costuma só fazer a consulta responder false.

## 8. Expressividade

A programação funcional foi mais expressiva para transformar dados: a lista por compreensão em posicoesLivres monta o conjunto de livres, textoCaminho é uma composição (intercalate e map), e vizinhasLivres é um filter composto com vizinhas. Também foi mais expressiva para garantir os três resultados com tipos. A programação lógica foi mais expressiva para perguntar: a mesma relação responde em vários sentidos (movimento/3 diz para onde se vai e de onde se chega, nas consultas 4 e 5), uma consulta enumera todas as soluções (setof e findall), a negação por falha define fora dos limites e sem caminho, e a conferência dos casos é uma unificação (aprovado/1).

## 9. Conclusão

Nenhum dos dois é melhor em tudo. O funcional tem vantagem quando o problema é um processo bem definido sobre dados: busca eficiente, controle sobre o custo, tipos que impedem estados inválidos e resultado único e previsível. A desvantagem é que cada pergunta nova exige uma função nova, e o algoritmo precisa ser escrito inteiro. O lógico tem vantagem quando o problema é descrever o que vale e fazer perguntas sobre isso: a busca vem do backtracking, as relações funcionam em mais de um sentido e todas as soluções ficam disponíveis. A desvantagem é o custo, que depende de como o motor percorre as regras (exponencial nesta modelagem), e a necessidade de cortes para ter uma só resposta. Neste projeto, Prolog descreveu melhor o que é um caminho, e Haskell encontrou melhor o caminho mínimo.