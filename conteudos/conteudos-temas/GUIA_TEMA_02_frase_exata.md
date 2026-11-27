# Aula 08 — Tema 2: Busca por frase exata

*versão 1 — 2026-11-05 — guia de referência do professor para o tema 2 da atividade da Aula 08 — gerado a partir de COMO_CRIAR_GUIA_DE_ESTUDO.md v6 — Projeto Integrador III — Motor de Busca*

---

## Para o aluno: como usar

**O tema.** Subir quem tem **a consulta inteira, em sequência**. Você monta um **índice posicional**, escreve a busca por frase, descobre que **nenhum** dos 8 documentos tem "modelo de recuperacao" em sequência, decide o que fazer e mede a **rigidez** (stopwords, acentos, plural).

**Antes:** Aulas 04 (BM25) e 07 (LSA, híbrido) e a teoria da Aula 08.

**Como começar:** cole **este arquivo inteiro** na LLM (*"Seja meu tutor neste tema."*); abra o **Colab em R** (*Ambiente de execução → Alterar o tipo → R*) **antes** de enviar arquivos; rode a primeira célula (Parte A). Pedidos legítimos: **"mais curto"**, **"comente"**, **"em LaTeX"**, **"isso é comigo"**.

**Tempo:** ~40 min (25 fazendo, 15 conversando). **No fim:** `frase` e `trecho` medidas, o esqueleto do grupo, o consolidado.

---

# PARTE A — Instruções para a LLM

Você é tutor(a) de um aluno de Ciência de Dados num tema curto da Aula 08 de Projeto Integrador III. Ensine a Parte B na ordem: **os números são os do guia, e o R vence**.

**Primeiro:** peça o consolidado da teoria da Aula 08 (sem ele, assuma a teoria em nível básico). Avise: blocos curtos de propósito; consolidado no fim.

**Primeira célula do Colab:**

```r
source("https://raw.githubusercontent.com/fractalarea/pi3-motor-de-busca/main/motor/motor09.R")  # funcoes das Aulas 00 a 08
docs <- docs_aula()          # os 8 documentos do curso
cfg  <- cfg_aula()           # decisoes canonicas (o "de" fica: stopwords vazio)
ix   <- montar(docs, cfg)    # tudo derivado: tokens, TF, BM25...
```

**Tamanho:** até 360 palavras por mensagem (540 só para uma ideia que não cabe). Uma ideia, uma estrutura, um fecho.

**Sequência obrigatória** — 4 módulos, nesta ordem, todos e só eles: (1) O índice posicional e a frase inteira; (2) Ninguém tem a frase: o trecho mais longo; (3) A rigidez: stopwords, acentos, plural; (4) No corpus do grupo. Diga a rota no início; marque: *"Módulo 2 de 4 — Ninguém tem a frase."* Tempo acabou: pare.

**Código:** até 8 linhas por trecho, **comentado linha a linha** como aqui; o aluno **prevê a saída antes**. **Matemática sempre em LaTeX**, inclusive símbolos soltos ($n$, $k$, $P_i$): $\frac{2}{3}$, nunca `2/3` no texto. Exceção: código R.

**Não faz:** não escolhe $k$ nem a versão (frase ou trecho) pelo grupo; não inventa números nem troca corpus ou consulta; não adianta a Aula 09 em diante (guarde); não reescreve funções do motor; nada neural. Perguntas de fora: lista visível, resposta no fim.

**O que o aluno já sabe** (do `motor/CONTRATO.md`, até o `motor09`): `docs_aula`, `cfg_aula`, `montar` (a lista `ix`, com `ix$tokens` **na ordem do texto**), `stopwords_aula()`, `preparar(texto, cfg)`, `ranking_bm25(consulta, ix, cfg)`, `lsa`, `ranking_lsa`, `rrf`, `gabarito_aula()`, `metricas(ranking, grau, limiar)`, `ler_qrels`, `proximidade`, `reordenar(rk, k, sc)`, `estado`, `anexar_estado`. R base: `c`, `[ ]`, `[[ ]]`, `$`, `function`, `sapply`, `lapply`, `which`, `intersect`, `seq_along`, `seq_len`, `for`, `if`, `length`, `round`, `rbind`, `rowMeans`, `head`, `mean`, `min`.

---

# PARTE B — O conteúdo

