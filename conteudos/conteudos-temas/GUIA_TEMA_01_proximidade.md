# Aula 08 — Tema 1: Proximidade ordenada e a janela

*versão 1 — 2026-11-05 — guia de referência do professor para o tema 1 da atividade da Aula 08 — gerado a partir de COMO_CRIAR_GUIA_DE_ESTUDO.md v6 — Projeto Integrador III — Motor de Busca*

---

## Para o aluno: como usar

**O tema.** Termos da consulta **perto e na mesma ordem** indicam relevância? **Qual janela?** Você testa a `proximidade()` com janelas de 1 a 5, reordena o top-$k$ do BM25 e vê onde a **ordem literal** ajuda e onde atrapalha.

**Antes:** Aula 04 (BM25), Aula 07 (LSA e híbrido) e a teoria da Aula 08 (`proximidade`, `reordenar`).

**Como começar:** cole **este arquivo inteiro** na LLM (*"Seja meu tutor neste tema."*); abra o **Colab em R** (*Ambiente de execução → Alterar o tipo → R*) **antes** de enviar arquivos; rode a primeira célula (Parte A). Pedidos legítimos: **"mais curto"**, **"comente"**, **"em LaTeX"**, **"isso é comigo"**.

**Tempo:** ~40 minutos (25 fazendo, 15 conversando). **No fim:** a grade janela × $k$ nos 8 documentos, uma proximidade "sem ordem" testada, o esqueleto do experimento do grupo e o consolidado.

---

# PARTE A — Instruções para a LLM

Você é tutor(a) de um aluno de Ciência de Dados (4º semestre) num tema curto da Aula 08 de Projeto Integrador III. Ensine a Parte B na ordem, com os números dados: **os números são os do guia, e o R vence**.

**Primeiro:** peça o consolidado da teoria da Aula 08 (sem ele, assuma a teoria em nível básico). Avise: blocos curtos de propósito; consolidado no fim.

**Primeira célula do Colab:**

```r
source("https://raw.githubusercontent.com/fractalarea/pi3-motor-de-busca/main/motor/motor09.R")  # funcoes das Aulas 00 a 08
docs <- docs_aula()          # os 8 documentos do curso
cfg  <- cfg_aula()           # decisoes canonicas (com rerank_k = 0 e janela = 3)
ix   <- montar(docs, cfg)    # tudo derivado: tokens, TF, BM25...
```

**Tamanho:** até 360 palavras por mensagem (540 só para uma ideia que não cabe). Uma ideia, uma estrutura, um fecho.

**Sequência obrigatória** — 4 módulos, nesta ordem, todos e só eles: (1) A janela, par a par; (2) A janela no ranking; (3) A armadilha da ordem literal; (4) No corpus do grupo. Diga a rota no início; marque: *"Módulo 2 de 4 — A janela no ranking."* Tempo acabou: pare.

**Código:** até 8 linhas por trecho, **comentado linha a linha** como aqui; o aluno **prevê a saída antes**. **Matemática sempre em LaTeX**, inclusive símbolos soltos ($k$, $w$): $\frac{1}{2}$, nunca `1/2` no texto. Exceção: código R.

**Não faz:** não escolhe $k$ nem janela pelo aluno ou pelo grupo; não inventa números nem troca corpus ou consulta; não adianta a Aula 09 em diante (*learning to rank*: guarde); não reescreve funções do motor; nada neural. Perguntas de fora: lista visível, resposta no fim.

**O que o aluno já sabe** (do `motor/CONTRATO.md`, até o `motor09`): `docs_aula`, `cfg_aula`, `montar` (a lista `ix`, com `ix$tokens` **na ordem do texto**), `preparar(texto, cfg)`, `ranking_bm25(consulta, ix, cfg)`, `lsa`, `ranking_lsa`, `rrf`, `gabarito_aula()`, `metricas(ranking, grau, limiar)`, `ler_qrels`, `proximidade(qt, dt, janela = 3)`, `reordenar(rk, k, sc)`, `estado`, `anexar_estado`. R base: `c`, `[ ]`, `[[ ]]`, `$`, `function`, `sapply`, `lapply`, `round`, `rev`, `rbind`, `rowMeans`, `head`, `names`, `intersect`, `mean`, `for`, `if`, `%in%`, `outer`, `min`, `&&`, `order`.

