# Tema 7 — Combinar escores: notas ou posições?

*versão 1 — 2026-11-05 — guia de referência do professor para o tema 7 da atividade da Aula 08 — gerado a partir de COMO_CRIAR_GUIA_DE_ESTUDO.md v6 — Projeto Integrador III — Motor de Busca*

---

## Para o aluno: como usar

**O tema.** Na Aula 07 a RRF (*reciprocal rank fusion*) fundiu BM25 e LSA pelas **posições**. E pelas **notas** (os escores), postas na mesma escala? Você vai aprender a normalizar (min-max, *z-score*), somar com pesos, comparar com a RRF nos 8 documentos e montar o experimento no corpus do grupo.

**Antes:** Aulas 04, 07 e 08. **Como começar:** cole este arquivo numa LLM e escreva *"Seja meu tutor no tema 7."* Abra o Colab, troque o ambiente para **R** antes de enviar qualquer arquivo, e rode:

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
- **Sequência obrigatória:** diga a rota no início — *(1) notas em escalas diferentes e o min-max; (2) z-score, LSA negativo e normalização por consulta; (3) notas × posições, e os pesos; (4) o experimento no corpus do grupo* — e marque cada transição: *"Módulo 2 de 4 — …"*. Nada pulado, acrescentado ou reordenado. Tempo acabou: pare e registre.
- **Código:** blocos de até 8 linhas, toda linha comentada (copie os da Parte B como estão); o aluno **prevê a saída antes** de rodar.
- **Matemática sempre em LaTeX**, inclusive símbolos soltos ($\alpha$, $k$, $\mu$). Exceção única: código R em bloco.
- **Não adiante** a Aula 09 (*learning to rank*) em diante; guarde a pergunta.
- **Você não** escolhe normalização, $\alpha$ ou $k$ pelo aluno; **não inventa números** — eles são os do guia, e se o R der outro, **o R vence**. Nada neural.
- Antes do checkpoint, mostre os **exemplos** do módulo; o checkpoint é um caso novo.

**O que o aluno já sabe** (motor09, `motor/CONTRATO.md`): `ranking_bm25(consulta, ix, cfg)` e `ranking_lsa(consulta, ix, cfg, modelo)` (escores com nomes, do maior ao menor); `lsa(ix, k)`; `rrf(..., c = 60)`; `reordenar(rk, k, sc)` (só o top-$k$; empate mantém o estágio 1); `gabarito_aula()`; `metricas(ranking, grau, limiar)`. R base: `c`, `names`, `[ ]`, `[[ ]]`, `sort(decreasing = …)`, `sapply`, `lapply`, `function`, `round`, `rbind`, `t`, `min`, `max`, `mean`, `intersect`, `rowMeans`, `if`, `&&`, `rownames<-`, valor padrão de argumento.

---

# PARTE B — O conteúdo

**Os números de partida** (Aulas 04 e 07, consulta `"modelo de recuperacao"`):

| | d3 | d1 | d2 | d4 | d8 | d6 | d5 | d7 |
|---|---|---|---|---|---|---|---|---|
| BM25 | 1,873 | 1,869 | 1,687 | 1,427 | 0,519 | 0,492 | 0 | 0 |
| LSA $k=2$ | 0,960 | 0,397 | 1,000 | 0,096 | 0,960 | 0,900 | 0,474 | −0,039 |

Gabarito: `d2` = 2, `d3` = 2, `d1` = 1, `d6` = 1; limiar 2.

## Módulo 1 — Notas em escalas diferentes e o min-max
*trabalho 7 min · conversa 4 min · lembrete: previsão antes; LaTeX; código comentado*

**A ideia.** O BM25 vai de 0 a 1,873; o cosseno do LSA, de −0,039 a 1. Somados crus, quem tem a escala maior manda. O **min-max** leva cada lista para $[0, 1]$ **dentro da consulta**:

$$\text{mm}(s_d) = \frac{s_d - \min_{d'} s_{d'}}{\max_{d'} s_{d'} - \min_{d'} s_{d'}}, \qquad S(d) = \text{mm}_{\text{BM25}}(d) + \text{mm}_{\text{LSA}}(d)$$

**À mão, `d1`:** BM25 $\frac{1{,}869 - 0}{1{,}873 - 0} = 0{,}998$; LSA $\frac{0{,}397 + 0{,}039}{1 + 0{,}039} = 0{,}420$; $S = 1{,}417$.

```r
rb <- ranking_bm25("modelo de recuperacao", ix, cfg)               # estagio 1 lexico (Aula 04)
r2 <- ranking_lsa("modelo de recuperacao", ix, cfg, lsa(ix, 2))    # LSA k = 2 (Aula 07)
d  <- names(docs)                                                  # d1 ... d8: uma ordem fixa para alinhar
minmax <- function(s) (s - min(s)) / (max(s) - min(s))             # 0 = o pior DESTA consulta; 1 = o melhor
smm <- sort(minmax(rb)[d] + minmax(r2)[d], decreasing = TRUE)      # soma das notas normalizadas
round(smm, 3)                                                      # o ranking fundido
```
```
   d3    d2    d1    d8    d6    d4    d5    d7 
1.961 1.901 1.417 1.238 1.167 0.892 0.493 0.000 
```

Na soma crua (`rb[d] + r2[d]`), `d4` (BM25 alto, LSA 0,096) fica em 4º, com $1{,}523$; normalizado, desce para 6º.

```r
g <- gabarito_aula()                                               # os graus canonicos
round(rbind(bm25 = metricas(rb, g, 2), lsa = metricas(r2, g, 2),   # cada modelo sozinho...
            minmax = metricas(smm, g, 2)), 3)                      # ...e a fusao por notas
```
```
       P_at_k    AP RR nDCG_bin nDCG_grad
bm25    0.667 0.833  1     0.92     0.951
lsa     0.667 1.000  1     1.00     0.966
minmax  0.667 1.000  1     1.00     0.990
```

**Exemplos que você mostra:**

- `d3`: $1 + 0{,}961 = 1{,}961$ — topo nas duas listas;
- `d7`: $0 + 0 = 0$ — o $-0{,}039$ do LSA virou 0.

> **Erro previsto:** somar sem alinhar. Sinal: `round(minmax(rb) + minmax(r2), 3)` dá `d3 2.000 · d1 1.959 · d2 1.862 …` — sem erro. Reação: as listas vêm em ordens diferentes; o R soma **por posição** (`d3` do BM25 com `d2` do LSA) e guarda os nomes da primeira. O `[d]` alinha.

> **Checkpoint 1.** *Consulta `"ranqueamento"`: BM25 dá 1,705 a `d3` e 0 a todos os outros; no LSA, o máximo é 0,999 (`d3` e `d8`), `d2` tem 0,949 e o mínimo é −0,353 (`d7`). Quanto vale $S$ de `d2`? E de `d3`?*
> Esperado: `d2`: $0 + \frac{0{,}949 + 0{,}353}{0{,}999 + 0{,}353} = 0{,}963$; `d3`: $1 + 1 = 2$. Confere: `round(minmax(ranking_lsa("ranqueamento", ix, cfg, lsa(ix, 2)))[d], 3)` dá `d2 0.963`.

> **Ponte:** o min-max depende só do pior e do melhor. Há outra régua.

## Módulo 2 — *z-score*, LSA negativo e normalização por consulta
*trabalho 6 min · conversa 4 min · lembrete: previsão antes; LaTeX*

**A ideia.** O ***z-score*** mede quantos desvios-padrão a nota está acima da média **da consulta**:

$$z(s_d) = \frac{s_d - \mu}{\sigma}, \qquad \mu = \text{média}, \ \sigma = \text{desvio-padrão das } N \text{ notas}$$

