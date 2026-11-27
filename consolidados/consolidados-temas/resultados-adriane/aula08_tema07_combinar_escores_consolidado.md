# Consolidado — PI III — Aula 08 — Tema 7 (combinar escores) — 2026-11-26
*guia do tema 7 versão 1 · tutora: Cursor / Composer · motor09*
**Aluno / grupo:** Adriane da Costa Santos / Team Shannon

## 1. O que foi passado
- M1 — min-max; $S(\text{d1}) = 1{,}417$
- M2 — z-score; LSA negativo; por consulta; NaN
- M3 — notas × RRF; $\alpha$; nos 8 docs, empate (AP 1)
- M4 — corpus do grupo: feito; nenhuma fusao > híbrido (melhor minmax $\alpha=0{,}8$ → $0{,}348$); escolha não fundir; teste MAP/nDCG $0{,}487$ / $0{,}579$

## 2. Como foi o aprendizado — opinião da tutora
Fez min-max à mão ($S(\mathrm{d1})=1{,}417$ no slide). No Porto, fundir BM25+LSA por notas (minmax/zscore, $\alpha\in\{0{,}2,0{,}5,0{,}8\}$, $k=10$) não superou o híbrido RRF ($0{,}350$). Melhor celula: minmax $\alpha=0{,}8$ ($0{,}348$). Escolha: não fundir ($k=0$). Teste $0{,}487$.

**Teste final:** acertou M1, M3, M4; a revisar M2 — z-score e NaN com sd=0.

## 3. Observações para a frente
- **Revisar:** fusao por notas < RRF
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Produzido:** `minmax`, `zscore`, `fundir`; k=0 / não fundir