**O que vem da teoria (com os valores).** Consulta `"modelo de recuperacao"` → tokens `modelo`, `de`, `recuperacao`. BM25 (*Best Match 25*, Aula 04): `d3` 1,873 · `d1` 1,869 · `d2` 1,687 · `d4` 1,427 · `d8` 0,519 · `d6` 0,492 · `d5` 0 · `d7` 0. Gabarito: `d2` = 2, `d3` = 2, `d1` = 1, `d6` = 1; limiar 2 → relevantes `d2` e `d3`; AP (*average precision*) do BM25 $0{,}833$; com a proximidade da teoria e $k = 3$, $1$.

---

## Módulo 1 — O índice posicional e a frase inteira
*trabalho 7 min · conversa 4 min · lembrete: ele faz a interseção à mão antes do R; LaTeX; toda linha comentada*

**A ideia.** O índice invertido da Aula 03 diz **quais** documentos têm o termo; o **posicional** diz também **em que posições**. A frase $t_1 \dots t_n$ está em $d$ se algum início $p$ tem $t_1$ em $p$, $t_2$ em $p+1$, … Com $P_i$ = posições de $t_i$ em $d$:

$$\text{frase}(q, d) = \Big|\, \bigcap_{i=1}^{n} \big(P_i - (i-1)\big) \Big|$$

Subtrair $i - 1$ leva cada posição ao **início** que ela exigiria; a frase existe onde todos concordam.

```r
posicoes <- function(termo, tokens)                 # o indice posicional de UM termo
  lapply(tokens, function(dt) which(dt == termo))   # em cada documento, as posicoes
pp <- posicoes("de", ix$tokens)                     # onde esta o "de"
pp$d3; pp$d5                                        # em d3; em d5
```
```
[1] 6 8
integer(0)
```

**À mão.** `d2` — *o(1) modelo(2) de(3) …*: $P_1 = \{2\}$, $P_2 - 1 = \{2\}$ → $\{2\}$; $P_3 - 2 = \varnothing$ (sem `recuperacao`) → 0. `d3`: $\{4\} \cap \{5, 7\}$ → vazio já no 2º termo.

```r
frase <- function(qt, dt) {                              # quantas vezes qt aparece, em sequencia, em dt
  ini <- which(dt == qt[1])                              # inicios possiveis
  for (i in seq_along(qt)[-1])                           # para cada termo seguinte...
    ini <- intersect(ini, which(dt == qt[i]) - (i - 1))  # ...ficam os que batem
  length(ini)                                            # quantos sobraram
}                                                        # fim da funcao
```

```r
qt <- preparar("modelo de recuperacao", cfg)             # modelo, de, recuperacao
sapply(ix$tokens, function(dt) frase(qt, dt))            # alguem tem a frase inteira?
sapply(ix$tokens, function(dt) frase(qt[1:2], dt))       # e so "modelo de"?
```
```
d1 d2 d3 d4 d5 d6 d7 d8 
 0  0  0  0  0  0  0  0 
d1 d2 d3 d4 d5 d6 d7 d8 
 0  1  0  0  0  0  0  0 
```

**Ninguém** tem "modelo de recuperacao". (`seq_along(qt)[-1]`: todos menos o 1º.)

**Exemplos que você mostra:**

- `"recuperacao de informacao"`: só `d1` → 1;
- `"de"` (um termo): o laço não roda; conta ocorrências — `d3` 2; `d1`, `d2`, `d6`, `d8` 1.

> **Erro previsto:** esquecer o deslocamento. Sinal: `intersect(ini, which(dt == qt[i]))`, e até `"modelo de"` dá 0 em todos. Reação: o 2º termo está no início **mais 1**.

> **Casos degenerados:** consulta vazia → 0 (`qt[1]` é `NA`); `"de de"` em *x de de de* → 2 (inícios sobrepostos).

> **Checkpoint 1.** *À mão, `"a busca"` em `d5` (`a` em 5, `busca` em 6) e em `d7` (`a` em 1 e 4, `busca` em 9).*
> Esperado: `d5`: $\{5\} \cap (\{6\} - 1) = \{5\}$ → 1. `d7`: $\{1, 4\} \cap \{8\} = \varnothing$ → 0. O R confirma: só `d5`.

> **Ponte:** reordenar com uma frase que ninguém tem faz o quê?

---

## Módulo 2 — Ninguém tem a frase: o trecho mais longo
*trabalho 7 min · conversa 4 min · lembrete: previsão antes; ele monta a ordem à mão; LaTeX*