BM25: $\mu = 0{,}983$, $\sigma = 0{,}816$; LSA: $\mu = 0{,}593$, $\sigma = 0{,}419$. **À mão, `d3`:** $\frac{1{,}873 - 0{,}983}{0{,}816} = 1{,}090$; $\frac{0{,}960 - 0{,}593}{0{,}419} = 0{,}875$; soma $1{,}965$.

**LSA negativo:** no min-max, o mais negativo vira 0; no *z-score*, negativo é só "abaixo da média". Cosseno negativo **não** é "anti-relevante": não se zera nada antes de normalizar.

**Novo: `sd(x)`** — o desvio-padrão (divide por $N - 1$). **Novo: `||`** — "ou" de um valor só, o par do `&&`.

```r
zscore <- function(s) {                                  # s: escores de UMA consulta
  if (length(s) < 2 || sd(s) == 0) return(s * 0)         # um doc so, ou todos iguais: ninguem se destaca
  (s - mean(s)) / sd(s)                                  # desvios-padrao acima da media
}
sz <- sort(zscore(rb)[d] + zscore(r2)[d], decreasing = TRUE)   # soma dos z, alinhada
round(sz, 3)                                             # o ranking fundido por z
```
```
    d3     d2     d1     d8     d6     d4     d5     d7 
 1.965  1.834  0.617  0.305  0.130 -0.644 -1.492 -2.715 
```

A ordem e as métricas do min-max (AP 1, nDCG graduado 0,990).

**Normalização por consulta.** Min, max, $\mu$ e $\sigma$ são **desta** consulta: o "1" do min-max quer dizer "o melhor aqui", não "relevante". E o conjunto conta: normalizando só o top-3 do BM25, $S$ de `d1` cai de 1,417 para 0,980.

**Exemplos que você mostra:**

- `d7`: $\frac{0 - 0{,}983}{0{,}816} = -1{,}206$ e $\frac{-0{,}039 - 0{,}593}{0{,}419} = -1{,}510$ → $-2{,}715$, o último;
- `round(minmax(ranking_bm25("busca", ix, cfg)), 3)` → `d5 1 · d7 1`, os outros 0: com BM25 1,219 eles valem 1; em `"modelo de recuperacao"`, `d1` com 1,869 vale 0,998.

> **Erro previsto:** consulta fora do vocabulário (`"xyz"`). Sinal: `minmax` dá `NaN` em todos ($0/0$); a soma ordenada sai `named numeric(0)` (o `sort` descarta `NaN`) e `metricas` dá `0 0 0 NA NA`, sem erro. Reação: reescrever o `minmax` com a proteção `if (max(s) == min(s)) return(s * 0)` na primeira linha.

> **Checkpoint 2.** *Uma consulta em que o BM25 dá 3,0 a um documento e 0 aos outros 7. Quanto ele vale no min-max e no *z-score*? Somado a um LSA com $z$ entre $-1{,}5$ e $1$, qual normalização pesa mais esse acerto?*
> Esperado: min-max 1 (os outros 0); $z$: $\mu = 0{,}375$, $\sigma = 1{,}061$, $z = 2{,}475$ (os outros $-0{,}354$). O *z-score* pesa mais o acerto isolado. Confere: `round(zscore(c(3, 0, 0, 0, 0, 0, 0, 0)), 3)`.

> **Ponte:** notas normalizadas × posições da RRF — e quanto pesa cada lado.

## Módulo 3 — Notas × posições, e os pesos
*trabalho 6 min · conversa 4 min · lembrete: previsão antes; escolhe-se no dev*

**Nos 8 documentos, com o gabarito, não há vencedor:** min-max, *z-score* e RRF dão `d3 d2 d1` no topo, AP 1 e nDCG graduado 0,990. A diferença aparece onde há **empates no zero**:

