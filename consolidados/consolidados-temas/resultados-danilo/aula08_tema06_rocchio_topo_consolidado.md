# Consolidado — PI III — Aula 08 — Tema 6 (Rocchio no topo) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Danilo Prado de Lima Silva · **Grupo:** Team Shannon

## 1. O que foi passado
- M1 — $\vec q_m$ com os top-2 do BM25: `modelo` $1{,}906$; 3 → 14 termos
- M2 — Rocchio no topo: AP $0{,}833$ para todo $k$
- M3 — proximidade AP $1$; drift com $m = 2$ (`d1`, grau 1)
- M4 — grade no dev: feita; roc_topo $m=1/2/3$ → MAP $0{,}334$ / $0{,}289$ / $0{,}302$ (estágio1 $0{,}350$); escolha $k=0$; atrapalhou q05 ($\Delta$AP $-0{,}25$); teste $0{,}487$

## 2. Como foi o aprendizado — opinião da tutora
Comparou prox ($0{,}363$) vs rocchio ($0{,}289$ com $m=2$). Custo: só o topo e mais barato que rerankear o corpus todo. Mesmo assim não bateu o RRF. Ficha: sem Rocchio no motor agora.

**Teste final:** acertou M1-M4; a revisar M2 — Dr e suposto, não rotulo.

## 3. Observações para a frente
- **Perguntas guardadas:** Learning to Rank — Aula 09
- **Para a apresentação:** custo k vs N cossenos; m=1 ainda abaixo do estágio 1