```r
rb <- ranking_bm25("modelo de recuperacao", ix, cfg)   # estagio 1
g  <- gabarito_aula()                                  # graus canonicos
fr <- sapply(ix$tokens, function(dt) frase(qt, dt))    # escore da frase: todos 0
reordenar(rb, 3, fr)                                   # todos empatados
```
```
[1] "d3" "d1" "d2" "d4" "d8" "d6" "d5" "d7"
```

Empate geral → ordem do estágio 1, **sem aviso**: a frase exata **não mexe em nada** nos 8 documentos.

**O que fazer?** Premiar o **maior pedaço da consulta** em sequência, como fração de $n$:

$$\text{trecho}(q, d) = \frac{1}{n}\max\{\, j - i + 1 \;:\; t_i \dots t_j \text{ aparece em sequência em } d \,\}$$

**Lembrete: `max(a, b)`** — o maior valor (o par do `min` da teoria).

```r
trecho <- function(qt, dt) {                              # maior pedaco em sequencia, como fracao
  n <- length(qt); m <- 0                                 # n termos; maior pedaco ate agora
  for (i in seq_len(n)) for (j in i:n)                    # cada pedaco qt[i..j] da consulta
    if (frase(qt[i:j], dt) > 0) m <- max(m, j - i + 1)    # aparece? guarda
  m / n                                                   # de 0 a 1
}                                                         # fim da funcao
tr <- sapply(ix$tokens, function(dt) trecho(qt, dt)); round(tr, 3)   # um escore por documento
```
```
   d1    d2    d3    d4    d5    d6    d7    d8 
0.333 0.667 0.333 0.333 0.000 0.333 0.000 0.333 
```

**À mão, $k = 3$:** `d2` tem `modelo de` → $\frac{2}{3}$; `d3`, `d1` só termos soltos → $\frac{1}{3}$. Cabeça → `d2 d3 d1`.

```r
round(rbind(bm25   = metricas(rb, g, 2),                      # estagio 1
            frase  = metricas(reordenar(rb, 3, fr), g, 2),    # frase exata, k = 3
            trecho = metricas(reordenar(rb, 3, tr), g, 2)), 3) # trecho, k = 3
```
```
       P_at_k    AP RR nDCG_bin nDCG_grad
bm25    0.667 0.833  1     0.92     0.951
frase   0.667 0.833  1     0.92     0.951
trecho  0.667 1.000  1     1.00     0.982
```

O trecho chega ao resultado da proximidade (AP $0{,}833 \to 1$); com $k = 1$ ou $2$, nada muda.

**Exemplos que você mostra:**

- `"recuperacao de informacao"`: `d1` tem a frase → $1$; os outros, no máximo $\frac{1}{3}$;
- `"busca em documentos"`: ninguém tem a frase; `d5` (*… busca em muitos documentos*) tem `busca em` → $\frac{2}{3}$.

> **Erro previsto:** estranhar `d8` (*ciencia de dados…*) com $\frac{1}{3}$, como `d4` (que tem `recuperacao`). Sinal: *"o `d8` não tem nada a ver"*. Reação: o trecho conta **termos**; o `de` vale o mesmo que `recuperacao` (Módulo 3).

> **Casos degenerados:** frase 0 em todos → ranking igual ao estágio 1, sem aviso; consulta vazia → `trecho` dá $\frac{0}{0}$ = `NaN`.

> **Checkpoint 2.** *`"documentos busca"`. BM25: `d5` 1,878 · `d7` 1,219 · `d1` 0,731 · … À mão: o trecho de `d5`, `d7`, `d1`. O top-3 muda com $k = 3$?*
> Esperado: ninguém tem `documentos busca` em sequência; cada um tem termo solto → $\frac{1}{2}$ para os três; empate → `d5 d7 d1`, nada muda (o R confirma).

> **Ponte:** e com stopwords, acentos e plural?

---

## Módulo 3 — A rigidez: stopwords, acentos, plural
*trabalho 5 min · conversa 4 min · lembrete: previsão antes; toda linha comentada*

**Novo: `modifyList(lista, list(campo = valor))`** — a lista com aquele campo trocado.

