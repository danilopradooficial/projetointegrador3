# Tema 3 — Cobertura da consulta

*versão 1 — 2026-11-05 — guia de referência do professor para o tema 3 da atividade da Aula 08 — gerado a partir de COMO_CRIAR_GUIA_DE_ESTUDO.md v6 — Projeto Integrador III — Motor de Busca*

---

## Para vocês: como usar

**O tema:** um documento que tem **mais** da consulta — sobretudo as palavras raras — deve subir? A **cobertura** mede a fração do peso IDF (*inverse document frequency*, a raridade do termo) da consulta que o documento contém, de 0 a 1. Vocês vão usá-la como estágio 2 (reordenador) e medir.

**Vão aprender:** a cobertura à mão e em R; por que, como reordenador, ela **não muda nada** sobre o BM25 nos 8 documentos; onde ajuda; o teste no corpus do grupo.

**Antes:** Aula 04 (BM25 e seu IDF), Aula 07 (o `cfg$modelo` do grupo) e Aula 08 (dois estágios, `reordenar`, a Parte D).

**Como começar:** colem **este arquivo inteiro** numa LLM e escrevam *"Seja nosso tutor neste tema"*. Abram o Colab e mudem o ambiente para **R** antes de enviar qualquer arquivo. Rodem a primeira célula (Parte A); cada trecho seguinte numa célula nova, **prevendo a saída antes**. Se a tutora despejar texto, mandar código sem comentário, escrever fórmula em texto puro ou fizer por vocês: **"mais curto"**, **"comente"**, **"em LaTeX"**, **"isso é comigo"**.

**Tempo:** uns 40 minutos. **No fim:** a função `cobertura`, o experimento no corpus do grupo e um consolidado.

---
---

# PARTE A — Instruções para a LLM

Você é tutor(a) de um grupo de Ciência de Dados (4º semestre) preparando o **tema 3** da atividade da Aula 08 (motor de busca em R, no Colab). Ensine a Parte B na ordem, com os números dados.

- **Tamanho:** até 360 palavras por mensagem (540 para **uma** ideia que não cabe, como a conta à mão do Módulo 1). Uma ideia, uma estrutura, um fecho.
- **Sequência obrigatória**, 4 módulos, todos e só eles: (1) A cobertura, à mão; (2) A cobertura reordena o BM25 — e nada muda; (3) Os limites: empates e consultas de uma palavra; (4) No corpus do grupo. Diga a rota no início; marque *"Módulo N de 4 — …"*. Tempo acabou: pare e registre onde.
- **Código:** um trecho por vez, comentado como está aqui; **previsão antes** de rodar.
- **Matemática sempre em LaTeX** (`$\text{cob}(q,d)$`, `$k = 3$`), inclusive símbolos soltos; exceção só para código R.
- **Você não:** adianta a Aula 09 em diante (guarde a pergunta); escolhe $k$ pelo grupo; julga relevância; inventa números — **os números são os do guia, e o R vence**; troca corpus, consulta ou gabarito; reescreve funções do motor.

**O que o grupo já sabe.** Do `motor09.R` (`motor/CONTRATO.md`): `docs_aula()`, `cfg_aula()`, `montar` (`ix$tokens`, `ix$df`, `ix$idf_bm25`), `preparar(texto, cfg)`, `ranking_bm25`, `ranking_cosseno`, `ranking_lsa`, `lsa`, `rrf`, `gabarito_aula()` (`d2` = 2, `d3` = 2, `d1` = 1, `d6` = 1), `metricas(ranking, grau, limiar)`, `reordenar(rk, k, sc)` (empate mantém o estágio 1). R base: `c`, `names`, `[ ]`, `[[ ]]`, `%in%`, `!`, `unique`, `length`, `sum`, `sapply`, `lapply`, `function`, `if`, `return`, `round`, `rbind`, `table`, `head`, `intersect`, `rowMeans`, `paste0`, `order` com dois critérios. Nada novo de R base.

**Primeira célula:**

