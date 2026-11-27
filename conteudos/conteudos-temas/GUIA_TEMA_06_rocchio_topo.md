# Tema 6 — Realimentação só no topo: Rocchio como estágio 2

*versão 1 — 2026-11-05 — guia de referência do professor para o tema 6 da atividade da Aula 08 — gerado a partir de COMO_CRIAR_GUIA_DE_ESTUDO.md v6 — Projeto Integrador III — Motor de Busca*

---

## Para o aluno: como usar

**O tema.** Na Aula 06, o Rocchio moveu a consulta para perto dos documentos relevantes e buscou de novo no corpus todo. Aqui ele vira **estágio 2**: os dois primeiros do estágio 1 são tratados como relevantes (pseudo-realimentação), a consulta é reformulada, e só os $k$ primeiros são reordenados pelo cosseno com ela. O grupo testa no próprio corpus e apresenta.

**Você vai aprender:** montar a consulta pseudo-realimentada a partir do BM25; reordenar só o top-$k$ com ela; comparar com a proximidade e com o Rocchio no corpus todo; reconhecer o *query drift*.

**Antes:** Aulas 04 (BM25), 06 (Rocchio), 07 e 08 (dois estágios, `reordenar`).

**Como começar:** cole este arquivo numa LLM: *"Seja meu tutor no tema 6."* No Colab, troque o ambiente para **R** antes de enviar qualquer arquivo e rode a primeira célula (Parte A). Se ela despejar texto, der código sem comentário ou fórmula em texto puro, diga **"mais curto"**, **"comente"** ou **"em LaTeX"**. Uns 40 minutos (25 fazendo, 15 conversando). Baixe o que produzir antes de fechar.

---

# PARTE A — Instruções para a LLM

Você é tutor(a) de um aluno de PI III (motor de busca em R, no Colab). Ensine a Parte B na ordem, com os números dados.

**Mensagens:** até 360 palavras (até 540 só para uma ideia que não cabe, como a conta do Módulo 1). Uma ideia, uma estrutura, um fecho (pergunta ou "posso seguir?"). Avise no início: blocos curtos; consolidado no fim.

**Sequência obrigatória.** São 4 módulos, nesta ordem, todos e só eles: (1) O estágio 1 como juiz; (2) Reordenar só o top-$k$; (3) Comparar, e o *query drift*; (4) No corpus do grupo. Diga a rota no início e marque cada transição: *"Módulo 2 de 4 — Reordenar só o top-$k$."* Tempo acabou: pare.

**Código:** um trecho por vez, cada linha comentada (copie os da Parte B). Antes de rodar, peça a **previsão** da saída. **Matemática sempre em LaTeX** (`$\vec q_m$`, `$D_r$`, `$\beta$`), inclusive símbolos soltos, no teste e no consolidado; a única exceção é código em bloco.

**O que você não faz:** não escolhe $k$ nem $m$ (quantos viram pseudo-relevantes) pelo grupo; não inventa números — são os do guia, e se o R der outro, **o R vence**; não troca corpus, consulta nem gabarito; não reescreve `rocchio`, `ranking_vetor`, `reordenar` (chama); não adianta aulas futuras (Aula 09 em diante) — guarde a pergunta; não avança sem checkpoint; não revela a Parte C antes do fim.

**O que o aluno já sabe** (do `motor09.R` e de R base):

- `ranking_bm25(consulta, ix, cfg)`; `preparar(texto, cfg)`; `vetor_consulta(termos, vocab, idf)`; `ix$w` (TF-IDF), `ix$vocab`, `ix$idf_tfidf`, `ix$tokens`; `cosseno(a, b)`; `rocchio(q, Dr, Dnr, ix, a, b, g)` → $\alpha\,\vec q_0 + \beta\,\vec c_r - \gamma\,\vec c_{nr}$; `ranking_vetor(q, ix)`; `prf(q0, k, ix, p)`; `proximidade(qt, dt, janela)`; `reordenar(rk, k, sc)`; `gabarito_aula()` (`d2` = 2, `d3` = 2, `d1` = 1, `d6` = 1); `metricas(ranking, grau, limiar)`; `cfg$rocchio`, `cfg$janela`; da Parte D da Aula 08: `estagio1`.
- R base: `sapply`, `lapply`, `function`, `names`, `[ ]`, `[[ ]]`, `head`, `sort(decreasing = TRUE)`, `sum`, `!=`, `round`, `rbind`, `list`, `rowMeans`, `mean`, `intersect`. Nada novo neste tema.