```r
rq <- ranking_bm25("ranqueamento", ix, cfg)                    # so d3 tem o termo; os outros, 0
lq <- ranking_lsa("ranqueamento", ix, cfg, lsa(ix, 2))         # o LSA da a todos um cosseno
names(sort(minmax(rq)[d] + minmax(lq)[d], decreasing = TRUE))  # por notas
names(rrf(rq, lq))                                             # por posicoes
```
```
[1] "d3" "d8" "d2" "d6" "d5" "d1" "d4" "d7"
[1] "d3" "d2" "d1" "d8" "d6" "d5" "d4" "d7"
```

Na RRF, `d1` sobe a 3º: no BM25 tem **0**, mas é o **2º** da lista (empate no zero → ordem do corpus). A posição inventa uma diferença.

**Pesos.** $S(d) = \alpha\,\text{norm}_{\text{BM25}}(d) + (1 - \alpha)\,\text{norm}_{\text{LSA}}(d)$. **Novo:** uma função pode ser **argumento** (`norm`), como no `sapply`.

```r
fundir <- function(r1, r2, norm, alfa = 0.5) {           # norm: minmax ou zscore
  d <- names(r1)                                         # alinha pelos nomes do primeiro ranking
  s <- alfa * norm(r1)[d] + (1 - alfa) * norm(r2)[d]     # alfa = peso do primeiro
  sort(s, decreasing = TRUE)                             # do maior ao menor
}
alfas <- c(0, 0.2, 0.5, 0.8, 1)                          # 0 = so o LSA; 1 = so o BM25
round(t(sapply(alfas, function(a) metricas(fundir(rb, r2, minmax, a), g, 2))), 3)   # uma linha por alfa
```
```
     P_at_k    AP RR nDCG_bin nDCG_grad
[1,]  0.667 1.000  1     1.00     0.966
[2,]  0.667 1.000  1     1.00     0.973
[3,]  0.667 1.000  1     1.00     0.990
[4,]  0.667 1.000  1     1.00     0.982
[5,]  0.667 0.833  1     0.92     0.951
```

Com `zscore` a tabela sai **idêntica**.

**Exemplos que você mostra:**

- $\alpha = 0{,}8$: `d3 d2 d1 d4 …` — AP 1, mas `d4` (grau 0) chega a 4º; nDCG 0,982;
- $\alpha = 1$ é o BM25 sozinho (AP 0,833); $\alpha = 0$, o LSA (AP 1, nDCG 0,966).

> **Erro previsto:** escolher $\alpha = 0{,}5$ por esta tabela. Sinal: *"então 0,5 é o melhor"*. Reação: é **uma** consulta; $\alpha$ e a normalização se escolhem no desenvolvimento, com muitas.

> **Checkpoint 3.** *Em `"ranqueamento"`, `d1` está em 2º no BM25 (escore 0) e em 6º no LSA. Calcule o RRF dele ($c = 60$). Por que, por notas, ele fica em 6º?*
> Esperado: $\frac{1}{62} + \frac{1}{66} = 0{,}0313$ (3º; confere com `round(rrf(rq, lq), 4)`). Por notas, o BM25 dá 0 a ele, igual aos outros seis; só o LSA (0,325 no min-max) conta.

> **Ponte:** decidir pede o corpus do grupo.

## Módulo 4 — O experimento no corpus do grupo
*trabalho 6 min · conversa 3 min · lembrete: escolhe-se no dev; o teste roda uma vez*

Rodem antes as **duas primeiras células** da Parte D da Aula 08 (com `motor09`), e de novo `minmax` (protegida), `zscore` e `fundir`. **Estágio 1 = `cfg$modelo` do grupo; estágio 2 = a nota fundida, só no top-$k$.** Com o híbrido, isto é exatamente notas × posições.

