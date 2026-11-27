# Consolidado — PI III — Aula 08 — Tema 8 (posição e título) — 2026-11-26
*guia do tema 8 versão 1 · tutora: Cursor / Composer · motor09*
**Aluno / grupo:** Danilo Prado de Lima Silva / Team Shannon

## 1. O que foi passado
- M1 — bônus de início: `d1` 2, `d2` 2, `d8` 1
- M2 — $\text{BM25} + \beta \cdot \text{ini}$: AP $0{,}833 \to 0{,}583$
- M3 — BM25F (repetir o começo); título igual na página
- M4 — corpus do grupo: feito; inicio $k=5$ MAP_dev $0{,}386$; título sozinho pior; ajudou q05 (d1.47 sobe); teste $0{,}487\to 0{,}459$

## 2. Como foi o aprendizado — opinião da tutora
Viu a armadilha do título: muitos d1.* compartilham o mesmo titulo_artigo. Por isso 'ambos' e 'titulo' caem. Escolha: inicio, $k=5$. Não retocou após o teste.

**Teste final:** acertou M1-M4; a revisar M2 — escala de beta vs só o bonus no reordenar.

## 3. Observações para a frente
- **Revisar:** título sozinho piorou
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Produzido:** `inicio`, `titulo`; MAP_dev 0,386
