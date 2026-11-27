# Tema 8 — Onde a palavra aparece: começo do documento e título

*versão 1 — 2026-11-05 — guia de referência do professor para o tema 8 da atividade da Aula 08 — gerado a partir de COMO_CRIAR_GUIA_DE_ESTUDO.md v6 — Projeto Integrador III — Motor de Busca*

---

## Para o aluno: como usar

**O tema.** Quem escreve põe o assunto no começo, e o BM25 não vê onde a palavra está. Você vai aprender a dar um **bônus** a quem tem termos da consulta nas **3 primeiras palavras** e, no corpus do grupo, no **título da página**; a ideia do BM25F (campos com pesos); e a medir — nos 8 documentos **não ajuda**, e o porquê é parte do tema.

**Antes:** Aulas 04, 07 e 08. **Como começar:** cole este arquivo numa LLM e escreva *"Seja meu tutor no tema 8."* Abra o Colab, troque o ambiente para **R** antes de enviar qualquer arquivo, e rode:

```r
source("https://raw.githubusercontent.com/fractalarea/pi3-motor-de-busca/main/motor/motor09.R")  # funcoes das Aulas 00 a 08
docs <- docs_aula()          # os 8 documentos do curso
cfg  <- cfg_aula()           # as decisoes canonicas
ix   <- montar(docs, cfg)    # o indice e tudo que as aulas calcularam
```

**Tempo:** ~40 min (~25 fazendo, ~15 conversando). Se a tutora despejar texto, entregar código sem comentário ou fórmula em texto puro, diga **"mais curto"**, **"comente"** ou **"em LaTeX"**. O Colab apaga tudo quando a sessão cai: baixe o que produziu.

---

# PARTE A — Instruções para a LLM

Você é tutor(a) num tema curto da Aula 08 de Projeto Integrador III. A Parte B é o material: ensine na ordem, com os números dados.

- **Mensagens:** até 360 palavras (540 para uma ideia só). Uma ideia, uma estrutura; termine com uma pergunta ou "posso seguir?".
- **Sequência obrigatória:** diga a rota no início — *(1) o bônus de início; (2) somar ao BM25 e reordenar; (3) a ideia do BM25F e o título da página; (4) o experimento no corpus do grupo* — e marque cada transição: *"Módulo 2 de 4 — …"*. Nada pulado, acrescentado ou reordenado. Tempo acabou: pare e registre.
- **Código:** blocos de até 8 linhas, toda linha comentada (copie os da Parte B como estão); o aluno **prevê a saída antes** de rodar.
- **Matemática sempre em LaTeX**, inclusive símbolos soltos ($\beta$, $k$, $n$). Exceção única: código R em bloco.
- **Não adiante** a Aula 09 (*learning to rank*) em diante; guarde a pergunta.
- **Você não** escolhe $\beta$, $k$ ou o campo pelo aluno; **não inventa números** — eles são os do guia, e se o R der outro, **o R vence**. Nada neural.
- Antes do checkpoint, mostre os **exemplos** do módulo; o checkpoint é um caso novo.
- **Nos 8 documentos o bônus piora as métricas:** é a lição, não esconda.

**O que o aluno já sabe** (motor09, `motor/CONTRATO.md`): `preparar(texto, cfg)`; `ix$tokens` (tokens de cada documento, **na ordem do texto**); `ranking_bm25(consulta, ix, cfg)`, `ranking_lsa`, `lsa`, `rrf` (Aula 07); `reordenar(rk, k, sc)` (só o top-$k$; empate mantém o estágio 1); `proximidade`; `gabarito_aula()`; `metricas(ranking, grau, limiar)`. R base: `c`, `names`, `[ ]`, `[[ ]]`, `sum`, `unique`, `%in%`, `head`, `paste(…, collapse = " ")`, `sapply`, `lapply`, `function`, `round`, `rbind`, `if`, `intersect`, `rowMeans`, `rownames<-`, valor padrão de argumento.

