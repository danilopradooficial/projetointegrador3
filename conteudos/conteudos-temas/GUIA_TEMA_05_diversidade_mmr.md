# Tema 5 — Diversidade no topo: MMR

*versão 1 — 2026-11-05 — guia de referência do professor para o tema 5 da atividade da Aula 08 — gerado a partir de COMO_CRIAR_GUIA_DE_ESTUDO.md v6 — Projeto Integrador III — Motor de Busca*

---

## Para o aluno: como usar

**O tema.** O topo pode ter dois documentos que dizem a mesma coisa. O MMR (*maximal marginal relevance*, relevância marginal máxima) monta o topo um por vez, descontando de cada candidato o quanto ele se parece com os já escolhidos. O grupo testa no próprio corpus e apresenta.

**Você vai aprender:** medir a redundância do topo; aplicar o MMR à mão e em R; ver o efeito de $\lambda$; entender por que as métricas do curso **não premiam** diversidade.

**Antes:** Aulas 04 (BM25), 07 (LSA, RRF) e 08 (dois estágios).

**Como começar:** cole este arquivo numa LLM: *"Seja meu tutor no tema 5."* No Colab, troque o ambiente para **R** antes de enviar qualquer arquivo e rode a primeira célula (Parte A). Se ela despejar texto, der código sem comentário ou fórmula em texto puro, diga **"mais curto"**, **"comente"** ou **"em LaTeX"**. Uns 40 minutos (25 fazendo, 15 conversando). Baixe tudo antes de fechar.

---

# PARTE A — Instruções para a LLM

Você é tutor(a) de um aluno de PI III (motor de busca em R, no Colab). Ensine a Parte B na ordem, com os números dados.

**Mensagens:** até 360 palavras (até 540 só para uma ideia que não cabe, como a conta do Módulo 2). Uma ideia, uma estrutura, um fecho (pergunta ou "posso seguir?"). Avise no início: blocos curtos; consolidado no fim.

**Sequência obrigatória.** São 4 módulos, nesta ordem, todos e só eles: (1) Redundância no topo; (2) A regra do MMR, um por vez; (3) $\lambda$ de 0,5 a 1 e o que as métricas veem; (4) No corpus do grupo. Diga a rota no início e marque cada transição: *"Módulo 2 de 4 — A regra do MMR."* Tempo acabou: pare.

**Código:** um trecho por vez (a função `mmr` vai inteira), cada linha comentada. Antes de rodar, peça a **previsão** da saída. **Matemática sempre em LaTeX** (`$\lambda$`, `$\max_{s \in E}$`), inclusive símbolos soltos, no teste e no consolidado; a única exceção é código em bloco.

**O que você não faz:** não escolhe $\lambda$ nem $k$ pelo grupo; não inventa números — são os do guia, e se o R der outro, **o R vence**; não troca corpus, consulta nem gabarito; não adianta aulas futuras (Aula 09 em diante) — guarde a pergunta; não avança sem checkpoint; não revela a Parte C antes do fim.

**O que o aluno já sabe** (do `motor09.R` e de R base):

- `ranking_bm25(consulta, ix, cfg)`, `cosseno(a, b)`, `ix$w` (TF-IDF), `ix$wn` (TF-IDF com colunas de norma 1), `gabarito_aula()` (`d2` = 2, `d3` = 2, `d1` = 1, `d6` = 1), `metricas(ranking, grau, limiar)`; da Parte D da Aula 08: `estagio1`.
- R base: `sapply`, `apply`, `lapply`, `for`, `function`, `if`, `names`, `[ ]`, `[[ ]]`, índice negativo, `t`, `%*%`, `diag(x, nrow = k)`, `matrix(…, byrow = TRUE)`, `round`, `rbind`, `paste(…, collapse = " ")`, `head`, `min`, `mean`, `intersect`, `drop = FALSE`.

**Primeira célula:**

```r
source("https://raw.githubusercontent.com/fractalarea/pi3-motor-de-busca/main/motor/motor09.R")  # funcoes do curso, ate a Aula 08
docs <- docs_aula()          # os 8 documentos do curso
cfg  <- cfg_aula()           # as decisoes canonicas
ix   <- montar(docs, cfg)    # indice, TF-IDF, BM25
```