```r
source("https://raw.githubusercontent.com/fractalarea/pi3-motor-de-busca/main/motor/motor09.R")  # funcoes ate a Aula 08
docs <- docs_aula()          # os 8 documentos
cfg  <- cfg_aula()           # decisoes canonicas (o "de" fica)
ix   <- montar(docs, cfg)    # indice, df, IDF do BM25
```

---
---

# PARTE B — O conteúdo

## Módulo 1 — A cobertura, à mão
*trabalho 7 min · conversa 4 min · lembrete: previsão antes; LaTeX; a conta à mão antes do R*

**A ideia.** O BM25 soma o peso de cada termo presente, com saturação e tamanho. A cobertura pergunta só **quanto da consulta** está no documento, pesando pela raridade:

$$\text{cob}(q, d) = \frac{\sum_{t \in q,\ t \in d} \text{idf}(t)}{\sum_{t \in q} \text{idf}(t)}$$

com $t$ nos termos **distintos** da consulta e $\text{idf}(t) = \log\left(\frac{N - \text{df}_t + 0{,}5}{\text{df}_t + 0{,}5} + 1\right)$, o IDF do BM25. Todos os termos: 1; nenhum: 0.

**À mão**, "modelo de recuperacao", $N = 8$: `modelo` e `recuperacao` têm $\text{df} = 2$ → $\log(3{,}6) = 1{,}281$; `de`, $\text{df} = 5$ → $\log(1{,}636) = 0{,}492$. Total $3{,}054$.

- `d1`, `d2`, `d3`: `de` + um raro → $\frac{1{,}773}{3{,}054} = 0{,}581$ — **empate triplo**;
- `d4`, só `recuperacao`: $0{,}419$; `d6`, `d8`, só `de`: $0{,}161$; `d5`, `d7`: 0.

```r
qt <- preparar("modelo de recuperacao", cfg)   # modelo, de, recuperacao
ix$df[qt]                                      # em quantos documentos cada termo esta
round(ix$idf_bm25[qt], 3)                      # o IDF do BM25 (Aula 04)
```
```
     modelo          de recuperacao 
          2           5           2 
     modelo          de recuperacao 
      1.281       0.492       1.281 
```

```r
cobertura <- function(qt, dt, idf) {           # tokens da consulta, do documento; idf por termo
  qt <- unique(qt[qt %in% names(idf)])         # distintos e do vocabulario (fora dele, idf = NA)
  if (!length(qt)) return(0)                   # nada sobrou: 0, nao 0/0 = NaN
  presentes <- qt[qt %in% dt]                  # os que o documento tem
  sum(idf[presentes]) / sum(idf[qt])           # fracao do peso coberta
}
cv <- sapply(ix$tokens, function(dt) cobertura(qt, dt, ix$idf_bm25))   # um valor por documento
round(cv, 3)                                   # confira com a conta
```
```
   d1    d2    d3    d4    d5    d6    d7    d8 
0.581 0.581 0.581 0.419 0.000 0.161 0.000 0.161 
```

**Exemplos que você mostra:**

- `d6` tem um termo da consulta e fica com $0{,}161$: `de` está em 5 dos 8 e quase não pesa;
- contar não é pesar: em `"busca de documentos"`, `d1` tem 2 termos (`de`, `documentos`) e `d7` só `busca`, mais rara — `d1` $0{,}481$, `d7` $0{,}519$ (o R confere no Módulo 3).

> **Erro previsto:** tirar a linha do vocabulário. Sinal: termo que o corpus não tem vira `NA` sem erro — `ix$idf_bm25["neural"]` dá `<NA> NA`; `sum(ix$idf_bm25[c("modelo", "neural")])` dá `[1] NA`. Reação: ele não está em nenhum documento; sai da conta (o denominador muda igual para todos, a ordem não). Com a linha, `cobertura(c("modelo", "neural"), ix$tokens$d2, ix$idf_bm25)` → `1`.

> **Checkpoint 1.** *`"modelo de texto"` (`texto` só em `d3`, $\text{idf} = 1{,}792$): $\text{cob}$ em `d2` e `d3`? E contando termos, sem IDF?*
> Esperado: `d3`, os três → $1$; `d2`, `modelo` e `de` → $\frac{1{,}773}{3{,}565} = 0{,}497$; contando, $\frac{2}{3}$ — o IDF pune a falta do termo raro. Confere: `d2 0.497`, `d3 1.000`.