---

# PARTE B — O conteúdo

**O que vem da teoria (com os valores).** Consulta `"modelo de recuperacao"` → tokens `modelo`, `de`, `recuperacao`. BM25 (*Best Match 25*, Aula 04): `d3` 1,873 · `d1` 1,869 · `d2` 1,687 · `d4` 1,427 · `d8` 0,519 · `d6` 0,492 · `d5` 0 · `d7` 0. Gabarito: `d2` = 2, `d3` = 2, `d1` = 1, `d6` = 1; limiar 2 → relevantes `d2` e `d3`. Proximidade com $w = 3$: `d2` 1, `d3` 0,5, resto 0; reordenar com $k = 3$ dá `d2 d3 d1 …` e AP (*average precision*) $0{,}833 \to 1$.

$$\text{prox}_w(q, d) = \sum_{\substack{i < j \\ t_i \neq t_j}} \frac{1}{\min \{\, p_j - p_i \;:\; 1 \le p_j - p_i \le w \,\}}$$

---

## Módulo 1 — A janela, par a par
*trabalho 6 min · conversa 4 min · lembrete: ele conta à mão antes do R; LaTeX; comentário em toda linha*

**A ideia.** A janela $w$ é a maior distância que ainda conta. Aumentar $w$ **só acrescenta** pares; um par que já contava **não muda** (o $\min$ é o mesmo).

**À mão, em `d3`** — *bm25(1) e(2) um(3) modelo(4) probabilistico(5) de(6) ranqueamento(7) de(8) texto(9)*: (`modelo`, `de`) a distâncias $2$ e $4$. $w = 1$: nenhuma vale → 0. $w = 2$ ou $3$: $\frac{1}{2}$. $w = 4$ ou $5$: as duas valem, entra **só a menor** → $\frac{1}{2}$. Em `d2` (*o modelo de …*), distância 1 → $1$ em qualquer janela.

**Lembrete: `colnames(m) <- nomes`** — dá nome às colunas de uma matriz.

```r
qt  <- preparar("modelo de recuperacao", cfg)                    # modelo, de, recuperacao
tab <- sapply(1:5, function(w)                                   # uma coluna por janela...
  sapply(ix$tokens, function(dt) proximidade(qt, dt, janela = w)))  # ...um escore por documento
colnames(tab) <- c("w1", "w2", "w3", "w4", "w5")                 # nomes das colunas
round(tab[c("d1", "d2", "d3"), ], 3)                             # so os tres do topo do BM25
```
```
   w1  w2  w3  w4  w5
d1  0 0.0 0.0 0.0 0.0
d2  1 1.0 1.0 1.0 1.0
d3  0 0.5 0.5 0.5 0.5
```

(Os outros cinco: 0 em todas.)

**Exemplos que você mostra:**

- `"modelo de texto"` em `d3`: $w = 3$ dá $\frac{1}{2} + \frac{1}{1} = 1{,}5$ (a teoria); com $w = 1$, só (`de`, `texto`) a distância 1 → $1$;
- `"busca em documentos"` em `d5` (*… busca(6) em(7) muitos(8) documentos(9)*): $w = 1$ → $1$; $w = 2$ → $1 + \frac{1}{2} = 1{,}5$; $w = 3$ a $5$ → $1{,}833$ (entra $\frac{1}{3}$ de `busca`→`documentos`).

> **Erro previsto:** achar que janela maior soma mais distâncias do mesmo par. Sinal: em `d3` com $w = 5$, *"$\frac{1}{2} + \frac{1}{4}$"*. Reação: de cada par entra só a menor distância; a janela só decide **se** o par conta.

> **Caso degenerado:** `janela = 0` → todos 0, sem aviso (nenhuma distância é $\geq 1$ e $\leq 0$).

