# Códigos do motor — Team Shannon · PI III

Pipeline em R (pasta **flat**): aulas `00`–`08`, julgamento (`05*`), CSVs em `csv/`, demo ao vivo em `build-final/`.

---

## Árvore

```
estrutura/codigos/
├── config.R                  # modelo, lsa_k, rrf_c, limiar, rerank_k, janela
├── 00-introducao-ao-r.R
├── 01a-ler-frases.R           # regra canônica d1.1, d1.2, …
├── 01a-corpus-aula-01.R
├── 01b-shannon-pesos.R
├── 02-tfidf-cosseno.R
├── 03-preprocessao-indice.R
├── 04-poisson-bm25.R
├── 05-julgar.html            # julgamento offline (carregar CSVs da pasta csv/)
├── 05a-kappa.R
├── 05b-montar-corpus.R       # wiki .txt → csv/05-corpus.csv (+ frases-canonicas.csv)
├── 05b-metricas.R
├── 05c-ficha-corpus.R
├── 05d-gerar-pool.R
├── 05e-consolidar-qrels.R
├── 06-rocchio.R
├── 07-lsa-rrf.R
├── 08-retrieve-rerank.R      # proximidade no top-k
├── 08-temas-experimentos.R   # grades dos 8 temas (Aula 08)
├── csv/                      # gabarito, pools, métricas, saídas 06–08
└── build-final/              # demo do produto (busca ao vivo)
    ├── buscar.R
    ├── demo.R
    └── README.md
```

Corpus (fora desta pasta): `estrutura/corpus/*.txt` e `frases-canonicas.csv`.

Relatórios: [`consolidados/consolidados-aulas/`](../../consolidados/consolidados-aulas/).  
Guias: [`conteudos/`](../../conteudos/).

---

## Decisões atuais (`config.R`)

| Campo | Valor |
|---|---|
| `modelo` | `hibrido` (RRF BM25 + LSA) |
| `lsa_k` | 20 |
| `rrf_c` | 60 |
| `limiar` | 2 |
| `rerank_k` | 5 |
| `janela` | 3 |

---

## Como rodar

```bash
cd estrutura/codigos

# pipeline das aulas (resumo)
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

# demo ao vivo (apresentação)
cd build-final
Rscript demo.R
Rscript buscar.R "localizacao porto de santos"
```

Saídas CSV das aulas 05b–08 ficam em `csv/`.

---

## Julgamento (Aula 05a)

Fluxo: `05b-montar-corpus` → `05c-ficha` → editar necessidades → `05d-gerar-pool` → `05-julgar.html` → salvar em `csv/05-qrels-respostas/` → `05e-consolidar-qrels` → `05a-kappa`.

Documentação: [`05a-julgamento-pooling-kappa.md`](../../consolidados/consolidados-aulas/05a-julgamento-pooling-kappa.md).