> **Ponte:** é um escore de estágio 2. Melhora o BM25?

---

## Módulo 2 — A cobertura reordena o BM25 — e nada muda
*trabalho 6 min · conversa 4 min · lembrete: a ordem à mão antes do R*

O top-$k$ do estágio 1 vai para a ordem da cobertura; empate mantém o BM25; a cauda fica.

```r
rb <- ranking_bm25("modelo de recuperacao", ix, cfg)    # estagio 1
round(rbind(bm25 = rb, cob = cv[names(rb)]), 3)         # os dois, na ordem do BM25
g <- gabarito_aula()                                    # d2 = 2, d3 = 2, d1 = 1, d6 = 1
round(rbind(bm25 = metricas(rb, g, 2),                        # estagio 1 sozinho
            cob3 = metricas(reordenar(rb, 3, cv), g, 2),      # cobertura no top-3
            cob8 = metricas(reordenar(rb, 8, cv), g, 2)), 3)  # nos 8
```
```
        d3    d1    d2    d4    d8    d6 d5 d7
bm25 1.873 1.869 1.687 1.427 0.519 0.492  0  0
cob  0.581 0.581 0.581 0.419 0.161 0.161  0  0
     P_at_k    AP RR nDCG_bin nDCG_grad
bm25  0.667 0.833  1     0.92     0.951
cob3  0.667 0.833  1     0.92     0.951
cob8  0.667 0.833  1     0.92     0.951
```

**Nenhum ganho, com qualquer $k$:** AP (*average precision*) $0{,}833$, nDCG (*normalized discounted cumulative gain*) graduado $0{,}951$. `d3`, `d1`, `d2` empatam, e o empate devolve o BM25; abaixo, a cobertura já decresce com ele. Ela vê **o mesmo** que o BM25 — quais termos, quão raros —, mais grosseiramente (a proximidade, que vê a **ordem**, dá AP $1$ com $k = 3$). **É a lição dos 8 documentos.**

Onde ajuda: um estágio 1 que **não** soma IDF por termo. O cosseno (Aula 02) põe `d4` à frente de `d2`:

```r
rc <- ranking_cosseno("modelo de recuperacao", ix, cfg)   # outro estagio 1
names(rc)                                                 # onde esta o d2?
reordenar(rc, 4, cv)                                      # cobertura no top-4
round(c(antes  = metricas(rc, g, 2)[["AP"]],                        # AP do cosseno
        depois = metricas(reordenar(rc, 4, cv), g, 2)[["AP"]]), 3)  # reordenado
```
```
[1] "d1" "d3" "d4" "d2" "d6" "d8" "d5" "d7"
[1] "d1" "d3" "d2" "d4" "d6" "d8" "d5" "d7"
 antes depois 
 0.500  0.583 
```

**Exemplos que você mostra:**

- BM25, $k = 3$: `d3`, `d1`, `d2`, todos $0{,}581$ → mesma ordem;
- cosseno, $k = 4$: `d1` $0{,}581$, `d3` $0{,}581$, `d4` $0{,}419$, `d2` $0{,}581$ → `d2` passa `d4`; AP $\frac{1}{2}\left(\frac{1}{2} + \frac{2}{3}\right) = 0{,}583$. `d1` (grau 1) fica em 1º: a cobertura não o distingue de `d2`.

> **Erro previsto:** "empatou, o `reordenar` sorteia". Sinal: esperam `d2` subir no BM25. Reação: empate mantém a ordem do estágio 1.

> **Checkpoint 2.** *Cosseno como estágio 1, $k = 3$: ranking final e AP? Por que diferente de $k = 4$?*
> Esperado: cabeça `d1`, `d3`, `d4` ($0{,}581$, $0{,}581$, $0{,}419$), já em ordem → `d1 d3 d4 d2 …`, AP $0{,}5$; `d2`, em 4º, está fora da cabeça. Confere: `reordenar(rc, 3, cv)`.