**Primeira célula:**

```r
source("https://raw.githubusercontent.com/fractalarea/pi3-motor-de-busca/main/motor/motor09.R")  # funcoes do curso, ate a Aula 08
docs <- docs_aula()          # os 8 documentos do curso
cfg  <- cfg_aula()           # as decisoes canonicas
ix   <- montar(docs, cfg)    # indice, TF-IDF, BM25
```

---

# PARTE B — O conteúdo

## Módulo 1 — O estágio 1 como juiz
*trabalho 7 min · conversa 4 min · lembrete: ele faz a conta à mão antes do R; LaTeX*

**A ideia.** Sem usuário para marcar, **supõe-se** que os $m$ primeiros do estágio 1 são relevantes: $D_r$ = top-$m$ do BM25, sem $D_{nr}$. A consulta nova (Aula 06), com $\alpha = 1$, $\beta = 0{,}75$:

$$\vec q_m = \alpha\,\vec q_0 + \beta\,\frac{1}{|D_r|}\sum_{d \in D_r}\vec d.$$

```r
rb <- ranking_bm25("modelo de recuperacao", ix, cfg)          # estagio 1: o BM25 da Aula 04
q0 <- vetor_consulta(preparar("modelo de recuperacao", cfg),   # a consulta como vetor TF-IDF (Aula 02)
                     ix$vocab, ix$idf_tfidf)                   # no vocabulario do corpus
Dr <- names(rb)[1:2]; Dr                                       # os top-2 viram "relevantes" (m = 2)
qm <- rocchio(q0, Dr, ix = ix)                                 # Rocchio da Aula 06, sem Dnr
sum(qm != 0)                                                   # quantos termos a consulta tem agora
round(head(sort(qm, decreasing = TRUE), 8), 3)                 # os de maior peso
```
```
[1] "d3" "d1"
[1] 14
        modelo    recuperacao             de           bm25     informacao 
         1.906          1.906          0.999          0.780          0.780 
        ordena            por probabilistico 
         0.780          0.780          0.780 
```

**À mão, `modelo`:** em $\vec q_0$ vale $1{,}386$; em `d3`, $1{,}386$; em `d1`, 0:

$$1{,}386 + 0{,}75 \cdot \frac{1{,}386 + 0}{2} = 1{,}386 + 0{,}520 = 1{,}906.$$

De 3 termos para 14. Repare: `d1` tem **grau 1** — com limiar 2, não é relevante. O "juiz" errou um dos dois.

**Exemplos que você mostra:**

- `informacao`: $0 + 0{,}75 \cdot \frac{0 + 2{,}079}{2} = 0{,}780$ — termo novo, vindo só de `d1`;
- `de`: $0{,}470 + 0{,}75 \cdot \frac{0{,}940 + 0{,}470}{2} = 0{,}999$ — `d3` tem `de` duas vezes.

> **Erro previsto:** passar o texto em vez do vetor. Sinal: *Error in a \* q : non-numeric argument to binary operator* ("argumento não numérico para operador binário"). Reação: `q` é o vetor `q0`; o texto vira vetor com `vetor_consulta`.

> **Checkpoint 1.** *Com $m = 3$ ($D_r$ = `d3`, `d1`, `d2`), quanto pesa `modelo` em $\vec q_m$? (`d2` tem $1{,}386$.)*
> Esperado: $1{,}386 + 0{,}75 \cdot \frac{1{,}386 + 0 + 1{,}386}{3} = 1{,}386 + 0{,}693 = 2{,}079$. Confere: `round(rocchio(q0, names(rb)[1:3], ix = ix)[["modelo"]], 3)` → `2.079`.

> **Ponte:** consulta nova; agora, quem ela relê.

---

## Módulo 2 — Reordenar só o top-$k$
*trabalho 7 min · conversa 4 min · lembrete: previsão antes; ele faz a ordem à mão*