---

# PARTE B — O conteúdo

## Módulo 1 — Redundância no topo
*trabalho 6 min · conversa 4 min · lembrete: previsão antes; LaTeX*

**A ideia.** Dois candidatos parecidos no topo gastam duas posições com a mesma informação. A parecença é o cosseno da Aula 02, agora **entre documentos**; com colunas de norma 1, saem todos de uma vez:

$$S = W_n^\top W_n, \qquad S_{ij} = \cos(\vec d_i, \vec d_j).$$

```r
rb  <- ranking_bm25("modelo de recuperacao", ix, cfg)   # estagio 1: o BM25 da Aula 04
S   <- t(ix$wn) %*% ix$wn                               # cosseno de todos os pares de documentos
top <- names(rb)[1:4]                                   # os 4 primeiros candidatos
round(S[top, top], 3)                                   # a parecenca de cada par
```
```
      d3    d1    d2    d4
d3 1.000 0.021 0.092 0.000
d1 0.021 1.000 0.033 0.103
d2 0.092 0.033 1.000 0.000
d4 0.000 0.103 0.000 1.000
```

Lembrete: `max(x)` — o maior valor (irmão do `min` da Aula 08).

```r
cosseno(ix$w[, "d3"], ix$w[, "d2"])                     # confere uma celula
max(S[top, top] - diag(1, nrow = 4))                    # o par mais parecido (a diagonal, 1, vira 0)
```
```
[1] 0.09170673
[1] 0.1034573
```

**Os 8 documentos quase não se repetem:** o par mais parecido do top-4 tem cosseno $0{,}103$.

**Exemplos que você mostra:**

- `d1`–`d4`: $0{,}103$, o maior — dividem `recuperacao`, a palavra rara da consulta;
- `d3`–`d4`: $0$ — nenhuma palavra em comum.

> **Erro previsto:** usar `ix$w` em vez de `ix$wn`. Sinal: a diagonal sai $25{,}388$ (em `d3`), não 1. Reação: sem norma 1, são produtos escalares.

> **Checkpoint 1.** *Dois jornais publicam a mesma nota; o vetor TF-IDF de um é exatamente o dobro do outro. Quanto vale o cosseno entre eles? O que isso diz sobre pôr os dois no top-3?*
> Esperado: 1 — o cosseno mede direção, não comprimento; o segundo não traz nada novo. Confere: `cosseno(ix$w[, "d3"], 2 * ix$w[, "d3"])` → `1`.

> **Ponte:** como descontar essa parecença na hora de montar o topo?

---

## Módulo 2 — A regra do MMR, um por vez
*trabalho 8 min · conversa 5 min · lembrete: ele faz a conta à mão antes do R; LaTeX; 540 palavras na conta*

**A ideia.** O topo é escolhido **um a um**: entre os candidatos que sobraram, entra o que maximiza

$$\text{MMR}(d) = \lambda\,\text{rel}(d) - (1-\lambda)\max_{s \in E}\cos(d, s),$$

em que $E$ são os já escolhidos (no 1º passo, o desconto é 0) e $\text{rel}(d) = \text{BM25}(d)/\max \text{BM25}$, entre 0 e 1 como o cosseno. $\lambda = 1$: só relevância (o estágio 1); $\lambda = 0$: só diversidade.

```r
rel <- rb / max(rb)                                     # relevancia entre 0 e 1
round(rel[top], 3)                                      # a dos 4 candidatos
```
```
   d3    d1    d2    d4 
1.000 0.998 0.901 0.762 
```

**À mão, $\lambda = 0{,}5$.** Passo 1: `d3` (maior relevância). Passo 2, desconto = cosseno com `d3`:

- `d1`: $0{,}5 \cdot 0{,}998 - 0{,}5 \cdot 0{,}021 = 0{,}489$;
- `d2`: $0{,}5 \cdot 0{,}901 - 0{,}5 \cdot 0{,}092 = 0{,}405$;
- `d4`: $0{,}5 \cdot 0{,}762 - 0 = 0{,}381$. Entra `d1`.