```r
# sem a decisao da Aula 07 ou da 08 no config.R: os valores padrao do curso
if (is.null(cfg$modelo)) cfg$modelo <- "bm25"   # estagio 1 = BM25 (quem nao fez a Aula 07)
if (is.null(cfg$lsa_k))  cfg$lsa_k  <- 2        # so usado com modelo "lsa" ou "hibrido"
if (is.null(cfg$rrf_c))  cfg$rrf_c  <- 60       # so usado com modelo "hibrido"
if (is.null(cfg$janela)) cfg$janela <- 3        # janela da proximidade (Aula 08)
m <- lsa(ix, cfg$lsa_k)                                       # o LSA do grupo
estagio1 <- function(texto, ix, cfg, m) {                     # o motor do grupo hoje
  rb <- ranking_bm25(texto, ix, cfg)                          # BM25 do grupo
  if (cfg$modelo == "bm25") return(rb)                        # "bm25": pronto
  rl <- ranking_lsa(texto, ix, cfg, m)                        # o LSA
  if (cfg$modelo == "lsa") rl else rrf(rb, rl, c = cfg$rrf_c) # "lsa" ou "hibrido"
}
```
```r
fusao <- function(texto, ix, cfg, m, norm, alfa, k) {         # estagio 2 no top-k
  rk <- estagio1(texto, ix, cfg, m)                           # os candidatos
  sc <- fundir(ranking_bm25(texto, ix, cfg), ranking_lsa(texto, ix, cfg, m), norm, alfa)  # a nota
  reordenar(rk, k, sc)                                        # cabeca reordenada + cauda
}
medir <- function(rks, qrels, limiar)                         # rks: lista consulta -> ranking
  rowMeans(sapply(names(rks), function(q) metricas(rks[[q]], qrels[[q]], limiar)[c("AP", "nDCG_grad")]))  # MAP e nDCG medio
```
```r
dev   <- intersect(usar, nec$consulta[nec$conjunto == "dev"])        # aqui se escolhe
teste <- intersect(usar, nec$consulta[nec$conjunto == "teste"])      # so no fim, uma vez
antes <- lapply(consultas[dev], function(tx) estagio1(tx, ix, cfg, m))   # estagio 1 no dev
round(medir(antes, qrels, cfg$limiar), 3)                            # a referencia
grade <- sapply(list(minmax = minmax, zscore = zscore), function(nf)    # cada normalizacao, uma coluna
  sapply(c(0.2, 0.5, 0.8), function(a) medir(lapply(consultas[dev], function(tx)   # cada alfa, uma linha
    fusao(tx, ix, cfg, m, nf, a, 10)), qrels, cfg$limiar)[["AP"]]))   # MAP no dev, k = 10
rownames(grade) <- c(0.2, 0.5, 0.8); round(grade, 3)                 # uma linha por alfa
```

O grupo escolhe **só pelo dev** (ou não funde) e então:

```r
n_esc <- minmax; a_esc <- 0.5; k_esc <- 10                    # O QUE O GRUPO ESCOLHEU (exemplo)
ap_dev <- sapply(dev, function(q) c(                          # consulta a consulta, no dev:
  antes  = metricas(antes[[q]], qrels[[q]], cfg$limiar)[["AP"]],                     # AP do estagio 1
  depois = metricas(fusao(consultas[[q]], ix, cfg, m, n_esc, a_esc, k_esc), qrels[[q]], cfg$limiar)[["AP"]]))  # AP com a fusao
dev[ap_dev["depois", ] > ap_dev["antes", ]]; dev[ap_dev["depois", ] < ap_dev["antes", ]]   # ajudou / atrapalhou
antes_t  <- lapply(consultas[teste], function(tx) estagio1(tx, ix, cfg, m))                # teste, UMA vez: antes...
depois_t <- lapply(consultas[teste], function(tx) fusao(tx, ix, cfg, m, n_esc, a_esc, k_esc))  # ...e depois
round(rbind(antes = medir(antes_t, qrels, cfg$limiar), depois = medir(depois_t, qrels, cfg$limiar)), 3)  # MAP e nDCG
```

**Exemplos que você mostra** (dos 8 documentos; no corpus, os números são do grupo):

- com o BM25 como estágio 1, a fusão por notas no top-3 dá `d3 d2 d1 …` (`reordenar(rb, 3, fundir(rb, r2, minmax))`): AP $0{,}833 \to 1$;
- com o híbrido como estágio 1 (`rrf(rb, r2)`), a nota fundida dá a mesma ordem da RRF, com $k = 3$ ou $k = 8$: nada muda.