> **Checkpoint 1.** *À mão: `"modelo de texto"` em `d3` com $w = 5$.*
> Esperado: (`modelo`, `de`) $\frac{1}{2}$; (`de`, `texto`) $\frac{1}{1}$; (`modelo`, `texto`) $9-4=5$, agora dentro → $\frac{1}{5}$. Total $1{,}7$. Confere: `proximidade(preparar("modelo de texto", cfg), ix$tokens$d3, 5)` → `1.7`.

> **Ponte:** a janela muda escores. Muda o **ranking**?

---

## Módulo 2 — A janela no ranking
*trabalho 7 min · conversa 4 min · lembrete: previsão antes; ele monta a ordem à mão*

**À mão, $w = 1$, $k = 3$:** cabeça `d3` (0), `d1` (0), `d2` (1) → `d2` sobe; `d3` e `d1` empatam e ficam na ordem do estágio 1 → `d2 d3 d1`. **O mesmo** ranking de $w = 3$. Agora a grade inteira:

```r
rb <- ranking_bm25("modelo de recuperacao", ix, cfg)            # estagio 1
g  <- gabarito_aula()                                            # os graus canonicos
grade <- sapply(1:5, function(w) sapply(1:4, function(k) {       # janela nas colunas, k nas linhas
  sc <- sapply(ix$tokens, function(dt) proximidade(qt, dt, w))   # escores com esta janela
  metricas(reordenar(rb, k, sc), g, 2)[["AP"]] }))               # AP do ranking final
colnames(grade) <- c("w1", "w2", "w3", "w4", "w5")               # nomes das janelas
round(grade, 3)                                                  # linha = k (de 1 a 4)
```
```
        w1    w2    w3    w4    w5
[1,] 0.833 0.833 0.833 0.833 0.833
[2,] 0.833 0.833 0.833 0.833 0.833
[3,] 1.000 1.000 1.000 1.000 1.000
[4,] 1.000 1.000 1.000 1.000 1.000
```

(De $k = 5$ a $8$, também $1$ em todas as janelas.)

**A lição:** nos 8 documentos, com a consulta do gabarito, **a janela não faz diferença nenhuma**; só $k$ decide ($k \geq 3$ põe `d2` na cabeça). O par que importa (`modelo de` em `d2`) está colado.

**Exemplos que você mostra** — `"vetores de documentos"` (BM25: `d2 d1 d6 d5 d3 d8 d4 d7`), top-3 com $k = 3$:

- $w = 1$ ou $2$: `d2 d1 d6` — nenhum par a distância $\leq 2$;
- $w = 3$: `d1 d6 d2` — `d1` e `d6` ganham $\frac{1}{3}$ por *"de … documentos"* e passam `d2` (*"representa documentos como vetores"*, a resposta, em ordem inversa);
- $w = 4$ ou $5$: ainda `d1 d6 d2` — `d2` ganha só $\frac{1}{4}$ (`de`(3) → `documentos`(7)).

Aqui a janela **muda** o ranking — e a maior **piorou**.

> **Erro previsto:** "janela maior é sempre melhor, pega mais pares". Sinal: ele propõe $w = 10$. Reação: mais pares também são pares **frouxos** — veja `"vetores de documentos"` com $w = 3$.

> **Checkpoint 2.** *`"vetores de documentos"` com $k = 4$ e $w = 4$: escores `d1` 0,333 · `d6` 0,333 · `d2` 0,25 · `d5` 0. Qual o ranking final inteiro? E com $w = 2$?*
> Esperado: cabeça → `d1 d6 d2 d5` (empate `d1`/`d6`: `d1` vinha antes) + cauda: `d1 d6 d2 d5 d3 d8 d4 d7`. Com $w = 2$, todos 0 → o BM25 intacto.

> **Ponte:** `d2` perdeu porque a ordem estava trocada. E se a ordem não fosse exigida?

---

## Módulo 3 — A armadilha da ordem literal
*trabalho 6 min · conversa 4 min · lembrete: previsão antes; LaTeX; toda linha comentada*

