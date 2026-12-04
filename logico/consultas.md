# Implementação lógica - Etapa 07

**Tag:** `P4-ETAPA-07`

A implementação em Prolog (SWI-Prolog) resolve o mesmo problema das outras versões: caminho mínimo em labirinto, com os mesmos 15 casos de `testes/casos.md` e o mesmo texto de saída.

| Arquivo | Conteúdo |
|---|---|
| `labirinto.pl` | Base de conhecimento: fatos (estados das células, direções e labirintos) e regras (célula, movimento, caminho, caminho mínimo, validação e resultado) |
| `casos.pl` | Os 15 casos como fatos, a saída esperada de cada um, a conferência e a impressão |

## Como executar

Executar os 15 casos (termina com código 0 se todos conferem, ou 1 se algum falha):

```
swipl -g main -t halt casos.pl
```

Abrir o interpretador com a base carregada, para fazer as consultas abaixo:

```
swipl casos.pl
```

## Como a solução foi pensada

Em vez de "que passos executar?", a pergunta foi "que relações precisam ser verdadeiras?":

- **Célula:** `celula(Lab, (L, C), Simbolo)` é verdadeira para cada célula da grade. Uma posição fora da grade não é provada, então os limites não são testados com aritmética.
- **Movimento:** `movimento(Lab, P, Q)` é verdadeira quando P e Q são livres e vizinhas. A ordem dos fatos `direcao/3` (cima, direita, baixo, esquerda) é a ordem em que o Prolog tenta os movimentos.
- **Caminho:** `caminho(Lab, Origem, Destino, Caminho)` é verdadeira quando a lista começa na origem, termina no destino, liga posições consecutivas por movimentos e não repete posição. As alternativas são exploradas pelo backtracking do Prolog.
- **Caminho mínimo:** `length(Caminho, N)` cria listas de 1, 2, 3, ... posições, e o primeiro caminho que cabe numa delas é mínimo, porque nenhuma lista menor deu certo. O corte fica com essa primeira resposta.
- **Validação:** cada motivo de rejeição é uma cláusula de `motivo_invalido/4`, na ordem da tabela 4.3 do README. A entrada é válida quando não se prova nenhum motivo (negação por falha).
- **Sem caminho:** quando `alcancavel/3` não é provado. Pela hipótese do mundo fechado, o que não se prova é falso.
- **Conferência:** um caso é aprovado quando o resultado obtido **unifica** com o esperado.

| Recurso | Onde aparece |
|---|---|
| Fatos | `estado/2`, `direcao/3`, `labirinto/2`, `caso/5`, `esperado/2` |
| Regras e relações | `celula`, `livre`, `bloqueada`, `vizinha`, `movimento`, `caminho`, `alcancavel`, `caminho_minimo`, `motivo_invalido`, `resolver`, `aprovado` |
| Variáveis lógicas e unificação | posições `(L, C)` desmontadas na cabeça das regras; `esperado(Id, Obtido)` confere o resultado por unificação |
| Recursão | `percurso/5` (o caminho) e `escrever_caminho/1` (a lista impressa) |
| Busca e backtracking | `caminho/4` tenta os quatro movimentos e volta atrás nos becos; `length/2` gera comprimentos crescentes |
| Corte | `caminho_minimo` (fica com o primeiro caminho), `resolver` (primeiro motivo e resultados exclusivos), `linhas_irregulares` e `celula_desconhecida` (cortes verdes) |
| Negação por falha | `fora_dos_limites`, `vazio`, `celula_desconhecida`, `entrada_valida`, `percurso` (`\+ member`) e o resultado `sem_caminho` |

## Consultas

As consultas abaixo foram executadas no SWI-Prolog com `swipl casos.pl`. Quando há mais de uma resposta, elas aparecem uma a uma ao pressionar `;`, e um `false.` depois da última só indica que não há mais respostas. O SWI-Prolog escreve as posições com espaço, como `(0, 0)`, e abrevia listas longas com `…`; pressionar `w` mostra a lista inteira.

### 1. Qual é o símbolo de uma célula?

```prolog
?- celula(exemplo, (1,2), S).
```

**Resultado esperado:** `S = ('.').`

**Explicação:** a posição `(1,2)` unifica com `(L, C)` na cabeça da regra, e o Prolog encontra a linha 1 e a coluna 2 do labirinto `exemplo`. O símbolo volta pela variável lógica `S`.

### 2. Uma parede é livre?

```prolog
?- livre(exemplo, (0,2)).
```

**Resultado esperado:** `false.`

**Explicação:** a célula `(0,2)` é `#`, e `estado('#', livre)` não é um fato. Como nada prova que ela é livre, a consulta falha.

### 3. Quais células são livres?

```prolog
?- livre(diagonal, P).
```

**Resultado esperado:** `P = (0,0) ;` e `P = (1,1).`

**Explicação:** com a posição sem valor, `celula/3` enumera todas as células da grade por backtracking, e só as que têm `.` passam. A mesma regra serve para testar uma posição e para listar as posições.

### 4. Para onde dá para ir a partir de uma posição?

```prolog
?- movimento(exemplo, (1,1), Q).
```

**Resultado esperado:** `Q = (0,1) ;` e `Q = (1,2).`