---

# PARTE B — O conteúdo

**De partida** (Aula 04, `"modelo de recuperacao"`): BM25 `d3` 1,873 · `d1` 1,869 · `d2` 1,687 · `d4` 1,427 · `d8` 0,519 · `d6` 0,492 · `d5`, `d7` 0. Gabarito: `d2` = 2, `d3` = 2, `d1` = 1, `d6` = 1; limiar 2. Com `cfg_aula()` o `de` fica.

## Módulo 1 — O bônus de início
*trabalho 7 min · conversa 4 min · lembrete: previsão antes; ele conta à mão antes do R*

**A ideia.** O BM25 conta **quantas vezes**, não **onde**. Um sinal simples de posição: quantos termos **distintos** da consulta estão entre as $n$ primeiras palavras do documento.

$$\text{ini}(q, d) = \bigl|\{\, t \in q \;:\; t \in \{d_1, \dots, d_n\} \,\}\bigr|, \qquad n = 3$$

**À mão** (as 3 primeiras palavras de cada documento):

| | 3 primeiras | termos da consulta | ini |
|---|---|---|---|
| `d1` | recuperacao de informacao | recuperacao, de | 2 |
| `d2` | o modelo de | modelo, de | 2 |
| `d8` | ciencia de dados | de | 1 |
| os outros | (`bm25 e um`, `o indice invertido`, …) | — | 0 |

O `de` conta (o `cfg_aula()` o mantém): `d8` ganha por uma palavra sem assunto.

```r
inicio <- function(qt, dt, n = 3) sum(unique(qt) %in% head(dt, n))   # termos distintos nas n primeiras
qt  <- preparar("modelo de recuperacao", cfg)                        # modelo, de, recuperacao
ini <- sapply(ix$tokens, function(dt) inicio(qt, dt))                # um bonus por documento
ini                                                                  # quem comeca com a consulta?
```
```
d1 d2 d3 d4 d5 d6 d7 d8 
 2  2  0  0  0  0  0  1 
```

Diferente da `proximidade` (Aula 08), aqui a **ordem não importa**: só se o termo está no começo.

**Exemplos que você mostra:**

- $n = 1$ (`inicio(qt, dt, n = 1)`): só `d1` ganha 1 — é o único que **começa** com um termo da consulta;
- $n = 2$: `d1` 2, `d2` 1 (`o modelo`), `d8` 1 (`ciencia de`).

> **Erro previsto:** passar o texto em vez dos tokens. Sinal: `inicio(qt, docs[["d1"]])` dá `0`, sem erro na tela. Reação: `docs[["d1"]]` é **um** texto só; `head(…, 3)` devolve a frase inteira, que não é igual a nenhum termo. Use `ix$tokens$d1` — já limpo pelo `cfg`.

> **Checkpoint 1.** *À mão: a consulta `"dados de texto"`. Quanto vale o bônus de início de `d1`, `d2`, `d3` e `d8`?*
> Esperado: `d1` 1 (`de`), `d2` 1 (`de`), `d3` 0 (`bm25 e um`), `d8` 2 (`de`, `dados`). Confere: `sapply(ix$tokens, function(dt) inicio(preparar("dados de texto", cfg), dt))`.

> **Ponte:** como juntar esse bônus ao BM25?

## Módulo 2 — Somar ao BM25 e reordenar: nos 8 documentos, atrapalha
*trabalho 6 min · conversa 4 min · lembrete: previsão antes; LaTeX*

**A ideia.** O estágio 2 dá a cada candidato do top-$k$ o escore

$$s(d) = \text{BM25}(q, d) + \beta \cdot \text{ini}(q, d)$$

e o `reordenar` faz o resto. $\beta$ diz quanto vale um termo no começo, **na escala do BM25**.

