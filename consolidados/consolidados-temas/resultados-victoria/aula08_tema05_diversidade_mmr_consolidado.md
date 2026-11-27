# Consolidado — PI III — Aula 08 — Tema 5 (MMR) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Victoria Cabral Quinterio · **Grupo:** Team Shannon

## 1. O que foi passado
- M1 — redundância do top-4: $0{,}103$
- M2 — MMR à mão ($\lambda = 0{,}5$): igual ao BM25
- M3 — AP $0{,}833$ em todo $\lambda$; caso A, A2, B: AP $1 \to 0{,}833$
- M4 — grade no dev: feita; $\lambda=1$ MAP $0{,}350$ red $0{,}644$; $\lambda=0{,}5$ MAP $0{,}312$ red $0{,}100$; escolha $\lambda=1$ (sem MMR); teste $0{,}487$

## 2. Como foi o aprendizado — opinião da tutora
Entendeu que MAP sozinho não decide MMR. No Porto a redundância do topo cai com $\lambda=0{,}5$ ($0{,}644\to 0{,}100$), mas o MAP_dev também ($0{,}350\to 0{,}312$). Relato: diversidade sim, ganho de AP não — fica o estágio 1 híbrido ($\lambda=1$).

**Teste final:** acertou M2, M3, M4; a revisar M1 — conta da redundância top-4.

## 3. Observações para a frente
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Para a apresentação:** RRF comprime scores; lambda do BM25 não transfere