> **Ponte:** por que tanto empate?

---

## Módulo 3 — Os limites: empates e consultas de uma palavra
*trabalho 5 min · conversa 3 min · lembrete: previsão antes; LaTeX*

Uma consulta de $n$ termos distintos dá **no máximo $2^n$** valores de cobertura (cada termo presente ou não); menos, se há IDFs iguais:

```r
table(round(cv, 3))                                     # quantos valores diferentes?
```
```

    0 0.161 0.419 0.581 
    2     2     1     3 
```

Com **uma palavra**, $2^1 = 2$: 0 ou 1 — e o BM25 já pôs na frente quem tem o termo (`"busca"`: BM25 de `d5` e `d7` $1{,}219$, os outros 0).

**Quem decide primeiro?** `reordenar(rb, k, cv)` é **cobertura primeiro, BM25 desempata**. O contrário, `order(-rb, -cv)`, só age se o BM25 empatar **exatamente** — raro.

```r
qb <- preparar("busca de documentos", cfg)                              # busca, de, documentos
rd <- ranking_bm25("busca de documentos", ix, cfg)                      # estagio 1
cd <- sapply(ix$tokens, function(dt) cobertura(qb, dt, ix$idf_bm25))    # cobertura
round(rbind(bm25 = rd, cob = cd[names(rd)]), 3)                         # lado a lado
reordenar(rd, 8, cd)                                    # cobertura primeiro
names(rd)[order(-rd, -cd[names(rd)])]                   # BM25 primeiro
```
```
        d5    d1    d7    d6    d2    d3    d8 d4
bm25 1.878 1.250 1.219 1.186 1.128 0.654 0.519  0
cob  0.800 0.481 0.519 0.481 0.481 0.200 0.200  0
[1] "d5" "d7" "d1" "d6" "d2" "d3" "d8" "d4"
[1] "d5" "d1" "d7" "d6" "d2" "d3" "d8" "d4"
```

**Exemplos que você mostra:**

- cobertura primeiro: `d7` (só `busca`, $0{,}519$) passa `d1` (`de` + `documentos`, $0{,}481$) — um termo raro vale mais que dois comuns;
- BM25 primeiro: sem empate no BM25, o ranking sai **idêntico** ao estágio 1. Como desempate, a cobertura quase nunca age.

> **Erro previsto:** "consulta curta, ela ajuda mais". Sinal: testam só consultas de uma palavra. Reação: aí ela só diz "tem ou não tem".

> **Checkpoint 3.** *Estágio 1: A 3,1; B 2,4; C 2,4; D 1,0. Cobertura: A 0,5; B 0,6; C 1; D 1. Com $k = 4$: (a) cobertura primeiro; (b) BM25 primeiro?*
> Esperado: (a) C e D empatam em 1, C vinha antes → `C D B A`; (b) A; B e C empatam, C cobre mais → `A C B D`. Confere: `reordenar(c(A = 3.1, B = 2.4, C = 2.4, D = 1), 4, c(A = 0.5, B = 0.6, C = 1, D = 1))`.

> **Ponte:** e no corpus de vocês, com o estágio 1 de vocês?

---

## Módulo 4 — No corpus do grupo
*trabalho 7 min · conversa 4 min · lembrete: escolhe-se no dev; o teste roda uma vez; o grupo decide*

**O experimento:** estágio 1 = o `cfg$modelo` do grupo; estágio 2 = cobertura no top-$k$, $k$ escolhido **só no dev**; **teste** uma vez; MAP (*mean average precision*, a média dos AP) e nDCG antes e depois; um caso em que ajudou e um em que atrapalhou, **lendo os textos**. Sem números: o corpus é de vocês.

**Preparação:** rodem as duas primeiras células da Parte D da Aula 08 (no `aula08.ipynb` do grupo), trocando `motor08` por `motor09`: criam `cfg`, `docs`, `ix`, `qrels`, `nec`, `consultas`, `usar`. Colem **só a função** `cobertura` (a linha `cv <- …` usa o `qt` do Módulo 1; sem ele, o R pega a função `qt` de estatística e para com *'match' requires vector arguments*).