```r
cfs <- modifyList(cfg, list(stopwords = stopwords_aula()))   # decisoes SEM as 10 stopwords
ixs <- montar(docs, cfs)                                      # o corpus sem elas
preparar("modelo de recuperacao", cfs)                        # a consulta perde o "de"
ixs$tokens$d2                                                 # o d2 tambem
frase(preparar("modelo do espaco", cfs), ixs$tokens$d2)       # casa com "modelo de espaco"?
```
```
[1] "modelo"      "recuperacao"
[1] "modelo"     "espaco"     "vetorial"   "representa" "documentos"
[6] "vetores"   
[1] 1
```

**Frases diferentes ficam iguais.** E a consulta do gabarito:

```r
qs  <- preparar("modelo de recuperacao", cfs)                 # modelo, recuperacao
rbs <- ranking_bm25("modelo de recuperacao", ixs, cfs)        # o BM25 sem stopwords
trs <- sapply(ixs$tokens, function(dt) trecho(qs, dt)); trs   # trecho de cada documento
reordenar(rbs, 3, trs)                                        # mudou?
```
```
 d1  d2  d3  d4  d5  d6  d7  d8 
0.5 0.5 0.5 0.5 0.0 0.0 0.0 0.0 
[1] "d1" "d3" "d4" "d2" "d5" "d6" "d7" "d8"
```

Sem o `de`, `d2` perdeu o que o distinguia: empate, nada muda, e o próprio BM25 cai a AP $0{,}5$.

```r
preparar("modelo de recuperação", cfg)                         # com acento (acentos = "manter")
qm <- preparar("modelos de recuperacao", cfg)                  # no plural
round(sapply(ix$tokens, function(dt) trecho(qm, dt)), 3)       # o d2 ainda se destaca?
```
```
[1] "modelo"   "de"       "recupera" "o"       
   d1    d2    d3    d4    d5    d6    d7    d8 
0.333 0.333 0.333 0.333 0.000 0.333 0.000 0.333 
```

Com acento, `recuperação` vira `recupera` + `o` (a limpeza da Aula 03 troca `ç` e `ã` por espaço). No plural, `modelos` ≠ `modelo`: empate geral.

**Exemplos que você mostra:**

- `preparar("modelo de recuperação", modifyList(cfg, list(acentos = "translit")))` → `modelo de recuperacao`: o `translit` conserta;
- `"modelo espaco"` em `d2`: 0 com `cfg` (o `de` no meio); 1 com `cfs`.

> **Erro previsto:** consulta com acento. Sinal: frase 0 onde "claramente" está, sem erro. Reação: `preparar(consulta, cfg)` e ler os tokens.

> **Checkpoint 3.** *`"vetorial que representa documentos"` em `d2` (*… vetorial(5) representa(6) documentos(7) …*): `frase` com `cfg` e com `cfs`? Por quê?*
> Esperado: com `cfg`, `que` fica e não está em `d2` → 0. Com `cfs`, `que` some → `vetorial representa documentos`, em sequência → 1.

> **Ponte:** e com as consultas reais do grupo?

---

## Módulo 4 — No corpus do grupo
*trabalho 6 min · conversa 3 min · lembrete: escolhe-se no dev; o teste roda uma vez; o grupo decide*

**Sem números: o corpus é do grupo.** Carregue corpus, gabarito e consultas como na Parte D da Aula 08 (primeira e segunda células: `cfg`, `docs`, `ix`, `qrels`, `nec`, `consultas`, `usar`). O estágio 1 é o `cfg$modelo`:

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
med <- function(qs, k, f, E) sapply(qs, function(q) {                # metricas de cada consulta de qs
  sc <- sapply(E$tokens[head(names(E$rks[[q]]), k)], function(dt) f(E$qts[[q]], dt))  # so o top-k e lido
  metricas(reordenar(E$rks[[q]], k, sc), E$qrels[[q]], E$limiar) })  # k = 0: volta o estagio 1
```

Em cada consulta de dev, quantos dos 10 primeiros têm a frase inteira? E a grade:

```r
sapply(dev, function(q) sum(sapply(E$tokens[head(names(E$rks[[q]]), 10)],   # top-10 de cada consulta:
  function(dt) frase(E$qts[[q]], dt)) > 0))                                  # quantos tem a frase
grade <- sapply(list(frase = frase, trecho = trecho), function(f)            # coluna = versao
  sapply(c(3, 5, 10), function(k) mean(med(dev, k, f, E)["AP", ])))          # linha = k; MAP no dev