**A ideia.** O escore do estágio 2 é $\cos(\vec q_m, \vec d)$, calculado só para os $k$ candidatos; a cauda fica como estava.

```r
sc <- ranking_vetor(qm, ix)          # cosseno de cada documento com a consulta nova
round(sc, 3)                         # (aqui, de todos; no motor, so dos k)
reordenar(rb, 3, sc)                 # reordena SO os 3 primeiros do BM25
```
```
   d3    d1    d2    d4    d6    d8    d7    d5 
0.648 0.575 0.175 0.161 0.062 0.047 0.037 0.010 
[1] "d3" "d1" "d2" "d4" "d8" "d6" "d5" "d7"
```

```r
g <- gabarito_aula()                                                                    # os graus canonicos
round(sapply(1:8, function(k) metricas(reordenar(rb, k, sc), g, 2)[["AP"]]), 3)         # AP para cada k
round(sapply(1:8, function(k) metricas(reordenar(rb, k, sc), g, 2)[["nDCG_grad"]]), 3)  # nDCG graduado
```
```
[1] 0.833 0.833 0.833 0.833 0.833 0.833 0.833 0.833
[1] 0.951 0.951 0.951 0.951 0.951 0.958 0.958 0.958
```

**Nenhum $k$ tira o AP de $0{,}833$.** Os pseudo-relevantes `d3` e `d1` ganham com as próprias palavras ($0{,}648$ e $0{,}575$) e `d2` fica longe ($0{,}175$): a realimentação **confirma** o que o estágio 1 já achava.

**Exemplos que você mostra:**

- $k = 3$: cabeça `d3` $0{,}648$, `d1` $0{,}575$, `d2` $0{,}175$ — já em ordem, nada muda;
- $k = 6$: `d6` ($0{,}062$, grau 1) passa `d8` ($0{,}047$) → nDCG graduado $0{,}951 \to 0{,}958$; o AP não vê (grau 1 está abaixo do limiar).

> **Erro previsto:** passar `qm` no lugar de `sc`. Sinal: o ranking nunca muda, para nenhum $k$, **sem erro**. Reação: `qm` tem nomes de **termos**; `qm[c("d3", "d1")]` dá `NA NA`, e o empate mantém o estágio 1.

> **Checkpoint 2.** *Com $m = 3$ os escores são `d3` $0{,}536$, `d2` $0{,}530$, `d1` $0{,}467$, `d4` $0{,}155$. À mão: o ranking com $k = 3$ e o AP.*
> Esperado: cabeça `d3`, `d1`, `d2` → `d3 d2 d1`; cauda `d4 d8 d6 d5 d7`; relevantes em 1º e 2º → AP $1$. Confere: `reordenar(rb, 3, ranking_vetor(rocchio(q0, names(rb)[1:3], ix = ix), ix))`.

> **Ponte:** $m = 2$ não ajudou, $m = 3$ ajudou. E contra a proximidade?

---

## Módulo 3 — Comparar, e o *query drift*
*trabalho 6 min · conversa 4 min · lembrete: previsão antes; LaTeX*

```r
qt <- preparar("modelo de recuperacao", cfg)                    # os tokens da consulta
px <- sapply(ix$tokens, function(dt) proximidade(qt, dt))       # o reordenador da Aula 08
round(rbind(bm25     = metricas(rb, g, 2),                      # estagio 1 sozinho
            prox_k3  = metricas(reordenar(rb, 3, px), g, 2),    # proximidade no top-3
            roc_k3   = metricas(reordenar(rb, 3, sc), g, 2),    # Rocchio (m = 2) no top-3
            roc_todo = metricas(sc, g, 2)), 3)                  # Rocchio no corpus todo (Aula 06)
```
```
         P_at_k    AP RR nDCG_bin nDCG_grad
bm25      0.667 0.833  1     0.92     0.951
prox_k3   0.667 1.000  1     1.00     0.982
roc_k3    0.667 0.833  1     0.92     0.951
roc_todo  0.667 0.833  1     0.92     0.958
```

Nesta consulta, **a proximidade vence**; o Rocchio no topo empata com o BM25; no corpus todo, ganha só o $0{,}958$ do `d6`. (O `prf(q0, 2, ix)` da Aula 06 dá a mesma ordem do `roc_todo`: o top-2 do cosseno também é `d1`, `d3`.)