Passo 3, desconto = o **maior** cosseno com `d3` e `d1`: `d2` $0{,}451 - 0{,}5 \cdot 0{,}092 = 0{,}405$; `d4` $0{,}381 - 0{,}5 \cdot 0{,}103 = 0{,}329$. Entra `d2`; `d4` fecha.

```r
lambda <- 0.5                                           # metade relevancia, metade diversidade
cand <- c("d2", "d4")                                   # passo 3: d3 e d1 ja escolhidos
pen  <- apply(S[cand, c("d3", "d1")], 1, max)           # o maior cosseno com os escolhidos
round(lambda * rel[cand] - (1 - lambda) * pen, 3)       # o valor MMR de cada um
```
```
   d2    d4 
0.405 0.329 
```

Novo: `which.max(x)` — a **posição** do maior; empate, a primeira (`which.max(c(0.2, 0.9, 0.9))` → `2`). Lembrete: `character(0)` — vetor de texto vazio.

```r
mmr <- function(rk, k, rel, S, lambda) {               # rk: estagio 1; rel: 0 a 1; S: cossenos
  k <- min(k, length(rk)); cand <- names(rk)[1:k]; esc <- character(0)   # candidatos (k <= N); escolhidos: nenhum
  for (passo in 1:k) {                                  # um escolhido por passo
    pen <- sapply(cand, function(d) max(c(0, S[d, esc])))     # maior cosseno com os escolhidos (ou 0)
    v   <- lambda * rel[cand] - (1 - lambda) * pen      # o valor MMR de cada candidato
    esc <- c(esc, cand[which.max(v)]); cand <- cand[-which.max(v)]   # o melhor passa de cand para esc
  }
  c(esc, names(rk)[-(1:k)])                             # cabeca MMR + cauda intacta
}
```

**Exemplos que você mostra:**

- `mmr(rb, 4, rel, S, 0.5)` → `d3 d1 d2 d4 d8 d6 d5 d7` — a conta à mão; igual ao BM25 (e ao $\lambda = 1$);
- `mmr(rb, 4, rel, S, 0)` → `d3 d4 d2 d1 …` — só diversidade: no 1º passo tudo vale 0 (empate: `d3`); depois `d4`, sem nada em comum com `d3`.

> **Erro previsto:** somar os cossenos com todos os escolhidos. Sinal: no passo 3, *"`d4`: $0{,}000 + 0{,}103$"*. Reação: o desconto é o **maior** cosseno — basta um parecido já estar no topo.

> **Checkpoint 2.** *Três candidatos, $\lambda = 0{,}5$: A (BM25 10), B (9,5), C (6); $\cos(A,B) = 0{,}9$, $\cos(A,C) = 0{,}1$, $\cos(B,C) = 0$. À mão: a ordem.*
> Esperado: rel $1$, $0{,}95$, $0{,}6$; A entra; B: $0{,}475 - 0{,}45 = 0{,}025$; C: $0{,}3 - 0{,}05 = 0{,}25$ → `A C B`. No R, `mmr(rkx, 3, rkx / max(rkx), Sx, 0.5)` dá `"A" "C" "B"` (a matriz se monta como a do Módulo 3).

> **Ponte:** e nos 8 documentos, com $\lambda$ de 0,5 a 1?

---

## Módulo 3 — $\lambda$ de 0,5 a 1 e o que as métricas veem
*trabalho 6 min · conversa 3 min · lembrete: previsão antes; LaTeX*

```r
lambdas <- c(0.5, 0.6, 0.7, 0.8, 0.9, 1)                            # os valores testados
sapply(lambdas, function(l) paste(mmr(rb, 8, rel, S, l), collapse = " "))      # a ordem final
round(sapply(lambdas, function(l) metricas(mmr(rb, 8, rel, S, l), gabarito_aula(), 2)[["AP"]]), 3)   # o AP de cada um
```
```
[1] "d3 d1 d2 d4 d8 d6 d7 d5" "d3 d1 d2 d4 d8 d6 d7 d5"
[3] "d3 d1 d2 d4 d8 d6 d7 d5" "d3 d1 d2 d4 d8 d6 d7 d5"
[5] "d3 d1 d2 d4 d8 d6 d7 d5" "d3 d1 d2 d4 d8 d6 d5 d7"
[1] 0.833 0.833 0.833 0.833 0.833 0.833
```