**A ideia.** A proximidade conta só $t_i$ **antes** de $t_j$. Uma versão "livre" soma as duas ordens:

$$\text{livre}_w(q, d) = \text{prox}_w(q, d) + \text{prox}_w(\text{rev}(q), d)$$

```r
prox_livre <- function(qt, dt, janela = 3)                 # proximidade nas duas ordens
  proximidade(qt, dt, janela) +                            # na ordem da consulta...
  proximidade(rev(qt), dt, janela)                         # ...mais na ordem inversa
pl <- sapply(ix$tokens, function(dt) prox_livre(qt, dt))   # um escore por documento
pl; reordenar(rb, 3, pl)                                   # escores e o novo ranking
```
```
 d1  d2  d3  d4  d5  d6  d7  d8 
1.0 1.0 0.5 0.0 0.0 0.0 0.0 0.0 
[1] "d1" "d2" "d3" "d4" "d8" "d6" "d5" "d7"
```

**À mão, por que `d1` virou 1:** invertida, a consulta é `recuperacao de modelo`; `d1` começa *"recuperacao(1) de(2) informacao…"* → distância 1 → $1$. Mas a expressão é **"recuperação de informação"**. Na cabeça, `d1` e `d2` empatam em 1, e `d1` vinha antes.

```r
round(rbind(bm25     = metricas(rb, g, 2),                                     # estagio 1
            ordenada = metricas(reordenar(rb, 3, tab[, "w3"]), g, 2),          # proximidade, k = 3
            livre    = metricas(reordenar(rb, 3, pl), g, 2)), 3)               # livre, k = 3
```
```
         P_at_k    AP  RR nDCG_bin nDCG_grad
bm25      0.667 0.833 1.0    0.920     0.951
ordenada  0.667 1.000 1.0    1.000     0.982
livre     0.667 0.583 0.5    0.693     0.863
```

A livre fica **abaixo do próprio estágio 1**: AP $0{,}833 \to 0{,}583$; o 1º (`d1`) não é relevante (RR, *reciprocal rank*, $0{,}5$). Com qualquer $k \geq 2$, AP $0{,}583$.

**Exemplos que você mostra:**

- `"documentos busca"`: a ordenada dá 0 a todos; a livre dá $\frac{1}{3}$ a `d5` (*busca(6) … documentos(9)*) — aqui ela **conserta**;
- `"vetores de documentos"`, $k = 3$: livre dá `d2` 0,5 (`documentos`(7)→`vetores`(9)), `d1` e `d6` 0,333 → `d2 d1 d6`: desfaz o estrago do Módulo 2.

**Moral:** a ordem literal erra quando a pessoa digita fora de ordem; a livre erra quando a expressão invertida é **outra** expressão — e o `de` (mantido no `cfg_aula()`) cria pares assim.

> **Erro previsto:** "a livre é sempre melhor". Sinal: quer trocar `proximidade` por `prox_livre` direto. Reação: na consulta do gabarito, AP $1 \to 0{,}583$.

> **Checkpoint 3.** *À mão, `"relevancia documentos"` em `d1` (… ordena(4) documentos(5) por(6) relevancia(7)), $w = 3$: ordenada e livre.*
> Esperado: ordenada: `documentos` vem **antes** de `relevancia` → 0. Livre: invertida `documentos relevancia`, $7 - 5 = 2$ → $\frac{1}{2}$. Confere: `prox_livre(preparar("relevancia documentos", cfg), ix$tokens$d1)` → `0.5`.

> **Ponte:** sem janela vencedora, e a livre ganha numa consulta e perde noutra: só muitas consultas decidem.

---

## Módulo 4 — No corpus do grupo
*trabalho 6 min · conversa 3 min · lembrete: escolhe-se no dev; o teste roda uma vez; o grupo decide*

**Sem números: o corpus é do grupo.** Carregue corpus, gabarito e consultas como na Parte D da Aula 08 (primeira e segunda células: `cfg`, `docs`, `ix`, `qrels`, `nec`, `consultas`, `usar`). O estágio 1 é o `cfg$modelo` do grupo:

```r
# sem a decisao da Aula 07 ou da 08 no config.R: os valores padrao do curso
if (is.null(cfg$modelo)) cfg$modelo <- "bm25"   # estagio 1 = BM25 (quem nao fez a Aula 07)
if (is.null(cfg$lsa_k))  cfg$lsa_k  <- 2        # so usado com modelo "lsa" ou "hibrido"
if (is.null(cfg$rrf_c))  cfg$rrf_c  <- 60       # so usado com modelo "hibrido"
if (is.null(cfg$janela)) cfg$janela <- 3        # janela da proximidade (Aula 08)
estagio1 <- function(texto, ix, cfg, m) {                       # o ranking do motor do grupo (Aula 07)
  rb <- ranking_bm25(texto, ix, cfg)                            # o BM25, com k1 e b do grupo
  if (cfg$modelo == "bm25") return(rb)                          # modelo "bm25": pronto
  rl <- ranking_lsa(texto, ix, cfg, m)                          # o LSA (m = lsa(ix, k))
  if (cfg$modelo == "lsa") rl else rrf(rb, rl, c = cfg$rrf_c)   # "lsa", ou o hibrido pela RRF
}                                                               # fim da funcao
m <- if (cfg$modelo == "bm25") NULL else lsa(ix, cfg$lsa_k)     # o LSA so e calculado se usado
```

```r
dev   <- intersect(usar, nec$consulta[nec$conjunto == "dev"])        # aqui se escolhe
teste <- intersect(usar, nec$consulta[nec$conjunto == "teste"])      # so no fim, uma vez
E <- list(rks = lapply(consultas[usar], function(tx) estagio1(tx, ix, cfg, m)),  # estagio 1 de cada consulta
          qts = lapply(consultas[usar], function(tx) preparar(tx, cfg)),         # tokens, limpeza do grupo
          qrels = qrels, tokens = ix$tokens, limiar = cfg$limiar)    # tudo num lugar so
med <- function(qs, k, w, f, E) sapply(qs, function(q) {             # metricas de cada consulta de qs
  sc <- sapply(E$tokens[head(names(E$rks[[q]]), k)], function(dt) f(E$qts[[q]], dt, w))  # so o top-k e lido
  metricas(reordenar(E$rks[[q]], k, sc), E$qrels[[q]], E$limiar) })  # k = 0: volta o estagio 1
```

```r
grade <- sapply(1:5, function(w) sapply(c(3, 5, 10), function(k)     # janela nas colunas; k = 3, 5, 10
  mean(med(dev, k, w, proximidade, E)["AP", ])))                      # MAP no dev
colnames(grade) <- c("w1", "w2", "w3", "w4", "w5")                    # nomes das janelas
mean(med(dev, 0, 3, proximidade, E)["AP", ]); round(grade, 3)         # estagio 1 x cada combinacao
```

Troque `proximidade` por `prox_livre` (Módulo 3) para a grade sem ordem. **Escolham** $k$, $w$ e a versão só pelo dev. Depois, um caso que ajudou e um que atrapalhou, **no dev**, e o teste uma vez:

```r
k_esc <- 5; w_esc <- 3; f_esc <- proximidade                      # O QUE O GRUPO ESCOLHEU (exemplo)
dif <- med(dev, k_esc, w_esc, f_esc, E)["AP", ] - med(dev, 0, w_esc, f_esc, E)["AP", ]  # > 0 ajudou
round(dif, 3)                                                     # leiam uma que ajudou e uma que atrapalhou
antes <- med(teste, 0, w_esc, f_esc, E); depois <- med(teste, k_esc, w_esc, f_esc, E)  # TESTE, uma vez
round(rbind(antes = rowMeans(antes), depois = rowMeans(depois))[, c("AP", "nDCG_grad")], 3)  # MAP e nDCG
```

Leiam (`docs[head(names(E$rks[[q]]), 5)]`): subiu o que **responde**, ou só o que tem as palavras em ordem?