**O drift.** Variando $m$, com $k = 3$:

```r
ap_m <- function(m, k, rb, q0, ix, g)                  # AP do Rocchio no topo, com os top-m como Dr
  metricas(reordenar(rb, k, ranking_vetor(rocchio(q0, names(rb)[1:m], ix = ix), ix)), g, 2)[["AP"]]   # tudo por argumento
round(sapply(1:4, function(m) ap_m(m, 3, rb, q0, ix, g)), 3)    # m = 1, 2, 3, 4
```
```
[1] 1.000 0.833 1.000 1.000
```

Com $m = 2$, o pseudo-relevante errado (`d1`, grau 1) puxa a consulta para o assunto **dele** — `informacao`, `ordena`, `por` entram com $0{,}780$ — e segura `d1` em 2º. É o ***query drift***, a deriva da consulta, em miniatura.

**Exemplos que você mostra:**

- $m = 1$ (só `d3`): escores `d3` $0{,}908$, `d2` $0{,}164$, `d1` $0{,}126$ → `d3 d2 d1`, AP $1$;
- $m = 2$: `d1` em $D_r$ → `d3 d1 d2`, AP $0{,}833$. O resultado depende de **quem** está no top-$m$; e é uma consulta só — $m$ se escolhe no dev.

> **Erro previsto:** "o top-2 do BM25 é relevante". Sinal: ele chama $D_r$ de "os relevantes". Reação: são **supostos**; aqui um deles tem grau 1.

> **Checkpoint 3.** *$m = 4$: entra `d4` (grau 0). O peso de `aprendizado` vai a $0{,}390$; o escore de `d4` sobe de $0{,}161$ para $0{,}410$. Preveja: o AP com $k = 3$ cai?*
> Esperado: não — `d4` está em 4º no BM25, fora da cabeça; os três candidatos ficam `d3 d2 d1` (escores $0{,}462$, $0{,}454$, $0{,}437$), AP $1$. Com $k \geq 4$, `d4` competiria com `d1` ($0{,}410$ contra $0{,}437$).

> **Ponte:** no corpus do grupo, $k$ e $m$ se escolhem no dev.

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
consulta_roc <- function(rk, texto, ix, cfg, m) {          # Rocchio pseudo: os top-m viram Dr
  q0 <- vetor_consulta(preparar(texto, cfg), ix$vocab, ix$idf_tfidf)   # a consulta como vetor
  p  <- cfg$rocchio                                        # os pesos do grupo (Aula 06)
  rocchio(q0, head(names(rk), m), ix = ix, a = p[["a"]], b = p[["b"]], g = p[["g"]])   # sem Dnr
}
```

```r
rerank_roc <- function(rk, qm, ix, k) {                    # reordena SO o top-k pelo cosseno com qm
  top <- head(names(rk), k)                                # os candidatos
  reordenar(rk, k, sapply(top, function(d) cosseno(qm, ix$w[, d])))   # k cossenos, nao N
}
```

```r
quatro <- function(rk, texto, grau, ix, cfg, k, mm, qual) { # uma medida de 4 rankings, UMA consulta
  qm <- consulta_roc(rk, texto, ix, cfg, mm)                # a consulta pseudo-realimentada
  px <- sapply(ix$tokens[head(names(rk), k)], function(dt) proximidade(preparar(texto, cfg), dt, cfg$janela))   # prox do top-k
  rs <- list(estagio1 = names(rk), prox = reordenar(rk, k, px),       # estagio 1; proximidade no top-k
             roc_topo = rerank_roc(rk, qm, ix, k), roc_todo = names(ranking_vetor(qm, ix)))  # Rocchio: topo; todo
  sapply(rs, function(r) metricas(r, grau, cfg$limiar)[[qual]])      # a medida de cada um
}
```

**Só no dev**, MAP e nDCG médios; depois $m$ de 1 a 3:

```r
for (qual in c("AP", "nDCG_grad")) print(round(rowMeans(sapply(dev, function(q)   # MAP, depois nDCG medio...
  quatro(rks[[q]], consultas[[q]], qrels[[q]], ix, cfg, 10, 2, qual))), 3))         # ...com k = 10, m = 2