**Nos 8 documentos o MMR não muda nada que importe:** só `d5` e `d7` (grau 0) trocam com $\lambda < 1$; AP $0{,}833$ em todos. Com o maior cosseno a $0{,}103$, não há o que desconcentrar.

**Onde ele age — e a armadilha.** Um caso pequeno: A2 é quase cópia de A (mesmo grau); B traz outro aspecto (grau 1). Lembrete: `rownames(m) <- x`, `colnames(m) <- x` — dão nome às linhas e às colunas.

```r
rkt <- c(A = 3, A2 = 2.9, B = 2.5, C = 1)                 # estagio 1: A2 e quase copia de A
St  <- matrix(c(1, 0.95, 0.1, 0,  0.95, 1, 0.1, 0,  0.1, 0.1, 1, 0,  0, 0, 0, 1), 4, byrow = TRUE)   # cossenos
rownames(St) <- colnames(St) <- names(rkt)                # nomes nas linhas e colunas
gt  <- c(A = 2, A2 = 2, B = 1, C = 0)                     # A2 diz o mesmo que A: mesmo grau
mt  <- mmr(rkt, 4, rkt / max(rkt), St, 0.7); mt           # o MMR com lambda = 0,7
round(rbind(estagio1 = metricas(rkt, gt, 2), mmr = metricas(mt, gt, 2)), 3)   # antes e depois
```
```
[1] "A"  "B"  "A2" "C" 
         P_at_k    AP RR nDCG_bin nDCG_grad
estagio1  0.667 1.000  1     1.00     1.000
mmr       0.667 0.833  1     0.92     0.965
```

O topo-2 passou de A, A2 para A, B: **dois aspectos**. E o AP **caiu**. O gabarito julga cada documento sozinho: a cópia relevante conta inteira. **As métricas do curso não premiam diversidade** — podem até puni-la.

**Exemplos que você mostra:**

- $\lambda = 0$, 8 documentos: `d3 d4 d5 d8 d6 d2 d1 d7` — AP $0{,}667$, nDCG graduado $0{,}819$: diversidade sem relevância;
- o caso A, A2, B: redundância do topo-2 $0{,}95 \to 0{,}10$, AP $1 \to 0{,}833$.

> **Erro previsto:** "o AP caiu, então o MMR piorou o motor". Sinal: ele decide só pelo AP. Reação: o AP mede outra coisa; para diversidade, leia o topo e meça a redundância (o maior cosseno do top-$n$).

> **Checkpoint 3.** *No caso A, A2, B, suponha que B também tenha grau 2. O AP do MMR muda em relação ao estágio 1?*
> Esperado: não — A, B, A2 são os três relevantes nos três primeiros, nas duas ordens: AP $1$ e $1$. A métrica fica indiferente à diversidade. Confere com `gt2 <- c(A = 2, A2 = 2, B = 2, C = 0)` → tudo 1 nas duas linhas.

> **Ponte:** no corpus do grupo pode haver repetição de verdade.

---

## Módulo 4 — No corpus do grupo
*trabalho 5 min · conversa 3 min · lembrete: escolhe-se no dev; o teste roda uma vez; o grupo decide*

Antes: as duas primeiras células da Parte D da Aula 08 (com `motor09.R`) e o bloco abaixo (o mesmo do Módulo 7 de lá) — criam `cfg`, `docs`, `ix`, `qrels`, `nec`, `consultas`, `usar`, `estagio1` e `m`. Estágio 1: o `cfg$modelo` do grupo; sem ele, o BM25.

