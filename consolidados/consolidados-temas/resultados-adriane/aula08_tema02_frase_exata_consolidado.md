# Consolidado — PI III — Aula 08 — Tema 2 (frase exata) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Adriane da Costa Santos

## 1. O que foi passado
- M1 — índice posicional e frase: ninguém tem "modelo de recuperacao"; "modelo de" só em `d2`
- M2 — frase sozinha não muda nada (AP $0{,}833$); trecho mais longo: `d2` $\frac{2}{3}$, AP $0{,}833 \to 1$
- M3 — rigidez: sem stopwords tudo empata; acento vira "recupera o"; plural não casa
- M4 — esqueleto no corpus do grupo: fração top-10 com frase $0{,}014$; frase empatou ($0{,}350$); trecho $k=10$ MAP_dev $0{,}366$; ajudou q13; atrapalhou q05; teste $0{,}487\to 0{,}429$

## 2. Como foi o aprendizado — opinião da tutora
Fez a interseção posicional à mão e viu que ninguem tem a frase inteira nos 8 docs. No Porto a frase quase não aparece (so $1{,}4\%$ do top-10). A grade da frase empatou com o estágio 1; o trecho ganhou ($k=10$, MAP_dev $0{,}366$). Em q13 o trecho reordenou o topo; em q05 atrapalhou. Teste $0{,}487\to 0{,}429$.
**Teste final:** acertou M1, M2, M4; a revisar M3 — peso do 'de' e stopwords na frase.

## 3. Observações para a frente
- **Revisar:** frase quase ausente no Porto · **Perguntas guardadas:** Learning to Rank — Aula 09 · **Para o grupo:** trecho k=10 no dev
