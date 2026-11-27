# Consolidado — PI III — Aula 08 — Tema 5 (MMR) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Danilo Prado de Lima Silva · **Grupo:** Team Shannon

## 1. O que foi passado
- M1 — redundância do top-4: $0{,}103$
- M2 — MMR à mão ($\lambda = 0{,}5$): igual ao BM25
- M3 — AP $0{,}833$ em todo $\lambda$; caso A, A2, B: AP $1 \to 0{,}833$
- M4 — grade no dev: feita; $\lambda=1$ MAP $0{,}350$ red $0{,}644$; $\lambda=0{,}5$ MAP $0{,}312$ red $0{,}100$; escolha $\lambda=1$ (sem MMR); teste $0{,}487$

## 2. Como foi o aprendizado — opinião da tutora
Não confundiu max com soma. Viu que baixar $\lambda$ troca documentos parecidos (titulos Porto de Santos no topo) mas perde relevancia julgada. Escolha no dev: $\lambda=1$.

**Teste final:** acertou M1-M4; a revisar M3 — AP não premia diversidade.

## 3. Observações para a frente
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Para a apresentação:** mostrar red 0,64→0,10; manter estágio 1