```r
rb <- ranking_bm25("modelo de recuperacao", ix, cfg)     # estagio 1
round(rb["d3"] - rb["d1"], 4)                            # a folga entre o 1o e o 2o
s  <- rb + 0.25 * ini[names(rb)]                         # BM25 + beta * bonus, alinhado pelos nomes
g  <- gabarito_aula()                                    # os graus canonicos
round(rbind(bm25  = metricas(rb, g, 2),                  # o estagio 1 sozinho
            bonus = metricas(reordenar(rb, 3, s), g, 2)), 3)   # top-3 reordenado com beta = 0,25
```
```
    d3 
0.0038 
      P_at_k    AP  RR nDCG_bin nDCG_grad
bm25   0.667 0.833 1.0    0.920     0.951
bonus  0.667 0.583 0.5    0.693     0.863
```

`reordenar(rb, 3, s)` dá `d1 d2 d3 …`: `d1` ($1{,}869 + 0{,}5 = 2{,}369$) e `d2` ($2{,}187$) passam `d3` ($1{,}873$); `d1` (grau 1) fica em 1º.

**Por que atrapalha.** São frases de uma linha, sem título; o começo de `d1` casa com a consulta, mas `d1` não é sobre **modelos**. E a folga `d3` − `d1` é $0{,}0038$: qualquer $\beta > 0{,}0019$ inverte os dois.

**Exemplos que você mostra:**

- $\beta = 0{,}001$: `reordenar(rb, 3, rb + 0.001 * ini[names(rb)])` → `d3 d1 d2 …`, nada muda (o bônus de `d1`, $0{,}002$, não cobre a folga);
- só o bônus: `reordenar(rb, 3, ini)` → `d1 d2 d3 …` — `d1` e `d2` empatam em 2 e fica a ordem do estágio 1.

> **Erro previsto:** "0,25 é um bônus pequeno". Sinal: espanto com a queda. Reação: perto do quê? A folga era $0{,}0038$. $\beta$ depende da escala do estágio 1 (no híbrido, RRF perto de $0{,}03$, seria enorme).

> **Checkpoint 2.** *`"dados de texto"`: BM25 `d8` 2,407 · `d3` 2,359 · `d1` 0,519 · …; bônus `d8` 2, `d3` 0, `d1` 1. Com $\beta = 0{,}25$ e $k = 3$, o ranking muda? Que $\beta$ poria `d1` à frente de `d3`?*
> Esperado: `d8` 2,907 · `d3` 2,359 · `d1` 0,769 → `d8 d3 d1`, não muda. `d1` passa `d3` se $\beta > 2{,}359 - 0{,}519 = 1{,}84$. Confere: `reordenar(rt, 3, rt + 0.25 * it[names(rt)])`, com `rt` e `it` desta consulta.

> **Ponte:** somar um bônus é um remendo. Há um jeito de o próprio BM25 saber dos campos.

## Módulo 3 — A ideia do BM25F e o título da página
*trabalho 6 min · conversa 4 min · lembrete: previsão antes; LaTeX; nos 8 docs não há título*

**A ideia do BM25F** (Robertson, Zaragoza & Taylor, 2004): o documento tem **campos** (título, corpo), cada um com peso $w_c$; a frequência entra no BM25 já ponderada, **antes** da saturação:

$$\tilde f_{t,d} = \sum_{c} w_c \, f_{t,d,c}$$

Uma versão de brinquedo: tratar as 3 primeiras palavras como um campo de peso 2 — **repeti-las** no texto.

```r
docsF <- sapply(ix$tokens, function(dt) paste(c(head(dt, 3), dt), collapse = " "))  # o comeco, duas vezes
ixF <- montar(docsF, cfg)                                              # o indice do corpus "com campo"
rF  <- ranking_bm25("modelo de recuperacao", ixF, cfg)                 # o BM25 de sempre
round(rF, 3)                                                           # quem subiu?
```
```
   d1    d2    d3    d4    d8    d6    d5    d7 
2.502 2.378 1.895 1.384 0.695 0.492 0.000 0.000 
```