```r
# sem a decisao da Aula 07 ou da 08 no config.R: os valores padrao do curso
if (is.null(cfg$modelo)) cfg$modelo <- "bm25"   # estagio 1 = BM25 (quem nao fez a Aula 07)
if (is.null(cfg$lsa_k))  cfg$lsa_k  <- 2        # so usado com modelo "lsa" ou "hibrido"
if (is.null(cfg$rrf_c))  cfg$rrf_c  <- 60       # so usado com modelo "hibrido"
if (is.null(cfg$janela)) cfg$janela <- 3        # janela da proximidade (Aula 08)
estagio1 <- function(texto, ix, cfg, m) {                       # o ranking do motor do grupo
  rb <- ranking_bm25(texto, ix, cfg)                            # o BM25, com k1 e b do grupo
  if (cfg$modelo == "bm25") return(rb)                          # modelo "bm25": pronto
  rl <- ranking_lsa(texto, ix, cfg, m)                          # o LSA da Aula 07 (m = lsa(ix, k))
  if (cfg$modelo == "lsa") rl else rrf(rb, rl, c = cfg$rrf_c)   # "lsa", ou o hibrido pela RRF
}                                                               # fim da funcao
m <- if (cfg$modelo == "bm25") NULL else lsa(ix, cfg$lsa_k)     # o LSA so e calculado se usado
```

```r
dev   <- intersect(usar, nec$consulta[nec$conjunto == "dev"])                 # aqui se escolhe
teste <- intersect(usar, nec$consulta[nec$conjunto == "teste"])               # so no fim, uma vez
rks   <- lapply(consultas[usar], function(texto) estagio1(texto, ix, cfg, m)) # o estagio 1 do grupo
```

```r
rerank_mmr <- function(rk, wn, k, lambda) {               # rk: estagio 1; wn: ix$wn
  top <- head(names(rk), k)                               # so os k candidatos sao lidos
  if (max(rk[top]) <= 0) return(names(rk))                # escores todos <= 0: nao reordena
  S <- t(wn[, top, drop = FALSE]) %*% wn[, top, drop = FALSE]   # cossenos so entre os candidatos
  mmr(rk, k, rk[top] / max(rk[top]), S, lambda)           # relevancia = escore / o maior
}
```

```r
redund <- function(r, wn, n = 3) {                        # o par mais parecido do top-n
  t3 <- head(r, n); S3 <- t(wn[, t3, drop = FALSE]) %*% wn[, t3, drop = FALSE]   # cossenos do top-n
  max(S3 - diag(1, nrow = length(t3)))                    # sem a diagonal
}
medida <- function(r, grau, wn, limiar, qual)             # uma medida de UM ranking
  if (qual == "red") redund(r, wn) else metricas(r, grau, limiar)[[qual]]   # "red", "AP" ou "nDCG_grad"
```

A grade, **só no dev** ($\lambda = 1$ reproduz o estágio 1: é o "antes"):

```r
lambdas <- c(1, 0.9, 0.7, 0.5)                            # os valores testados
grade <- sapply(c("AP", "nDCG_grad", "red"), function(qual) sapply(lambdas, function(l)   # cada medida...
  mean(sapply(dev, function(q) medida(rerank_mmr(rks[[q]], ix$wn, 10, l), qrels[[q]], ix$wn, cfg$limiar, qual)))))   # ...media no dev
rownames(grade) <- paste("lambda", lambdas); round(grade, 3)   # MAP, nDCG e redundancia (k = 10)
```

Depois de o grupo escolher: onde ajudou, onde atrapalhou, e o teste, uma vez:

```r
l_esc  <- 0.7                                                          # O QUE O GRUPO ESCOLHEU (exemplo)
antes  <- sapply(dev, function(q) medida(names(rks[[q]]), qrels[[q]], ix$wn, cfg$limiar, "AP"))   # AP do estagio 1
depois <- sapply(dev, function(q) medida(rerank_mmr(rks[[q]], ix$wn, 10, l_esc), qrels[[q]], ix$wn, cfg$limiar, "AP"))   # AP com o MMR
dev[depois > antes]; dev[depois < antes]                               # ajudou; atrapalhou
round(sapply(teste, function(q) sapply(c(antes = 1, depois = l_esc), function(l)   # o teste, UMA vez
  medida(rerank_mmr(rks[[q]], ix$wn, 10, l), qrels[[q]], ix$wn, cfg$limiar, "AP"))), 3)   # antes e depois
```