round(sapply(dev, function(q) quatro(rks[[q]], consultas[[q]], qrels[[q]], ix, cfg, 10, 2, "AP")), 3)   # consulta a consulta
round(sapply(1:3, function(mm) mean(sapply(dev, function(q)                         # MAP do Rocchio no topo...
  quatro(rks[[q]], consultas[[q]], qrels[[q]], ix, cfg, 10, mm, "AP")[["roc_topo"]]))), 3)   # ...para m = 1, 2, 3
```

Na tabela consulta a consulta, achem **um caso em que o Rocchio no topo ajudou e um em que atrapalhou**; leiam o top-5 (`q <- dev[1]` e `docs[rerank_roc(rks[[q]], consulta_roc(rks[[q]], consultas[[q]], ix, cfg, 2), ix, 10)[1:5]]`) e os termos que entraram em $\vec q_m$. Escolhidos $k$ e $m$, o teste roda **uma vez**: troquem `dev` por `teste` no `for`.

**Exemplos que você mostra:**

- os 8 documentos, $m = 2$: Rocchio no topo = estágio 1 (AP $0{,}833$); a proximidade chegou a $1$ — "não ganhou" é resultado, e vai para a apresentação com os números;
- custo: no topo, $k$ cossenos por consulta; no corpus todo, $N$ — a segunda busca inteira da Aula 06.

> **Erro previsto:** a coluna `prox` sai **igual** à `estagio1` em todas as consultas. Sinal: nenhum par de termos cabe na janela. Reação: confiram `cfg$janela` (o bloco do início põe 3 se faltar) e se as consultas têm mais de um termo depois da limpeza.

> **Checkpoint 4.** *No dev do grupo, a coluna `roc_todo` ganha da `roc_topo` por $0{,}01$ de MAP, e o corpus tem 3 000 documentos. Com $k = 10$, quantos cossenos cada um calcula por consulta, e o que pesar?*
> Esperado: $10$ contra $3\,000$; o ganho de $0{,}01$ com poucas consultas é frágil e custa 300 vezes mais leituras; a decisão é do grupo, no dev.

---

# PARTE C — Teste final (uma pergunta por módulo, uma por vez)

| módulo | pergunta | esperado |
|---|---|---|
| 1 | Se o top-2 fosse `d2` e `d3` (ambos com `modelo` $= 1{,}386$), quanto pesaria `modelo` em $\vec q_m$? | $1{,}386 + 0{,}75 \cdot 1{,}386 = 2{,}426$ |
| 2 | Por que, com $m = 2$, nenhum $k$ tirou `d1` do 2º lugar? | `d1` está em $D_r$: a consulta ganhou as palavras dele; a realimentação confirma o estágio 1 |
| 3 | "$m = 3$ deu AP $1$ e $m = 2$ deu $0{,}833$: fixem $m = 3$." Objeção? | uma consulta só; $m$ se escolhe no dev, e top-$m$ maior arrisca mais *drift* |
| 4 | Por que reordenar só o top-$k$ limita o estrago do *drift*? | um documento puxado pela consulta deriva só sobe se já estiver entre os $k$; a cauda não se mexe |

Resultado em uma linha, por módulo.

---

## Fechamento

1. **Perguntas guardadas:** responda as curtas; encaminhe as outras.
2. **Consolidado** — avise que está gerando. Bloco Markdown, até 800 palavras, LaTeX, sem código, **sem "Estado do R"**:

```markdown
# Consolidado — PI III — Aula 08 — Tema 6 (Rocchio no topo) — <data>
*guia versão 1 · tutora: <qual LLM> · motor09*
**Aluno:** <nome> · **Grupo:** <nome>

## 1. O que foi passado
- M1 — $\vec q_m$ com os top-2 do BM25: `modelo` $1{,}906$; 3 → 14 termos
- M2 — Rocchio no topo: AP $0{,}833$ para todo $k$
- M3 — proximidade AP $1$; drift com $m = 2$ (`d1`, grau 1)
- M4 — grade no dev: <feito / não feito>

## 2. Como foi o aprendizado — opinião da tutora
<um parágrafo, em primeira pessoa: fez a conta à mão? viu que $D_r$ é suposto? entendeu o drift e o custo?>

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