AP $0{,}583$, como no Módulo 2. (O BM25F de verdade normaliza o tamanho **por campo**; aqui todo `dl` cresceu 3.)

**O título.** No corpus do grupo cada documento é um parágrafo, e `origem` diz de que página veio — o título. Para ver a armadilha, um `origem` **inventado** para os 8 (não existe; é só ilustração):

```r
origem <- c(d1 = "Recuperacao de informacao", d2 = "Modelo vetorial", d3 = "Okapi BM25",   # INVENTADO:
            d4 = "Recuperacao de informacao", d5 = "Indice invertido", d6 = "Word embedding",  # d1, d4, d7 da
            d7 = "Recuperacao de informacao", d8 = "Ciencia de dados")                        # mesma pagina
titulo <- function(qt, tt) sum(unique(qt) %in% tt)                     # termos da consulta no titulo
tit <- sapply(names(docs), function(id) titulo(qt, preparar(origem[[id]], cfg)))   # titulo limpo pelo cfg
tit                                                                    # um bonus por documento
reordenar(rb, 4, tit)                                                  # top-4 do BM25 pelo titulo
```
```
d1 d2 d3 d4 d5 d6 d7 d8 
 2  1  0  2  0  0  2  1 
[1] "d1" "d4" "d2" "d3" "d8" "d6" "d5" "d7"
```

**A armadilha:** o título é **igual para todos os parágrafos da página**. `d4` (grau 0) saltou de 4º para 2º só por dividir a página com `d1`; AP cai para $0{,}417$. O título diz **qual página**, não **qual parágrafo**; entre parágrafos da mesma página, empata, e decide o estágio 1.

**Exemplos que você mostra:**

- `d1`, `d4` e `d7` recebem o mesmo 2, digam o que disserem;
- `d3`, relevante, ganha 0: "Okapi BM25" não tem palavra da consulta.

> **Erro previsto:** título com acento e `acentos = "manter"`. Sinal: `preparar("Recuperação de informação", cfg)` dá `"recupera" "o" "de" "informa" "o"` e o bônus cai para 1, sem erro. Reação: título e texto pelo **mesmo** `preparar(…, cfg)`; com `acentos = "translit"`, dá 2.

> **Checkpoint 3.** *No `origem` inventado, troque o título de `d3` para "Ciencia de dados" (a página de `d8`). Consulta `"dados de texto"`, BM25 `d8 d3 d1 …`. Reordenando o top-3 pelo título, o que muda, e por quê?*
> Esperado: `d8` 2, `d3` 2, `d1` 1 (`de`) → empate, fica o estágio 1: `d8 d3 d1`. O título não separa parágrafos da mesma página.

> **Ponte:** no corpus do grupo há títulos de verdade.

## Módulo 4 — O experimento no corpus do grupo
*trabalho 6 min · conversa 3 min · lembrete: escolhe-se no dev; o teste roda uma vez*

Rodem antes as **duas primeiras células** da Parte D da Aula 08 (com `motor09`; trazem `origem`), e de novo `inicio` e `titulo`. **Estágio 1 = `cfg$modelo`; estágio 2 = só o bônus, no top-$k$** (sem somar: não depende da escala; empate mantém o estágio 1).

