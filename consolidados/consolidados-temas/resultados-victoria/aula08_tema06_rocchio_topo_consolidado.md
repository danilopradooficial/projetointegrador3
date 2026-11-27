# Consolidado — PI III — Aula 08 — Tema 6 (Rocchio no topo) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Victoria Cabral Quinterio · **Grupo:** Team Shannon

## 1. O que foi passado
- M1 — $\vec q_m$ com os top-2 do BM25: `modelo` $1{,}906$; 3 → 14 termos
- M2 — Rocchio no topo: AP $0{,}833$ para todo $k$
- M3 — proximidade AP $1$; drift com $m = 2$ (`d1`, grau 1)
- M4 — grade no dev: feita; roc_topo $m=1/2/3$ → MAP $0{,}334$ / $0{,}289$ / $0{,}302$ (estágio1 $0{,}350$); escolha $k=0$; atrapalhou q05 ($\Delta$AP $-0{,}25$); teste $0{,}487$

## 2. Como foi o aprendizado — opinião da tutora
Leu termos de $q_m$ em q10 (landlord, lei, port…). Entendeu o drift e por que o top-$k$ limita o estrago — e ainda assim a escolha foi não aplicar.

**Teste final:** acertou M2, M3, M4; a revisar M1 — conta do qm à mão.

## 3. Observações para a frente
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Para a apresentação:** topo limita o drift; termos qm em q10 (landlord)
