# Projeto Integrador III - Team Shannon

**Ciência de Dados · Fatec Rubens Lara - Baixada Santista**

Construção incremental de um motor de busca (Information Retrieval → MIR).

![R](https://img.shields.io/badge/R-base-276DC3?style=flat&logo=r&logoColor=white)
![Status](https://img.shields.io/badge/status-em%20andamento-yellow)
![Equipe](https://img.shields.io/badge/equipe-Team%20Shannon-0B3954)
![Licença dos textos](https://img.shields.io/badge/corpus-CC%20BY--SA-lightgrey)

---

## Sobre a disciplina

**Objetivo:** compreender sistemas de recuperação de informação e construir o próprio motor de busca.

**Professor:**  
Prof. Dr. João Paulo Ferreira de Mello  
([joao.mello12@fatec.sp.gov.br](mailto:joao.mello12@fatec.sp.gov.br))

**Equipe:** Team Shannon  

**Alunos:**  
Adriane da Costa Santos  
([adriane.santos01@aluno.cps.sp.gov.br](mailto:adriane.santos01@aluno.cps.sp.gov.br))

Danilo Prado de Lima Silva  
([danilo.silva25@aluno.cps.sp.gov.br](mailto:danilo.silva25@aluno.cps.sp.gov.br))

Victória Cabral Quintério  
([victoria.quinterio@aluno.cps.sp.gov.br](mailto:victoria.quinterio@aluno.cps.sp.gov.br))

**Linguagem:** R base (Ativ. 00-02). A partir da 03: R + `SnowballC`.

---

## Estrutura do repositório

```
.
├── README.md
├── estrutura/
│   ├── corpus/                   # artigos wiki + frases-canonicas.csv
│   └── codigos/                  # scripts .R (pasta flat)
│       ├── config.R
│       ├── 00 … 08-*.R           # pipeline das aulas
│       ├── 05-julgar.html · 05a…05e
│       ├── csv/                  # qrels, pools, métricas 05–08
│       ├── build-final/          # demo ao vivo (buscar.R / demo.R)
│       └── README.md
├── consolidados/
│   ├── consolidados-aulas/
│   ├── consolidados-tutora/
│   └── consolidados-temas/       # resultados-adriane|danilo|victoria
├── conteudos/
│   ├── conteudos-aulas/
│   ├── conteudos-tutora/
│   └── conteudos-temas/          # tema do grupo: GUIA_TEMA_06 (Rocchio)
├── entregas/
│   ├── entrega-1-parcial/
│   └── entrega-2-final/
│       ├── artigo-final/
│       └── apresentacao-final/
└── .to-delete-trash/
```

| Pasta | Conteúdo |
|---|---|
| `estrutura/corpus` | Artigos wiki + `frases-canonicas.csv` |
| `estrutura/codigos` | Códigos R do motor (flat) + `csv/` + `build-final/` |
| `consolidados/consolidados-aulas` | Relatórios técnicos das atividades (grupo) |
| `consolidados/consolidados-tutora` | Diários Colab: teoria (Danilo) + Parte D (grupo; Aula 00 Parte D individual) |
| `consolidados/consolidados-temas` | Diários dos 8 temas da Aula 08 (`resultados-adriane\|danilo\|victoria`) |
| `conteudos/conteudos-aulas` | Slides/PDFs do professor |
| `conteudos/conteudos-tutora` | Guias `GUIA_ESTUDO_*.md` |
| `conteudos/conteudos-temas` | Guias `GUIA_TEMA_*.md` (foco do grupo: Tema 6 Rocchio) |
| `entregas` | Entregas avaliadas (parcial + final) e modelos do professor |
| `.to-delete-trash` | Layout antigo - pode apagar depois de conferir |

**Unidade de recuperação (IDs** `d1.1`**…):** [Atividade 01a](consolidados/consolidados-aulas/01a-primeiro-corpus-real.md) (`01a-ler-frases.R`) - a mesma frase em 01a → 08.

**Ficha do projeto:** [`consolidados/consolidados-aulas/00_FICHA_PROJETO.md`](consolidados/consolidados-aulas/00_FICHA_PROJETO.md) ·  
`config.R`: `modelo = hibrido`, `lsa_k = 20`, `rrf_c = 60`, `rerank_k = 5`, `janela = 3`.

---

## Atividades × Aulas

| # | Entrega (atividade) | Script | Tutora (teoria) | Tutora (Parte D) | Aula |
|---|---|---|---|---|---|
| - | [00_FICHA_PROJETO.md](consolidados/consolidados-aulas/00_FICHA_PROJETO.md) | `config.R` | - | - | ficha |
| 00 | [00-introducao-ao-r.md](consolidados/consolidados-aulas/00-introducao-ao-r.md) | `00-introducao-ao-r.R` | [aula00_consolidado.md](consolidados/consolidados-tutora/aula00_consolidado.md) | [aula00_parteD_consolidado.md](consolidados/consolidados-tutora/aula00_parteD_consolidado.md) | Aula 00 |
| 01a | [01a-primeiro-corpus-real.md](consolidados/consolidados-aulas/01a-primeiro-corpus-real.md) | `01a-corpus-aula-01.R` | [aula01_consolidado.md](consolidados/consolidados-tutora/aula01_consolidado.md) | [aula01_parteD_consolidado.md](consolidados/consolidados-tutora/aula01_parteD_consolidado.md) | Aula 01 |
| 01b | [01b-shannon-pesos-dos-termos.md](consolidados/consolidados-aulas/01b-shannon-pesos-dos-termos.md) | `01b-shannon-pesos.R` | - | - | Aula 01.5 |
| 02 | [02-tfidf-similaridade-cosseno.md](consolidados/consolidados-aulas/02-tfidf-similaridade-cosseno.md) | `02-tfidf-cosseno.R` | [aula02_consolidado.md](consolidados/consolidados-tutora/aula02_consolidado.md) | [aula02_parteD_consolidado.md](consolidados/consolidados-tutora/aula02_parteD_consolidado.md) | Aula 02 |
| 03 | [03-limpeza-stopwords-stemming-indice.md](consolidados/consolidados-aulas/03-limpeza-stopwords-stemming-indice.md) | `03-preprocessao-indice.R` | [aula03_consolidado.md](consolidados/consolidados-tutora/aula03_consolidado.md) | [aula03_parteD_consolidado.md](consolidados/consolidados-tutora/aula03_parteD_consolidado.md) | Aula 03 |
| 04 | [04-poisson-saturacao-bm25.md](consolidados/consolidados-aulas/04-poisson-saturacao-bm25.md) | `04-poisson-bm25.R` | [aula04_consolidado.md](consolidados/consolidados-tutora/aula04_consolidado.md) | [aula04_parteD_consolidado.md](consolidados/consolidados-tutora/aula04_parteD_consolidado.md) | Aula 04 |
| 05a | [05a-julgamento-pooling-kappa.md](consolidados/consolidados-aulas/05a-julgamento-pooling-kappa.md) | `05a-kappa.R` | [aula05_consolidado.md](consolidados/consolidados-tutora/aula05_consolidado.md) | [aula05_parteD_consolidado.md](consolidados/consolidados-tutora/aula05_parteD_consolidado.md) | Aula 05 |
| 05b | [05b-metricas-avaliacao.md](consolidados/consolidados-aulas/05b-metricas-avaliacao.md) | `05b-metricas.R` | [aula05b_consolidado.md](consolidados/consolidados-tutora/aula05b_consolidado.md) | [aula05b_parteD_consolidado.md](consolidados/consolidados-tutora/aula05b_parteD_consolidado.md) | Aula 5,5 |
| 06 | [06-rocchio-expansao-pseudo-feedback.md](consolidados/consolidados-aulas/06-rocchio-expansao-pseudo-feedback.md) | `06-rocchio.R` | [aula06_consolidado.md](consolidados/consolidados-tutora/aula06_consolidado.md) | [aula06_parteD_consolidado.md](consolidados/consolidados-tutora/aula06_parteD_consolidado.md) | Aula 06 |
| 07 | [07-lsa-fusao-rankings.md](consolidados/consolidados-aulas/07-lsa-fusao-rankings.md) | `07-lsa-rrf.R` | [aula07_consolidado.md](consolidados/consolidados-tutora/aula07_consolidado.md) | [aula07_parteD_consolidado.md](consolidados/consolidados-tutora/aula07_parteD_consolidado.md) | Aula 07 |
| 08 | [08-retrieve-rerank-proximidade.md](consolidados/consolidados-aulas/08-retrieve-rerank-proximidade.md) | `08-retrieve-rerank.R` | [aula08_consolidado.md](consolidados/consolidados-tutora/aula08_consolidado.md) | [aula08_parteD_consolidado.md](consolidados/consolidados-tutora/aula08_parteD_consolidado.md) | Aula 08 |

Funil: R base → corpus wiki (frases) → IDF → TF-IDF → limpeza/índice → BM25 → gabarito/κ → métricas → Rocchio/PRF → LSA/RRF → retrieve & rerank.

Guias Colab: [`conteudos/conteudos-tutora/`](conteudos/conteudos-tutora/) · diários: [`consolidados/consolidados-tutora/`](consolidados/consolidados-tutora/) (sem seção "Estado do R"). Aula 01.5 (Shannon) não tem guia próprio da tutora.

### Temas Aula 08

Oito temas curtos. **Foco do grupo na apresentação:** [Tema 6 — Rocchio no topo](conteudos/conteudos-temas/GUIA_TEMA_06_rocchio_topo.md). Guias em [`conteudos/conteudos-temas/`](conteudos/conteudos-temas/); consolidados em [`consolidados/consolidados-temas/`](consolidados/consolidados-temas/). Experimento: `08-temas-experimentos.R`.

### Entregas avaliadas

| Entrega | Documento | Script / artefato | Prazo |
|---|---|---|---|
| 1 - Corpus / meio de semestre | [entrega-1-corpus.pdf](entregas/entrega-1-parcial/entrega-1-corpus.pdf) ([.Rnw](entregas/entrega-1-parcial/entrega-1-corpus.Rnw)) | [entrega-1-corpus.R](entregas/entrega-1-parcial/entrega-1-corpus.R) | 06/10 |
| 2 - Artigo / final | [artigo-final.pdf](entregas/entrega-2-final/artigo-final/artigo-final.pdf) ([.Rnw](entregas/entrega-2-final/artigo-final/artigo-final.Rnw)) | [apresentacao-final-shannon.pptx](entregas/entrega-2-final/apresentacao-final/apresentacao-final-shannon.pptx) / [PDF](entregas/entrega-2-final/apresentacao-final/apresentacao-final-shannon.pdf) · demo [`build-final/`](estrutura/codigos/build-final/) | - |

Apresentação (20 slides): Adriane corpus (5) · Victória técnicas/Rocchio (5) · Danilo produto/`build-final` (5) + abertura/fechamento.  
Compilar artigo: `cd entregas/entrega-2-final/artigo-final && Rscript -e "knitr::knit2pdf('artigo-final.Rnw')"`.  
Ficha: [`00_FICHA_PROJETO.md`](consolidados/consolidados-aulas/00_FICHA_PROJETO.md) · modelos do professor em `entregas/*/modelo-professor/`.

---

## Como rodar os códigos

### Entrega de meio de semestre

```bash
cd entregas/entrega-1-parcial
Rscript coletar.R
Rscript buscar.R
```

Ficha: [`consolidados/consolidados-aulas/00_FICHA_PROJETO.md`](consolidados/consolidados-aulas/00_FICHA_PROJETO.md)  
CSV: `estrutura/codigos/csv/entrega-meio-semestre-auditoria.csv`

### Pipeline completo das aulas

```bash
cd estrutura/codigos
Rscript 00-introducao-ao-r.R
Rscript 01a-corpus-aula-01.R
Rscript 01b-shannon-pesos.R
Rscript 02-tfidf-cosseno.R
Rscript 03-preprocessao-indice.R
Rscript 04-poisson-bm25.R
Rscript 05b-montar-corpus.R
Rscript 05c-ficha-corpus.R
Rscript 05d-gerar-pool.R
# abrir 05-julgar.html → carregar csv/05-*.csv → exportar votos
Rscript 05e-consolidar-qrels.R
Rscript 05a-kappa.R
Rscript 05b-metricas.R
Rscript 06-rocchio.R
Rscript 07-lsa-rrf.R
Rscript 08-retrieve-rerank.R
Rscript 08-temas-experimentos.R   # opcional
```

### Demo do produto (apresentação — Danilo)

```bash
cd estrutura/codigos/build-final
Rscript demo.R
Rscript buscar.R "localizacao porto de santos"
```

Detalhes: [`estrutura/codigos/README.md`](estrutura/codigos/README.md) · [`build-final/README.md`](estrutura/codigos/build-final/README.md).
