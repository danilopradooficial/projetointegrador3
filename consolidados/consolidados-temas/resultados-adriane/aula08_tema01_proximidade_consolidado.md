# Consolidado — PI III — Aula 08 — Tema 1 (proximidade e janela) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Adriane da Costa Santos

## 1. O que foi passado
- M1 — janela par a par: `d3` 0 com $w = 1$, $\frac{1}{2}$ de $w = 2$ a $5$
- M2 — grade janela × $k$: AP igual nas 5 janelas; $k \geq 3$ dá $0{,}833 \to 1$
- M3 — ordem livre: conserta "documentos busca", leva o AP a $0{,}583$ na consulta do gabarito
- M4 — esqueleto no corpus do grupo: Porto 122 frases, estágio 1 híbrido; escolha $k=10$, $w=1$, proximidade ordenada; MAP_dev $0{,}350\to 0{,}366$; ajudou q13 (d2.21 sobe, d1.22 desce); atrapalhou q05; teste MAP $0{,}487\to 0{,}429$, nDCG $0{,}579\to 0{,}559$

## 2. Como foi o aprendizado — opinião da tutora
Contou a janela à mão em d3 (0 com $w=1$, $\frac{1}{2}$ de $w=2$ em diante) e viu que só a menor distancia entra. No Porto, a grade mostrou ganho com proximidade ordenada ($k=10$, $w=1$): MAP_dev $0{,}350\to 0{,}366$. Em q13 (porto organizado) d2.21 subiu e d1.22 (greve) saiu do topo — ordem lexical ajudou a necessidade. Em q05 o mesmo sinal atrapalhou. Escolhemos no dev; teste uma vez ($0{,}487\to 0{,}429$).
**Teste final:** acertou M1, M2, M4; a revisar M3 — verbalizar a livre em d1 ainda pediu o quadro.

## 3. Observações para a frente
- **Revisar:** janela e ordem literal no Porto · **Perguntas guardadas:** Learning to Rank — Aula 09 · **Para o grupo:** grade w x k e o caso q13
