# Consolidado — PI III — Aula 08 — Tema 5 (MMR) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Adriane da Costa Santos · **Grupo:** Team Shannon

## 1. O que foi passado
- M1 — redundância do top-4: $0{,}103$
- M2 — MMR à mão ($\lambda = 0{,}5$): igual ao BM25
- M3 — AP $0{,}833$ em todo $\lambda$; caso A, A2, B: AP $1 \to 0{,}833$
- M4 — grade no dev: feita; $\lambda=1$ MAP $0{,}350$ red $0{,}644$; $\lambda=0{,}5$ MAP $0{,}312$ red $0{,}100$; escolha $\lambda=1$ (sem MMR); teste $0{,}487$

## 2. Como foi o aprendizado — opinião da tutora
Fez a redundância à mão e o passo do MMR. No Porto, $\lambda=1$ (baseline) MAP_dev $0{,}350$, red $0{,}644$; com $\lambda=0{,}5$ red cai a $0{,}100$ mas MAP vai a $0{,}312$. Como o AP não premia diversidade, o grupo manteve $\lambda=1$ (nao reordenar por MMR). Teste igual ($0{,}487$).

**Teste final:** acertou M1, M3, M4; a revisar M2 — max vs soma na penalidade.

## 3. Observações para a frente
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Para a apresentação:** lambda=1 no Porto; red cai mas MAP tambem