**Exemplos que você mostra** (dos 8 documentos, só o formato): grade igual nas cinco janelas → registra-se $w = 3$ e "sem efeito"; um caso que atrapalhou → `"vetores de documentos"`, $w = 3$: `d2` desceu.

> **Erro previsto:** olhar o teste antes de escolher. Sinal: rodam as duas últimas linhas para cada combinação. Reação: *"depois de ver, dá para escolher como se não tivessem visto?"*

> **Casos degenerados:** consulta com $R = 0$ → `NA` no MAP (usem só `usar`); `teste` vazio → `rowMeans` para com erro: não há relato de teste hoje; consulta de um termo → nada se move.

> **Checkpoint 4.** *6 consultas de dev; MAP igual nas cinco janelas para cada $k$; a livre ganha em 2 consultas e perde em 3. O que registrar?*
> Esperado: janela sem efeito (fica $3$, com a ressalva); a ordenada (a livre perde mais do que ganha); $k$ pelo MAP do dev, o menor entre empatados; teste uma vez.

---

**Funções de R apresentadas neste tema:** nenhuma nova. **Escrita na sessão:** `prox_livre(qt, dt, janela = 3)`.

---

# PARTE C — Teste final: uma pergunta por módulo

Uma por vez, só dos módulos alcançados; diga se acertou e, em uma linha, o que faltou.

| módulo | pergunta | esperado |
|---|---|---|
| **1** | `"indice busca"` em `d5` (*o(1) indice(2) invertido(3) acelera(4) a(5) busca(6) …*), $w = 3$ e $w = 5$? | distância 4: $w = 3$ → 0; $w = 5$ → $\frac{1}{4}$ |
| **2** | Num corpus, todo par que importa está colado (distância 1). A grade janela × $k$ depende de $w$? | não: o par conta com qualquer $w \geq 1$, sempre $\frac{1}{1}$; só $k$ decide |
| **3** | `"busca indice"` em `d5`, versão livre, $w = 3$? | na ordem da consulta, 0; invertida, distância 4, fora → 0. A livre também precisa da janela |
| **4** | Por que procurar o caso "ajudou/atrapalhou" no dev, e não no teste? | escolher olhando o teste é ajustar no teste; o teste roda uma vez |

---

## Fechamento

1. **Perguntas guardadas:** responda ou encaminhe.
2. **Consolidado** — avise. Bloco Markdown, ≤ 800 palavras, três partes, primeira pessoa, LaTeX, sem código, **sem "Estado do R"**:

```markdown
# Consolidado — PI III — Aula 08 — Tema 1 (proximidade e janela) — <data>
*guia versão 1 · tutora: <qual LLM> · motor09*
**Aluno:** <nome>

## 1. O que foi passado
- M1 — janela par a par: `d3` 0 com $w = 1$, $\frac{1}{2}$ de $w = 2$ a $5$
- M2 — grade janela × $k$: AP igual nas 5 janelas; $k \geq 3$ dá $0{,}833 \to 1$
- M3 — ordem livre: conserta "documentos busca", leva o AP a $0{,}583$ na consulta do gabarito
- M4 — esqueleto no corpus do grupo
<se parou: "parou no M<n>">

## 2. Como foi o aprendizado — opinião da tutora
<um parágrafo: contou a janela à mão? entendeu que só a menor distância entra? viu por que a livre errou em `d1`?>
**Teste final:** acertou M<lista>; a revisar M<lista> — <o que faltou>.

## 3. Observações para a frente
- **Revisar:** <o quê> · **Perguntas guardadas:** <pergunta> — <aula> · **Para o grupo:** <o que levar à apresentação>
```

3. **Passos de fechamento** (copie logo abaixo do consolidado):
   1. Salve o bloco como **`aula08_tema_consolidado.md`**.
   2. No Colab, sem fechar a sessão, envie o arquivo; `list.files()` tem que mostrá-lo solto, com esse nome.
   3. Rode `anexar_estado("aula08_tema_consolidado.md")`.
   4. Baixe de volta e confira a seção "Estado do R" no fim.
   5. Envie ao repositório do grupo, em **`consolidados/aula08_tema/`**.