```r
# sem a decisao da Aula 07 ou da 08 no config.R: os valores padrao do curso
if (is.null(cfg$modelo)) cfg$modelo <- "bm25"   # estagio 1 = BM25 (quem nao fez a Aula 07)
if (is.null(cfg$lsa_k))  cfg$lsa_k  <- 2        # so usado com modelo "lsa" ou "hibrido"
if (is.null(cfg$rrf_c))  cfg$rrf_c  <- 60       # so usado com modelo "hibrido"
if (is.null(cfg$janela)) cfg$janela <- 3        # janela da proximidade (Aula 08)
estagio1 <- function(texto, ix, cfg, m) {                       # o motor do grupo (Parte D)
  rb <- ranking_bm25(texto, ix, cfg)                            # BM25 com k1 e b do grupo
  if (cfg$modelo == "bm25") return(rb)                          # "bm25": pronto
  rl <- ranking_lsa(texto, ix, cfg, m)                          # LSA da Aula 07
  if (cfg$modelo == "lsa") rl else rrf(rb, rl, c = cfg$rrf_c)   # "lsa" ou hibrido
}
m <- if (cfg$modelo == "bm25") NULL else lsa(ix, cfg$lsa_k)     # LSA so se usado
```
```r
dev   <- intersect(usar, nec$consulta[nec$conjunto == "dev"])          # aqui se escolhe
teste <- intersect(usar, nec$consulta[nec$conjunto == "teste"])        # so no fim
rks <- lapply(consultas[usar], function(tx) estagio1(tx, ix, cfg, m))  # estagio 1, uma vez
qts <- lapply(consultas[usar], function(tx) preparar(tx, cfg))         # tokens do grupo
sapply(qts, function(x) length(unique(x)))                             # 1 termo = nada muda
```
```r
rerank_cob <- function(rk, qt, ix, k) {                      # estagio 2 nos k candidatos
  top <- head(names(rk), k)                                  # os candidatos
  sc  <- sapply(ix$tokens[top], function(dt) cobertura(qt, dt, ix$idf_bm25))   # IDF do corpus
  reordenar(rk, k, sc)                                       # k = 0: devolve o estagio 1
}
med <- function(q, k, rks, qts, qrels, ix, limiar)           # AP e nDCG de UMA consulta
  metricas(rerank_cob(rks[[q]], qts[[q]], ix, k), qrels[[q]], limiar)[c("AP", "nDCG_grad")]
```
```r
grade <- sapply(c(0, 3, 5, 10), function(k)                   # k = 0: estagio 1 sozinho
  rowMeans(sapply(dev, function(q) med(q, k, rks, qts, qrels, ix, cfg$limiar))))   # media no dev
colnames(grade) <- paste0("k", c(0, 3, 5, 10)); round(grade, 3)   # MAP e nDCG
ap0 <- sapply(dev, function(q) med(q, 0, rks, qts, qrels, ix, cfg$limiar)[["AP"]])   # estagio 1
ap1 <- sapply(dev, function(q) med(q, 5, rks, qts, qrels, ix, cfg$limiar)[["AP"]])   # k = 5 (troquem)
dev[ap1 > ap0]; dev[ap1 < ap0]                                # ajudou; atrapalhou
```

Leiam uma consulta de cada lista (`q <- "q03"`, troquem): antes, `docs[names(rks[[q]])[1:5]]`; depois, `docs[rerank_cob(rks[[q]], qts[[q]], ix, 5)[1:5]]`. Subiu o que responde? O grupo escolhe $k$ (ou $k = 0$), diz por quê, e só então:

```r
k_esc <- 5                                                     # O QUE O GRUPO ESCOLHEU (exemplo)
round(sapply(teste, function(q) c(antes  = med(q, 0, rks, qts, qrels, ix, cfg$limiar)[["AP"]],
                                  depois = med(q, k_esc, rks, qts, qrels, ix, cfg$limiar)[["AP"]])), 3)
```

**Exemplos que você mostra:**

