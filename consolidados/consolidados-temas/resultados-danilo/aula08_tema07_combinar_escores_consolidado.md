# Consolidado — PI III — Aula 08 — Tema 7 (combinar escores) — 2026-11-26
*guia do tema 7 versão 1 · tutora: Cursor / Composer · motor09*
**Aluno / grupo:** Danilo Prado de Lima Silva / Team Shannon

## 1. O que foi passado
- M1 — min-max; $S(\text{d1}) = 1{,}417$
- M2 — z-score; LSA negativo; por consulta; NaN
- M3 — notas × RRF; $\alpha$; nos 8 docs, empate (AP 1)
- M4 — corpus do grupo: feito; nenhuma fusao > híbrido (melhor minmax $\alpha=0{,}8$ → $0{,}348$); escolha não fundir; teste MAP/nDCG $0{,}487$ / $0{,}579$

## 2. Como foi o aprendizado — opinião da tutora
Alinhou escores pelos nomes e viu NaN protegido no z-score. Notas vs posições: a RRF da Aula 07 continua melhor no nosso split. Produzido: minmax, zscore, fundir — sem mudar o config.

**Teste final:** acertou M1-M4; a revisar M3 — RRF diferencia empates no zero.

## 3. Observações para a frente
- **Revisar:** alpha do dev
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Produzido:** `minmax`, `zscore`, `fundir`; melhor minmax alpha=0,8 ainda 0,348