**Explicação:** o Prolog tenta os fatos `direcao/3` na ordem cima, direita, baixo, esquerda. Cima `(0,1)` e direita `(1,2)` são livres; baixo `(2,1)` e esquerda `(1,0)` são paredes e falham.

### 5. De onde dá para chegar a uma posição? (relação no sentido inverso)

```prolog
?- movimento(exemplo, P, (1,1)).
```

**Resultado esperado:** `P = (0,1) ;` e `P = (1,2).`

**Explicação:** a mesma relação da consulta 4, agora com o destino conhecido e a origem desconhecida. Isso funciona porque `movimento/3` começa por `livre(Lab, P)`, que gera os candidatos a P.

### 6. Uma coordenada negativa está fora dos limites?

```prolog
?- fora_dos_limites(dois_por_tres, (-1,0)).
```

**Resultado esperado:** `true.`

**Explicação:** negação por falha. Não existe célula `(-1,0)`, então `celula/3` falha e `\+` torna a consulta verdadeira.

### 7. Quais posições são alcançáveis a partir da origem?

```prolog
?- setof(D, C^caminho(exemplo, (0,0), D, C), Alcancaveis).
```

**Resultado esperado:** `Alcancaveis = [(0,0), (0,1), (1,1), (1,2), (1,3), (2,3), (3,0), (3,1), (3,2), (3,3), (3,4)].`

**Explicação:** com o destino desconhecido, `caminho/4` gera cada percurso possível e o destino em que ele termina. `setof` junta os destinos sem repetição. As células `(3,0)` a `(3,2)` são alcançáveis pela linha 3, mesmo fora do caminho mínimo até `(3,4)`.

### 8. Quantos caminhos mínimos existem?

```prolog
?- findall(C, (length(C, 5), caminho(aberto, (0,0), (2,2), C)), Caminhos), length(Caminhos, N).
```

**Resultado esperado:** `N = 6` (e `Caminhos` com os seis caminhos de 5 posições).

**Explicação:** `length(C, 5)` fixa listas de 5 posições (4 movimentos), e o backtracking encontra todos os caminhos com esse tamanho. Isso confirma a observação do README: a grade 3 x 3 sem paredes tem seis caminhos mínimos entre cantos opostos.

### 9. Qual é o caminho mínimo e quantos movimentos ele tem?

```prolog
?- caminho_minimo(exemplo, (0,0), (3,4), C), movimentos(C, M).
```

**Resultado esperado:** `C = [(0,0), (0,1), (1,1), (1,2), (1,3), (2,3), (3,3), (3,4)], M = 7.`

**Explicação:** as listas de 1 a 7 posições não formam caminho; a primeira que forma tem 8 posições, e por isso é mínima. O corte impede que o backtracking devolva caminhos mais longos. `movimentos/2` é o número de posições menos 1.

### 10. O que acontece quando o destino é inalcançável?

```prolog
?- resolver(dividido, (0,0), (2,2), R).
```

**Resultado esperado:** `R = sem_caminho.`

**Explicação:** a entrada é válida (nenhum `motivo_invalido` é provado), mas `alcancavel/3` também não é provado, porque a linha 1 é toda parede. Pela hipótese do mundo fechado, o que não se prova é falso: não existe caminho.

### 11. Quais são todos os problemas de uma entrada inválida?

```prolog
?- motivo_invalido(defeituoso, (5,5), (0,0), M).
```

**Resultado esperado:** `M = 'Linhas irregulares' ;`, `M = 'Célula desconhecida' ;` e `M = 'Origem fora dos limites'`.

**Explicação:** o labirinto `['..', '.x.']` tem linhas de tamanhos diferentes e o símbolo `x`, e a origem `(5,5)` não existe. Cada motivo é uma cláusula, e o backtracking passa por todas as que são verdadeiras.

### 12. E qual motivo o resolver informa?

```prolog
?- resolver(defeituoso, (5,5), (0,0), R).
```

**Resultado esperado:** `R = entrada_invalida('Linhas irregulares').`

**Explicação:** a mesma entrada da consulta 11, mas o corte em `resolver/4` fica só com o primeiro motivo provado, na ordem da tabela 4.3, como nas outras versões. As consultas 11 e 12 juntas mostram o efeito do corte.

### 13. Quais casos de teste não têm caminho?

```prolog
?- caso(Id, _, Lab, Origem, Destino), resolver(Lab, Origem, Destino, sem_caminho).
```

**Resultado esperado:** `Id = 'CN-09' ;`, `Id = 'CN-10' ;` e `Id = 'CL-03'` (com os respectivos labirintos e posições).

**Explicação:** aqui o resultado `sem_caminho` é dado, e o Prolog procura entre os fatos `caso/5` quais o satisfazem. `CI-01` não aparece porque `sem_caminho` exige uma entrada válida.

### 14. Quais casos conferem com testes/casos.md?

```prolog
?- aprovado(Id).
```

**Resultado esperado:** os 15 identificadores, de `Id = 'CN-01'` a `Id = 'CI-02'`, um a cada `;`.

**Explicação:** `aprovado/1` resolve cada caso e confere o resultado com `esperado/2` por unificação: se os dois termos unificam, o caso foi aprovado.