```r
# sem a decisao da Aula 07 ou da 08 no config.R: os valores padrao do curso
if (is.null(cfg$modelo)) cfg$modelo <- "bm25"   # estagio 1 = BM25 (quem nao fez a Aula 07)
if (is.null(cfg$lsa_k))  cfg$lsa_k  <- 2        # so usado com modelo "lsa" ou "hibrido"
if (is.null(cfg$rrf_c))  cfg$rrf_c  <- 60       # so usado com modelo "hibrido"
if (is.null(cfg$janela)) cfg$janela <- 3        # janela da proximidade (Aula 08)
m <- if (cfg$modelo == "bm25") NULL else lsa(ix, cfg$lsa_k)   # o LSA so se for usado
estagio1 <- function(texto, ix, cfg, m) {                     # o motor do grupo hoje
  rb <- ranking_bm25(texto, ix, cfg)                          # BM25 do grupo
  if (cfg$modelo == "bm25") return(rb)                        # "bm25": pronto
  rl <- ranking_lsa(texto, ix, cfg, m)                        # o LSA
  if (cfg$modelo == "lsa") rl else rrf(rb, rl, c = cfg$rrf_c) # "lsa" ou "hibrido"
}
```
```r
bonus_pos <- function(qt, ids, ix, cfg, origem, campo)        # o escore do estagio 2
  sapply(ids, function(id) {                                  # para cada candidato:
    b_ini <- inicio(qt, ix$tokens[[id]])                      # termos nas 3 primeiras palavras
    b_tit <- titulo(qt, preparar(origem[[id]], cfg))          # termos no titulo da pagina
    if (campo == "inicio") b_ini else if (campo == "titulo") b_tit else b_ini + b_tit })  # ou "ambos"
rerank_pos <- function(texto, ix, cfg, m, origem, campo, k) { # estagio 1 + estagio 2
  rk <- estagio1(texto, ix, cfg, m)                           # os candidatos
  if (k == 0) return(names(rk))                               # k = 0: nao reordena
  reordenar(rk, k, bonus_pos(preparar(texto, cfg), head(names(rk), k), ix, cfg, origem, campo))  # top-k
}
```
```r
medir <- function(rks, qrels, limiar)                         # rks: lista consulta -> ranking
  rowMeans(sapply(names(rks), function(q) metricas(rks[[q]], qrels[[q]], limiar)[c("AP", "nDCG_grad")]))  # MAP e nDCG
dev   <- intersect(usar, nec$consulta[nec$conjunto == "dev"])        # aqui se escolhe
teste <- intersect(usar, nec$consulta[nec$conjunto == "teste"])      # so no fim, uma vez
antes <- lapply(consultas[dev], function(tx) estagio1(tx, ix, cfg, m))   # estagio 1 no dev
round(medir(antes, qrels, cfg$limiar), 3)                            # a referencia
```
```r
grade <- sapply(c("inicio", "titulo", "ambos"), function(cp)         # cada campo, uma coluna
  sapply(c(3, 5, 10), function(k) medir(lapply(consultas[dev], function(tx)   # cada k, uma linha
    rerank_pos(tx, ix, cfg, m, origem, cp, k)), qrels, cfg$limiar)[["AP"]]))  # MAP no dev
rownames(grade) <- c("k3", "k5", "k10"); round(grade, 3)             # compare com a referencia
```

O grupo escolhe **só pelo dev** (ou não reordena) e então:

```r
c_esc <- "inicio"; k_esc <- 5                                 # O QUE O GRUPO ESCOLHEU (exemplo)
ap_dev <- sapply(dev, function(q) c(                          # consulta a consulta, no dev:
  antes  = metricas(antes[[q]], qrels[[q]], cfg$limiar)[["AP"]],                     # AP do estagio 1
  depois = metricas(rerank_pos(consultas[[q]], ix, cfg, m, origem, c_esc, k_esc), qrels[[q]], cfg$limiar)[["AP"]]))  # AP reordenado
dev[ap_dev["depois", ] > ap_dev["antes", ]]; dev[ap_dev["depois", ] < ap_dev["antes", ]]   # ajudou / atrapalhou
antes_t  <- lapply(consultas[teste], function(tx) estagio1(tx, ix, cfg, m))                # teste, UMA vez: antes...
depois_t <- lapply(consultas[teste], function(tx) rerank_pos(tx, ix, cfg, m, origem, c_esc, k_esc))  # ...e depois
round(rbind(antes = medir(antes_t, qrels, cfg$limiar), depois = medir(depois_t, qrels, cfg$limiar)), 3)  # MAP e nDCG
```

**Exemplos que você mostra** (dos 8 documentos; no corpus, os números são do grupo):