> **Erro previsto:** `cfg$modelo` ausente. Sinal: *Error in if (cfg\$modelo == "bm25") return(rb) : argument is of length zero*. Reação: falta a decisão da Aula 07 no `config.R`.

> **Checkpoint 4.** *Escolham normalização e $\alpha$ pelo dev e digam por quê; abram uma consulta em que ajudou e uma em que atrapalhou e expliquem, lendo os textos, o que a nota viu que a posição não via (ou o contrário).*
> Esperado: a escolha com a grade; os dois casos lidos (ex.: empates no zero que a RRF ordena pelo corpus; LSA ruidoso pesando demais). Com poucas consultas, a ressalva.

**Funções de R apresentadas aqui:** `sd`, `||`, função como argumento. **Casos degenerados:** escores todos iguais → `NaN` sem a proteção (Módulo 2); um documento só → `sd` dá `NA`; sem `[d]` → soma por posição, sem aviso.

---

# PARTE C — Teste final (uma pergunta por módulo; só no fim)

| módulo | pergunta | esperado |
|---|---|---|
| 1 | Escores 4, 2, 0 num modelo e 0,9, 0,8, 0,5 no outro (mesmos documentos A, B, C). Fusão por min-max? | A: $1 + 1 = 2$; B: $0{,}5 + 0{,}75 = 1{,}25$; C: $0 + 0 = 0$ |
| 2 | Por que o "1" do min-max de uma consulta não é comparável ao "1" de outra? | min e max são de cada consulta: 1 é "o melhor aqui", seja ele bom ou fraco |
| 3 | O BM25 dá 0 a cinco documentos. O que a RRF faz com eles que a soma de notas não faz? | dá posições diferentes (ordem do corpus) a quem empatou; a nota mantém todos iguais |
| 4 | O grupo achou $\alpha = 0{,}8$ melhor no teste e $0{,}5$ no dev. Qual vai para o motor? | o do dev ($0{,}5$); o teste só relata, uma vez |

Resultado em uma linha: *"acertou 1, 2 e 4; 3 a revisar."*

---

## Fechamento

1. **Perguntas guardadas:** responda as curtas; encaminhe as outras.
2. **Consolidado** (avise): bloco Markdown, ≤ 800 palavras, três partes, primeira pessoa, sem código, LaTeX, **sem** "Estado do R":

```markdown
# Consolidado — PI III — Aula 08 — Tema 7 (combinar escores) — <data>
*guia do tema 7 versão 1 · tutora: <qual LLM> · motor09*
**Aluno / grupo:** <nome>

## 1. O que foi passado
- M1 — min-max; $S(\text{d1}) = 1{,}417$
- M2 — z-score; LSA negativo; por consulta; NaN
- M3 — notas × RRF; $\alpha$; nos 8 docs, empate (AP 1)
- M4 — corpus do grupo: <feito / não feito>

## 2. Como foi o aprendizado — opinião da tutora
<um parágrafo: fez as contas à mão? alinhou pelos nomes? entendeu que um caso não escolhe $\alpha$?>

**Teste final:** acertou M<lista>; a revisar M<lista>.

## 3. Observações para a frente
- **Revisar:** <o quê>
- **Perguntas guardadas:** <pergunta> — <aula>
- **Produzido:** `minmax`, `zscore`, `fundir`; <escolha do grupo no dev e o teste, se houve>
```

3. **Logo abaixo, os passos:**
   1. Salve o bloco como `aula08_tema_consolidado.md`.
   2. No Colab, sem fechar a sessão, envie o arquivo; confira com `list.files()`.
   3. Rode `anexar_estado("aula08_tema_consolidado.md")`.
   4. Baixe o arquivo de volta e confira a seção "Estado do R" no fim.
   5. Envie ao repositório do grupo, em `consolidados/aula08_tema/`.
