# Consolidado — PI III — Aula 08 — Tema 1 (proximidade e janela) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Victoria Cabral Quinterio

## 1. O que foi passado
- M1 — janela par a par: `d3` 0 com $w = 1$, $\frac{1}{2}$ de $w = 2$ a $5$
- M2 — grade janela × $k$: AP igual nas 5 janelas; $k \geq 3$ dá $0{,}833 \to 1$
- M3 — ordem livre: conserta "documentos busca", leva o AP a $0{,}583$ na consulta do gabarito
- M4 — esqueleto no corpus do grupo: Porto 122 frases, estágio 1 híbrido; escolha $k=10$, $w=1$, proximidade ordenada; MAP_dev $0{,}350\to 0{,}366$; ajudou q13 (d2.21 sobe, d1.22 desce); atrapalhou q05; teste MAP $0{,}487\to 0{,}429$, nDCG $0{,}579\to 0{,}559$

## 2. Como foi o aprendizado — opinião da tutora
Entendeu por que a livre erra quando a ordem invertida ainda esta longe. No M4 rodamos ordenada e livre no Porto: ficou a ordenada ($k=10$, $w=1$). Caso bom q13; caso ruim q05 (incendio/açúcar). nDCG_teste $0{,}579\to 0{,}559$.
**Teste final:** acertou M1, M3, M4; a revisar M2 — empate de janelas no slide vs efeito no Porto.

## 3. Observações para a frente
- **Revisar:** não olhar o teste na escolha · **Perguntas guardadas:** Learning to Rank — Aula 09 · **Para o grupo:** d2.21 sobe e d1.22 (greve) desce em q13
