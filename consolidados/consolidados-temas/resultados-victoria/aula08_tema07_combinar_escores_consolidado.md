# Consolidado — PI III — Aula 08 — Tema 7 (combinar escores) — 2026-11-26
*guia do tema 7 versão 1 · tutora: Cursor / Composer · motor09*
**Aluno / grupo:** Victoria Cabral Quinterio / Team Shannon

## 1. O que foi passado
- M1 — min-max; $S(\text{d1}) = 1{,}417$
- M2 — z-score; LSA negativo; por consulta; NaN
- M3 — notas × RRF; $\alpha$; nos 8 docs, empate (AP 1)
- M4 — corpus do grupo: feito; nenhuma fusao > híbrido (melhor minmax $\alpha=0{,}8$ → $0{,}348$); escolha não fundir; teste MAP/nDCG $0{,}487$ / $0{,}579$

## 2. Como foi o aprendizado — opinião da tutora
Entendeu que um caso dos 8 docs empatado não escolhe $\alpha$. Grade no dev fechou a discussao. nDCG_teste ficou $0{,}579$.

**Teste final:** acertou M2, M3, M4; a revisar M1 — alinhar BM25 e LSA pelos nomes.

## 3. Observações para a frente
- **Revisar:** um caso não escolhe alpha
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Produzido:** `minmax`, `zscore`, `fundir`; teste ficou 0,487
