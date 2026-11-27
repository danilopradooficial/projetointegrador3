# Consolidado — PI III — Aula 08 — Tema 8 (posição e título) — 2026-11-26
*guia do tema 8 versão 1 · tutora: Cursor / Composer · motor09*
**Aluno / grupo:** Adriane da Costa Santos / Team Shannon

## 1. O que foi passado
- M1 — bônus de início: `d1` 2, `d2` 2, `d8` 1
- M2 — $\text{BM25} + \beta \cdot \text{ini}$: AP $0{,}833 \to 0{,}583$
- M3 — BM25F (repetir o começo); título igual na página
- M4 — corpus do grupo: feito; inicio $k=5$ MAP_dev $0{,}386$; título sozinho pior; ajudou q05 (d1.47 sobe); teste $0{,}487\to 0{,}459$

## 2. Como foi o aprendizado — opinião da tutora
Contou o bônus de inicio à mão. No Porto, só o bonus (sem somar $\beta$ ao BM25) com campo inicio e $k=5$ subiu MAP_dev $0{,}350\to 0{,}386$. Título sozinho piorou (páginas iguais: Porto de Santos). Em q05 d1.47 subiu (açúcar/incendio no começo). Teste $0{,}487\to 0{,}459$.

**Teste final:** acertou M1, M2, M4; a revisar M3 — armadilha do título igual na página.

## 3. Observações para a frente
- **Revisar:** bônus inicio k=5
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Produzido:** `inicio`, `titulo`; q05 d1.47 sobe
