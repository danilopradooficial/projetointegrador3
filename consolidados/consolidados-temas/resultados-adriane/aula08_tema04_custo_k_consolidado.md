# Consolidado — PI III — Aula 08 — Tema 4 (custo × qualidade) — 2026-11-26
*guia de tema versão 1 · tutora: Cursor / Composer · grupo: Team Shannon · presentes: Adriane, Danilo, Victória*

## 1. O que foi passado
- M1 — curva de qualidade: AP $0{,}833$ em $k \le 2$, $1$ de $k = 3$ em diante
- M2 — `system.time`: o tempo cresce com $k$; $T(k) \approx T_1 + c_0 + k \cdot c$
- M3 — o $\text{R@}k$ do estágio 1 é o teto; cosseno: degrau em $k = 4$
- M4 — corpus do grupo: $k$ 0/1/2/3/5/10/20/50/100 → MAP $0{,}350$ / $0{,}350$ / $0{,}350$ / $0{,}358$ / $0{,}366$ / $0{,}363$ / $0{,}352$ / $0{,}340$ / $0{,}338$; ms ~$0{,}6$ a $10$; escolhido $k=5$; ajudou q13; teste $0{,}487\to 0{,}459$

## 2. Como foi o aprendizado — opinião da tutora
Previu o degrau de qualidade nos 8 docs e mediu tempo no Porto. Tabela: MAP pico em $k=5$ ($0{,}366$), ms/consulta de $0{,}6$ ($k=0$) a $10$ ($k=100$). Escolhemos $k=5$ (menor entre os bons). q13 ajudou; teste $0{,}487\to 0{,}459$.
**Teste final:** acertou M1, M3, M4; a revisar M2 — ruído do system.time entre máquinas.

## 3. Observações para a frente
tabela k x MAP x ms · Aula 09/15 · k=5 escolhido