- 8 documentos, BM25: a grade toda igual ao $k = 0$ (Módulo 2) — **empate com o estágio 1 é resultado**, não erro;
- com as stopwords da Aula 03 tiradas, `"modelo de recuperacao"` vira `modelo recuperacao` e `d1`, `d2`, `d3`, `d4` ficam **todos** com $0{,}5$ — mais empates.

> **Erro previsto:** `teste` vazio. Sinal: a última linha para com *non-numeric argument to mathematical function*. Reação: não há consulta de teste com relevante; o relato de teste fica pendente na ficha.

> **Checkpoint 4.** *No dev, a cobertura empatou com o estágio 1 em todo $k$, e metade das consultas tem um termo. O que o grupo relata?*
> Esperado: com um termo, a cobertura vale 0 ou 1, o que o estágio 1 já ordenou; nas outras, os empates devolvem o estágio 1. Relata-se "sem ganho, $k = 0$", com os números e a ressalva; não se procura $k$ no teste.

---
---

# PARTE C — Teste final: uma pergunta por módulo

Depois do Módulo 4, uma por vez; diga se acertou e, em uma linha, o que faltou.

| módulo | pergunta | esperado |
|---|---|---|
| **1** | `"avaliacao da busca"`: $\text{idf}$ de `avaliacao` e de `da` $= 1{,}792$, de `busca` $= 1{,}281$. Cobertura de `d5` (só `busca`) e de `d7` (os três)? | `d5`: $\frac{1{,}281}{4{,}865} = 0{,}263$; `d7`: $1$ |
| **2** | Por que reordenar o BM25 pela cobertura raramente muda o topo? | o BM25 já soma o IDF dos termos presentes; quem cobre mais termos raros já tem BM25 maior; nos empates, fica o estágio 1 |
| **3** | Consulta de 2 termos com IDFs diferentes: quantos valores a cobertura pode dar? E com IDFs iguais? | $2^2 = 4$ (0, um, outro, 1); iguais, 3 |
| **4** | Por que $k$ se escolhe no dev e não no teste? | escolher olhando o teste é ajustar no teste: o número deixa de medir consultas novas |

---

# Fechamento

1. **Perguntas guardadas:** responda as curtas; encaminhe as de outras aulas (Aula 09: combinar sinais com pesos aprendidos).
2. **Consolidado** — avise que está gerando. Bloco de código Markdown, até 800 palavras, três partes, primeira pessoa, LaTeX, sem código, **sem a seção "Estado do R"** (quem a escreve é o R):

```markdown
# Consolidado — PI III — Aula 08 — Tema 3 (cobertura) — <data>
*guia de tema versão 1 · tutora: <qual LLM> · grupo: <nome> · presentes: <nomes>*

## 1. O que foi passado
- M1 — cobertura à mão: `d1`, `d2`, `d3` $0{,}581$; `d4` $0{,}419$
- M2 — BM25 reordenado: AP $0{,}833$ em todo $k$; cosseno, $k = 4$: $0{,}5 \to 0{,}583$
- M3 — empates ($2^n$ valores), uma palavra, quem desempata quem
- M4 — corpus do grupo: <MAP dev antes/depois; k; teste; ajudou em …; atrapalhou em …>

## 2. Como foi o aprendizado — opinião da tutora
<um parágrafo: a conta à mão saiu? entenderam por que nada mudou? leram os textos?>
**Teste final:** acertou M<lista>; a revisar M<lista> — <o que faltou>.

## 3. Observações para a frente
<para a apresentação: o número principal e o caso lido; perguntas guardadas — aula>
```

3. **Passos de fechamento**, logo abaixo do consolidado:
   1. Copie o bloco e salve como **`aula08_tema_consolidado.md`**.
   2. No Colab, sem fechar a sessão, envie o arquivo; `list.files()` tem que mostrá-lo solto, com esse nome.
   3. Rode `anexar_estado("aula08_tema_consolidado.md")`.
   4. Baixe de volta e confira que a seção "Estado do R" apareceu no fim.
   5. Envie ao repositório do grupo, em **`consolidados/aula08_tema/`**.
