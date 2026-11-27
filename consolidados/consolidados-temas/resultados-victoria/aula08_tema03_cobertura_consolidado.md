# Consolidado — PI III — Aula 08 — Tema 3 (cobertura) — 2026-11-26
*guia de tema versão 1 · tutora: Cursor / Composer · grupo: Team Shannon · presentes: Adriane, Danilo, Victória*

## 1. O que foi passado
- M1 — cobertura à mão: `d1`, `d2`, `d3` $0{,}581$; `d4` $0{,}419$
- M2 — BM25 reordenado: AP $0{,}833$ em todo $k$; cosseno, $k = 4$: $0{,}5 \to 0{,}583$
- M3 — empates ($2^n$ valores), uma palavra, quem desempata quem
- M4 — corpus do grupo: MAP_dev $0{,}350\to 0{,}358$ com $k=5$; teste $0{,}487\to 0{,}362$ (q04 $1\to 0{,}5$); ajudou q13 (d2.21 sobe); atrapalhou pouco no dev (q01 empatou); digitou: Victoria

## 2. Como foi o aprendizado — opinião da tutora
Previu empates e quem desempata (estágio 1). Grade: k0/3 iguais; k5 melhor. Presentes: Adriane, Danilo, Victoria. Teste medio $0{,}487\to 0{,}362$.
**Teste final:** acertou M2, M3, M4; a revisar M1 — conta à mão com IDF BM25.

## 3. Observações para a frente
ler textos não só MAP · Aula 09 · q04 no teste piorou