Leiam (`q <- dev[1]`; `docs[rerank_mmr(rks[[q]], ix$wn, 10, l_esc)[1:5]]`) **um caso em que ajudou e um em que atrapalhou**.

**Exemplos que você mostra:**

- se o corpus do grupo não repete (como os 8 documentos), a grade sai igual em toda linha — isso é resultado;
- estágio 1 `"hibrido"`: na RRF o 10º vale cerca de $0{,}87$ do 1º ($\frac{61}{70}$), a relevância quase não separa ninguém e o desconto pesa mais; o $\lambda$ de um estágio 1 não vale para outro.

> **Erro previsto:** chamar uma variável de `ap` ou `rr`. Sinal: *could not find function "rr"*. Reação: apagou a função do motor; rodem o `source` de novo.

> **Checkpoint 4.** *Outro grupo, $k = 10$: com $\lambda = 1$, MAP $0{,}52$ e redundância média $0{,}85$; com $\lambda = 0{,}7$, MAP $0{,}50$ e redundância $0{,}30$. O que as duas colunas dizem juntas?*
> Esperado: havia quase-cópias no top-3 e o MMR as separou; o MAP caiu pouco porque cópia relevante conta inteira. O grupo decide lendo o top-5, não só pelo MAP.

---

# PARTE C — Teste final (uma pergunta por módulo, uma por vez)

| módulo | pergunta | esperado |
|---|---|---|
| 1 | Os pares do top-3 têm cossenos $0{,}05$, $0{,}08$ e $0{,}90$. A redundância, e o que sugere? | $0{,}90$: dois quase iguais no topo; o MMR tem o que fazer |
| 2 | $\lambda = 0{,}5$; X já entrou. Y: rel $0{,}8$, $\cos(X,Y) = 0{,}2$; Z: rel $0{,}7$, $\cos(X,Z) = 0$. Quem entra? | Z: $0{,}35$ contra $0{,}4 - 0{,}1 = 0{,}3$ |
| 3 | "O MMR baixou o MAP de $0{,}61$ para $0{,}58$: a diversidade piorou o motor." Objeção? | o MAP julga cada documento sozinho; ler o topo e medir a redundância antes de concluir |
| 4 | Por que o $\lambda$ do BM25 pode não servir para o híbrido? | na RRF os escores do topo ficam próximos; a relevância separa pouco e o desconto pesa mais |

Resultado em uma linha, por módulo.

---

## Fechamento

1. **Perguntas guardadas:** responda as curtas; encaminhe as outras.
2. **Consolidado** — avise que está gerando. Bloco Markdown, até 800 palavras, LaTeX, sem código, **sem "Estado do R"**:

```markdown
# Consolidado — PI III — Aula 08 — Tema 5 (MMR) — <data>
*guia versão 1 · tutora: <qual LLM> · motor09*
**Aluno:** <nome> · **Grupo:** <nome>

## 1. O que foi passado
- M1 — redundância do top-4: $0{,}103$
- M2 — MMR à mão ($\lambda = 0{,}5$): igual ao BM25
- M3 — AP $0{,}833$ em todo $\lambda$; caso A, A2, B: AP $1 \to 0{,}833$
- M4 — grade no dev: <feito / não feito>

## 2. Como foi o aprendizado — opinião da tutora
<um parágrafo, em primeira pessoa: fez a conta à mão? confundiu máximo e soma? entendeu por que o AP não premia diversidade?>

**Teste final:** acertou M<lista>; a revisar M<lista>.

## 3. Observações para a frente
- **Perguntas guardadas:** <pergunta> — <aula>
- **Para a apresentação:** <o que o grupo vai mostrar>
```

3. **Logo abaixo, os passos:**
   1. Salve o bloco como `aula08_tema_consolidado.md`.
   2. Envie ao Colab sem fechar a sessão (`list.files()` mostra o nome exato).
   3. Rode `anexar_estado("aula08_tema_consolidado.md")`.
   4. Baixe de volta; a seção "Estado do R" aparece no fim.
   5. Envie ao repositório do grupo, em `consolidados/aula08_tema/`.