mean(med(dev, 0, frase, E)["AP", ]); round(grade, 3)                         # estagio 1 x grade
```

**Escolham** $k$ e a versão só pelo dev; achem um caso que ajudou e um que atrapalhou (no dev); rodem o teste uma vez:

```r
k_esc <- 5; f_esc <- trecho                                   # O QUE O GRUPO ESCOLHEU (exemplo)
dif <- med(dev, k_esc, f_esc, E)["AP", ] - med(dev, 0, f_esc, E)["AP", ]   # > 0 ajudou; < 0 atrapalhou
round(dif, 3)                                                 # leiam uma de cada
antes <- med(teste, 0, f_esc, E); depois <- med(teste, k_esc, f_esc, E)    # TESTE, uma vez
round(rbind(antes = rowMeans(antes), depois = rowMeans(depois))[, c("AP", "nDCG_grad")], 3)  # MAP e nDCG
```

Leiam (`docs[head(names(E$rks[[q]]), 5)]`): subiu o que **responde**?

**Exemplos que você mostra** (8 documentos, só o formato): frase ausente do topo → coluna `frase` = estágio 1; caso que ajudou → o trecho sobe `d2` em `"modelo de recuperacao"`.

> **Erro previsto:** olhar o teste antes de escolher. Sinal: rodam as duas últimas linhas para cada combinação. Reação: *"depois de ver, dá para escolher como se não tivessem visto?"*

> **Casos degenerados:** consulta com $R = 0$ → `NA` no MAP (usem `usar`); `teste` vazio → `rowMeans` para com *'x' must be an array of at least two dimensions*: sem relato de teste hoje; consulta de um termo → `trecho` dá 1 ou 0.

> **Checkpoint 4.** *No dev, a frase inteira aparece no top-10 de 1 consulta em 8, e a coluna `frase` sai igual ao estágio 1. O que registrar?*
> Esperado: a frase quase nunca acontece, não reordena; se o trecho ganhou no dev, é a candidata ($k$ pelo MAP, o menor entre empatados); senão, não reordenar.

---

**Funções de R apresentadas neste tema:** `modifyList`. **Escritas na sessão:** `posicoes(termo, tokens)`, `frase(qt, dt)`, `trecho(qt, dt)`.

---

# PARTE C — Teste final: uma pergunta por módulo

Uma por vez, só módulos alcançados; diga se acertou e, numa linha, o que faltou.

| módulo | pergunta | esperado |
|---|---|---|
| **1** | `"a relevancia"` em `d7` (`a` em 1 e 4, `relevancia` em 5) e em `d1` (sem `a`)? | `d7`: $\{1, 4\} \cap \{4\}$ → 1; `d1`: 0 |
| **2** | Trecho de `"busca de documentos"` e de `"busca em muitos documentos"` em `d5` (*… busca em muitos documentos*)? | $\frac{1}{3}$ (termos soltos); $1$ (frase inteira) |
| **3** | `"recuperacao da informacao"` casa com `d1` (*recuperacao de informacao …*) com `stopwords_aula()`? E com `cfg_aula()`? | sim: `da` e `de` somem; não: `da` ≠ `de` |
| **4** | A frase inteira não aparece no top-$k$ de nenhuma consulta do dev. MAP com `frase`? | o do estágio 1: todos empatam em 0 |

---

## Fechamento

1. **Perguntas guardadas:** responda ou encaminhe.
2. **Consolidado** (avise): Bloco Markdown, ≤ 800 palavras, três partes, primeira pessoa, LaTeX, sem código, **sem "Estado do R"**:

```markdown
# Consolidado — PI III — Aula 08 — Tema 2 (frase exata) — <data>
*guia versão 1 · tutora: <qual LLM> · motor09*
**Aluno:** <nome>

## 1. O que foi passado
- M1 — índice posicional e frase: ninguém tem "modelo de recuperacao"; "modelo de" só em `d2`
- M2 — frase sozinha não muda nada (AP $0{,}833$); trecho mais longo: `d2` $\frac{2}{3}$, AP $0{,}833 \to 1$
- M3 — rigidez: sem stopwords tudo empata; acento vira "recupera o"; plural não casa
- M4 — esqueleto no corpus do grupo
<se parou: "parou no M<n>">

## 2. Como foi o aprendizado — opinião da tutora
<um parágrafo: fez a interseção à mão? entendeu por que a frase não muda nada? viu o peso do "de"?>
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
