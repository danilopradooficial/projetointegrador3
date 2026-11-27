# Consolidado — PI III — Aula 08 — Tema 6 (Rocchio no topo) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Adriane da Costa Santos · **Grupo:** Team Shannon

## 1. O que foi passado
- M1 — $\vec q_m$ com os top-2 do BM25: `modelo` $1{,}906$; 3 → 14 termos
- M2 — Rocchio no topo: AP $0{,}833$ para todo $k$
- M3 — proximidade AP $1$; drift com $m = 2$ (`d1`, grau 1)
- M4 — grade no dev: feita; roc_topo $m=1/2/3$ → MAP $0{,}334$ / $0{,}289$ / $0{,}302$ (estágio1 $0{,}350$); escolha $k=0$; atrapalhou q05 ($\Delta$AP $-0{,}25$); teste $0{,}487$

## 2. Como foi o aprendizado — opinião da tutora
Montou $\vec q_m$ com top-2 e viu Dr como palpite. No Porto, roc_topo ($k=10$, $m\in\{1,2,3\}$) ficou abaixo do híbrido (melhor $m=1$ com $0{,}334<0{,}350$). Drift claro em q05 ($\Delta$AP $-0{,}25$). Registramos $k=0$ (nao usar Rocchio no topo). Teste $0{,}487$.

**Teste final:** acertou M1, M2, M4; a revisar M3 — drift com m=2 em q05.

## 3. Observações para a frente
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Para a apresentação:** Rocchio não bateu híbrido; k=0 registrado