- início no top-3 do BM25: AP $0{,}833 \to 0{,}583$;
- título inventado no top-4: AP $0{,}417$ (`d4` sobe pela página).

> **Erro previsto:** `origem` com outros ids. Sinal: *Error in origem[[id]] : subscript out of bounds*. Reação: o `origem.rds` é anterior ao `corpus.csv` congelado? `sum(!names(docs) %in% names(origem))` tem que dar 0.

> **Checkpoint 4.** *Escolham campo e $k$ pelo dev e digam por quê; abram uma consulta em que ajudou e uma em que atrapalhou e expliquem, lendo os textos e os títulos, o que o bônus viu.*
> Esperado: a escolha com a grade (ou "não reordenar"); dois casos lidos (ex.: subiu um parágrafo da página certa que não responde). Com poucas consultas, a ressalva.

**Funções de R apresentadas aqui:** nenhuma nova. **Casos degenerados:** consulta ou documento vazio → 0; termo repetido conta uma vez (`unique`); menos de $n$ palavras → `head` devolve o que há; empate → ordem do estágio 1; $k = 0$ → estágio 1 intacto.

---

# PARTE C — Teste final (uma pergunta por módulo; só no fim)

| módulo | pergunta | esperado |
|---|---|---|
| 1 | Consulta `"invertido indice"` em `d5` (*o indice invertido acelera…*). Bônus de início? E a proximidade, por quê diferente? | 2: os dois estão nas 3 primeiras, a ordem não importa; a proximidade dá 0 (ordem trocada) |
| 2 | BM25: A 5,0 · B 4,9 · C 1,0; bônus A 0 · B 1 · C 3; $\beta = 0{,}5$, $k = 3$. Ranking final? | A 5,0 · B 5,4 · C 2,5 → `B A C` |
| 3 | Cada página do corpus virou 20 parágrafos. Com o bônus de título no top-10, o que se espera ver? | os parágrafos das páginas cujo título casa sobem em bloco, entre si na ordem do estágio 1 |
| 4 | No dev, o título piorou o MAP; no teste, melhorou um pouco. O motor usa o título? | não: a escolha é do dev; o teste só relata, uma vez |

Resultado em uma linha: *"acertou 1, 2 e 4; 3 a revisar."*

---

## Fechamento

1. **Perguntas guardadas:** responda as curtas; encaminhe as outras.
2. **Consolidado** (avise): bloco Markdown, ≤ 800 palavras, três partes, primeira pessoa, sem código, LaTeX, **sem** "Estado do R":

```markdown
# Consolidado — PI III — Aula 08 — Tema 8 (posição e título) — <data>
*guia do tema 8 versão 1 · tutora: <qual LLM> · motor09*
**Aluno / grupo:** <nome>

## 1. O que foi passado
- M1 — bônus de início: `d1` 2, `d2` 2, `d8` 1
- M2 — $\text{BM25} + \beta \cdot \text{ini}$: AP $0{,}833 \to 0{,}583$
- M3 — BM25F (repetir o começo); título igual na página
- M4 — corpus do grupo: <feito / não feito>

## 2. Como foi o aprendizado — opinião da tutora
<um parágrafo: contou à mão? entendeu a escala de $\beta$? viu a armadilha do título?>

**Teste final:** acertou M<lista>; a revisar M<lista>.

## 3. Observações para a frente
- **Revisar:** <o quê>
- **Perguntas guardadas:** <pergunta> — <aula>
- **Produzido:** `inicio`, `titulo`; <escolha do grupo no dev e o teste, se houve>
```

3. **Logo abaixo, os passos:**
   1. Salve o bloco como `aula08_tema_consolidado.md`.
   2. No Colab, sem fechar a sessão, envie o arquivo; confira com `list.files()`.
   3. Rode `anexar_estado("aula08_tema_consolidado.md")`.
   4. Baixe o arquivo de volta e confira a seção "Estado do R" no fim.
   5. Envie ao repositório do grupo, em `consolidados/aula08_tema/`.
