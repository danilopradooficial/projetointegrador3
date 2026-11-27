# Consolidado — PI III — Aula 08 — Tema 2 (frase exata) — 2026-11-26
*guia versão 1 · tutora: Cursor / Composer · motor09*
**Aluno:** Danilo Prado de Lima Silva

## 1. O que foi passado
- M1 — índice posicional e frase: ninguém tem "modelo de recuperacao"; "modelo de" só em `d2`
- M2 — frase sozinha não muda nada (AP $0{,}833$); trecho mais longo: `d2` $\frac{2}{3}$, AP $0{,}833 \to 1$
- M3 — rigidez: sem stopwords tudo empata; acento vira "recupera o"; plural não casa
- M4 — esqueleto no corpus do grupo: fração top-10 com frase $0{,}014$; frase empatou ($0{,}350$); trecho $k=10$ MAP_dev $0{,}366$; ajudou q13; atrapalhou q05; teste $0{,}487\to 0{,}429$

## 2. Como foi o aprendizado — opinião da tutora
Entendeu por que a frase sozinha não muda o AP nos slides e por que o trecho sobe d2. No nosso corpus escolhemos trecho com $k=10$ no dev (frase ficou em $0{,}350$). Lemos os textos de q13 antes/depois. Não escolhemos olhando o teste.
**Teste final:** acertou M1-M4; a revisar M1 — prever frase=0 no top antes de rodar.

## 3. Observações para a frente
- **Revisar:** trecho > frase no nosso corpus · **Perguntas guardadas:** Learning to Rank — Aula 09 · **Para o grupo:** q13 ajudou / q05 atrapalhou
