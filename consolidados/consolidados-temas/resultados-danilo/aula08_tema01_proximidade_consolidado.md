# Consolidado — PI III — Aula 08 — Tema 1 (proximidade e janela) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Danilo Prado de Lima Silva

## 1. O que foi passado
- M1 — janela par a par: `d3` 0 com $w = 1$, $\frac{1}{2}$ de $w = 2$ a $5$
- M2 — grade janela × $k$: AP igual nas 5 janelas; $k \geq 3$ dá $0{,}833 \to 1$
- M3 — ordem livre: conserta "documentos busca", leva o AP a $0{,}583$ na consulta do gabarito
- M4 — esqueleto no corpus do grupo: Porto 122 frases, estágio 1 híbrido; escolha $k=10$, $w=1$, proximidade ordenada; MAP_dev $0{,}350\to 0{,}366$; ajudou q13 (d2.21 sobe, d1.22 desce); atrapalhou q05; teste MAP $0{,}487\to 0{,}429$, nDCG $0{,}579\to 0{,}559$

## 2. Como foi o aprendizado — opinião da tutora
Fez o quadro da janela e previu o empate das cinco janelas nos 8 docs. No corpus do grupo (122 frases, estágio 1 híbrido) a ordenada com $w=1$, $k=10$ foi a melhor no dev; a livre empatou em $w=3$, $k=5$ ($0{,}366$). Leu q13: d1.66 e d2.21 falam de Porto Organizado; d1.22 e greve. Não retocou após o teste.
**Teste final:** acertou M1-M4; a revisar M2 — lembrar que pares colados tornam w irrelevante.

## 3. Observações para a frente
- **Revisar:** prox ordenada vs livre · **Perguntas guardadas:** Learning to Rank — Aula 09 · **Para o grupo:** MAP_dev 0,366 com w=1 k=10
