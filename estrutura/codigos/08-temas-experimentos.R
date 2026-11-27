# =============================================================
# Experimentos Módulo 4 dos 8 guias-tema (Aula 08) · Team Shannon
# Corpus Porto (122 frases) · estagio1 = hibrido (Aula 07)
# Saida: consolidados/consolidados-temas/experimentos-m4-resumo.txt
# =============================================================

user_lib <- path.expand("~/R/win-library/4.6")
if (dir.exists(user_lib)) .libPaths(c(user_lib, .libPaths()))
library(SnowballC)

args_cmd <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args_cmd, value = TRUE)
if (length(file_arg) == 1) {
  setwd(dirname(normalizePath(sub("^--file=", "", file_arg))))
}

if (file.exists("config.R")) source("config.R")
if (!exists("modelo"))  modelo  <- "hibrido"
if (!exists("lsa_k"))   lsa_k   <- 20L
if (!exists("rrf_c"))   rrf_c   <- 60
if (!exists("limiar"))  limiar  <- 2L
if (!exists("consultas_dev")) {
  consultas_dev   <- c("q01", "q03", "q05", "q06", "q09", "q10", "q13")
  consultas_teste <- c("q04", "q07", "q11", "q15")
}

cosseno <- function(a, b) {
  na <- sqrt(sum(a^2)); nb <- sqrt(sum(b^2))
  if (na == 0 || nb == 0) return(0)
  sum(a * b) / (na * nb)
}
dcg <- function(r) {
  r <- as.numeric(r)
  if (!length(r)) return(0)
  sum(r / log2(seq_along(r) + 1))
}
metricas_ranking <- function(ranking, grau, limiar = 2L) {
  ranking <- as.character(ranking)
  g <- as.numeric(grau[ranking]); g[is.na(g)] <- 0
  relevantes <- names(grau)[as.numeric(grau) >= limiar]
  R <- length(relevantes)
  rel <- as.integer(ranking %in% relevantes)
  k <- seq_along(ranking)
  precisao <- if (length(k)) cumsum(rel) / k else numeric(0)
  ap <- if (R > 0) sum(precisao[rel == 1]) / R else NA_real_
  pos1 <- which(rel == 1)
  c(
    AP = ap,
    nDCG_grad = if (sum(g) > 0) dcg(g) / dcg(sort(g, decreasing = TRUE)) else NA_real_
  )
}

proximidade <- function(qt, dt, janela = 3) {
  s <- 0
  for (i in seq_along(qt)) for (j in seq_along(qt)) {
    if (i < j && qt[i] != qt[j]) {
      pos_i <- which(dt == qt[i]); pos_j <- which(dt == qt[j])
      if (length(pos_i) && length(pos_j)) {
        d <- outer(pos_j, pos_i, "-")
        d <- d[d > 0 & d <= janela]
        if (length(d)) s <- s + 1 / min(d)
      }
    }
  }
  s
}
prox_livre <- function(qt, dt, janela = 3)
  proximidade(qt, dt, janela) + proximidade(rev(qt), dt, janela)

reordenar <- function(rk, k, sc) {
  k <- min(k, length(rk))
  if (k <= 0) return(names(rk))
  top <- names(rk)[1:k]
  sc_top <- sc[top]; sc_top[is.na(sc_top)] <- 0
  nova <- top[order(-sc_top, seq_along(top))]
  c(nova, names(rk)[-(1:k)])
}

frase <- function(qt, dt) {
  if (!length(qt)) return(0)
  pos <- lapply(qt, function(t) which(dt == t))
  if (any(!vapply(pos, length, 1L))) return(0)
  ini <- pos[[1]]
  for (i in seq_along(qt)[-1]) ini <- intersect(ini, pos[[i]] - (i - 1L))
  length(ini)
}
trecho <- function(qt, dt) {
  n <- length(qt)
  if (!n) return(0)
  m <- 0
  for (i in seq_len(n)) for (j in i:n) {
    sub <- qt[i:j]
    ok <- FALSE
    if (length(sub) == 1) {
      ok <- sub %in% dt
    } else {
      for (p in which(dt == sub[1])) {
        if (p + length(sub) - 1 <= length(dt) &&
            identical(dt[p:(p + length(sub) - 1)], sub)) {
          ok <- TRUE; break
        }
      }
    }
    if (ok) m <- max(m, j - i + 1)
  }
  m / n
}

cobertura <- function(qt, dt, idf) {
  qt <- unique(qt[qt %in% names(idf)])
  if (!length(qt)) return(0)
  sum(idf[qt[qt %in% dt]]) / sum(idf[qt])
}

mmr <- function(rk, k, rel, S, lambda) {
  cand <- names(rel)
  escolhidos <- character(0)
  while (length(escolhidos) < k && length(cand)) {
    if (!length(escolhidos)) {
      best <- cand[which.max(rel[cand])]
    } else {
      pen <- sapply(cand, function(d) max(S[d, escolhidos]))
      score <- lambda * rel[cand] - (1 - lambda) * pen
      best <- cand[which.max(score)]
    }
    escolhidos <- c(escolhidos, best)
    cand <- setdiff(cand, best)
  }
  c(escolhidos, setdiff(names(rk), escolhidos))
}
redund <- function(r, wn, n = 3) {
  top <- head(r, n)
  if (length(top) < 2) return(0)
  M <- wn[, top, drop = FALSE]
  norms <- sqrt(colSums(M^2)); norms[norms == 0] <- 1
  Wn <- sweep(M, 2, norms, "/")
  S <- t(Wn) %*% Wn
  max(S[upper.tri(S)])
}

inicio <- function(qt, dt, n = 3) sum(unique(qt) %in% head(dt, n))
titulo_sc <- function(qt, tt) sum(unique(qt) %in% tt)

minmax <- function(s) {
  if (!length(s) || max(s) == min(s)) return(s * 0)
  (s - min(s)) / (max(s) - min(s))
}
zscore <- function(s) {
  if (length(s) < 2 || sd(s) == 0) return(s * 0)
  (s - mean(s)) / sd(s)
}

## ---- carregar corpus ----
source("01a-ler-frases.R")
docs <- carregar_docs_canonico(file.path("..", "corpus"))
docs <- docs[grepl("^d[0-9]+\\.[0-9]+$", names(docs))]
canon <- read.csv(file.path("..", "corpus", "frases-canonicas.csv"),
                  stringsAsFactors = FALSE, fileEncoding = "UTF-8")
origem <- setNames(canon$titulo_artigo, canon$id)
origem <- origem[names(docs)]

limpar <- function(x) {
  x <- tolower(x)
  x <- iconv(x, from = "UTF-8", to = "ASCII//TRANSLIT")
  x[is.na(x)] <- ""
  x <- gsub("[^a-z0-9 ]", " ", x)
  trimws(gsub("\\s+", " ", x))
}
stopwords <- unique(c(
  "de", "o", "a", "e", "um", "uma", "uns", "umas",
  "por", "como", "que", "da", "do", "das", "dos",
  "em", "no", "na", "nos", "nas", "ao", "aos", "as", "os",
  "com", "para", "pelo", "pela", "pelos", "pelas",
  "se", "sua", "seu", "seus", "suas",
  "ou", "mais", "menos", "muito", "muitos", "ja", "tambem",
  "entre", "sobre", "ate", "sem", "sob", "apos",
  "foi", "ser", "sao", "esta", "este", "essa", "esse",
  "isso", "isto", "ele", "ela", "eles", "elas",
  "lhe", "lhes", "me", "te", "vos",
  "ha", "tem", "ter", "pode", "podem"
))
prep <- function(x) {
  t <- unlist(strsplit(limpar(x), " "))
  t <- t[nzchar(t) & !t %in% stopwords]
  if (!length(t)) return(character(0))
  wordStem(t, language = "portuguese")
}

tokens <- lapply(docs, prep)
ids <- names(docs)
vocab <- sort(unique(unlist(tokens)))
tf <- sapply(tokens, function(t) as.integer(table(factor(t, levels = vocab))))
rownames(tf) <- vocab
N <- ncol(tf); dl <- colSums(tf); avgdl <- mean(dl)
df <- rowSums(tf > 0)
idf <- log(N / df)
idf_bm25 <- log((N - df + 0.5) / (df + 0.5) + 1)
w <- tf * idf
# pesos normalizados para MMR
wn_norms <- sqrt(colSums(w^2)); wn_norms[wn_norms == 0] <- 1
wn <- sweep(w, 2, wn_norms, "/")

consulta_vetor <- function(texto) {
  qv <- as.integer(table(factor(prep(texto), levels = vocab))) * idf
  names(qv) <- vocab
  qv
}
rank_bm25 <- function(texto, k1 = 1.2, b = 0.75) {
  termos <- intersect(prep(texto), vocab)
  s <- setNames(rep(0, N), ids)
  for (t in termos) {
    f <- tf[t, ]
    K <- k1 * (1 - b + b * dl / avgdl)
    s <- s + idf_bm25[[t]] * f * (k1 + 1) / (f + K)
  }
  sort(s, decreasing = TRUE)
}
lsa_fit <- function(wmat, k) {
  k <- min(k, min(dim(wmat)) - 1L)
  s <- svd(wmat)
  Uk <- s$u[, 1:k, drop = FALSE]
  Sk <- s$d[1:k]
  Dk <- s$v[, 1:k, drop = FALSE] %*% diag(Sk, nrow = k)
  rownames(Dk) <- colnames(wmat)
  list(Uk = Uk, Sk = Sk, Dk = Dk)
}
rank_lsa <- function(q0, fit) {
  qk <- as.numeric(t(fit$Uk) %*% q0)
  scores <- apply(fit$Dk, 1, function(d) cosseno(qk, d))
  sort(scores, decreasing = TRUE)
}
rrf <- function(..., c = 60) {
  ranks <- list(...)
  all_ids <- unique(unlist(lapply(ranks, names), use.names = FALSE))
  s <- setNames(rep(0, length(all_ids)), all_ids)
  for (r in ranks) {
    pos <- match(all_ids, names(r))
    s <- s + ifelse(is.na(pos), 0, 1 / (c + pos))
  }
  sort(s, decreasing = TRUE)
}
fit_lsa <- lsa_fit(w, as.integer(lsa_k))
estagio1 <- function(texto) {
  rb <- rank_bm25(texto)
  if (modelo == "bm25") return(rb)
  rl <- rank_lsa(consulta_vetor(texto), fit_lsa)
  if (modelo == "lsa") return(rl)
  rrf(rb, rl, c = rrf_c)
}

need <- read.csv(file.path("csv", "05-necessidades.csv"),
                 stringsAsFactors = FALSE, fileEncoding = "UTF-8")
qrels <- read.csv(file.path("csv", "05-qrels.csv"),
                  stringsAsFactors = FALSE, fileEncoding = "UTF-8")
grau_de <- function(qid) {
  s <- qrels[qrels$consulta == qid, ]
  g <- setNames(as.numeric(s$grau), s$documento)
  g[!duplicated(names(g), fromLast = TRUE)]
}
texto_de <- function(qid) {
  t <- need$texto_consulta[need$consulta == qid]
  if (!length(t) || !nzchar(t[[1]])) NA_character_ else t[[1]]
}
com_R <- function(qids) Filter(function(q) sum(grau_de(q) >= limiar) > 0, qids)
dev   <- com_R(consultas_dev)
teste <- com_R(consultas_teste)

rks <- lapply(setNames(c(dev, teste), c(dev, teste)), function(q) estagio1(texto_de(q)))
qts <- lapply(setNames(c(dev, teste), c(dev, teste)), function(q) prep(texto_de(q)))
rks_bm <- lapply(setNames(c(dev, teste), c(dev, teste)), function(q) rank_bm25(texto_de(q)))
rks_lsa <- lapply(setNames(c(dev, teste), c(dev, teste)), function(q)
  rank_lsa(consulta_vetor(texto_de(q)), fit_lsa))

ap_of <- function(ranking, q) metricas_ranking(ranking, grau_de(q), limiar)[["AP"]]
ndcg_of <- function(ranking, q) metricas_ranking(ranking, grau_de(q), limiar)[["nDCG_grad"]]
map_qs <- function(qs, rank_fun) mean(vapply(qs, function(q) ap_of(rank_fun(q), q), numeric(1)))

trecho_txt <- function(id, n = 90) {
  t <- docs[[id]]
  if (nchar(t) > n) paste0(substr(t, 1, n), "...") else t
}

out_lines <- c(
  paste0("modelo=", modelo, " lsa_k=", lsa_k, " rrf_c=", rrf_c, " limiar=", limiar),
  paste0("N=", N, " | dev=", paste(dev, collapse = ","), " | teste=", paste(teste, collapse = ","))
)
emit <- function(...) { msg <- paste0(...); out_lines <<- c(out_lines, msg); cat(msg, "\n") }
emit("===== INICIO EXPERIMENTOS TEMAS =====")

## ========== TEMA 1: proximidade / livre ==========
emit("\n## TEMA1 proximidade")
map0 <- map_qs(dev, function(q) names(rks[[q]]))
emit(sprintf("MAP_dev_estagio1=%.4f", map0))
grade1 <- expand.grid(k = c(3, 5, 10), w = 1:5, versao = c("ord", "livre"),
                      stringsAsFactors = FALSE)
grade1$MAP <- NA_real_
for (i in seq_len(nrow(grade1))) {
  f <- if (grade1$versao[i] == "ord") proximidade else prox_livre
  grade1$MAP[i] <- map_qs(dev, function(q) {
    top <- head(names(rks[[q]]), grade1$k[i])
    sc <- sapply(tokens[top], function(dt) f(qts[[q]], dt, grade1$w[i]))
    names(sc) <- top
    reordenar(rks[[q]], grade1$k[i], sc)
  })
}
best1 <- grade1[which.max(grade1$MAP), ]
if (best1$MAP <= map0 + 1e-12) {
  k1 <- 0L; w1 <- 3L; v1 <- "ord"; map1 <- map0
} else {
  # empates: menor k, prefer w=3
  cands <- grade1[abs(grade1$MAP - best1$MAP) < 1e-12, ]
  cands <- cands[order(cands$k, abs(cands$w - 3), cands$w, cands$versao), ]
  pick <- cands[1, ]
  k1 <- pick$k; w1 <- pick$w; v1 <- pick$versao; map1 <- pick$MAP
}
emit(sprintf("escolha k=%d w=%d versao=%s MAP_dev=%.4f", k1, w1, v1, map1))
f1 <- if (v1 == "ord") proximidade else prox_livre
rank1 <- function(q, k = k1, w = w1) {
  if (k == 0) return(names(rks[[q]]))
  top <- head(names(rks[[q]]), k)
  sc <- sapply(tokens[top], function(dt) f1(qts[[q]], dt, w)); names(sc) <- top
  reordenar(rks[[q]], k, sc)
}
ap0 <- vapply(dev, function(q) ap_of(names(rks[[q]]), q), numeric(1))
ap1 <- vapply(dev, function(q) ap_of(rank1(q), q), numeric(1))
dif <- ap1 - ap0
ajudou <- names(dif)[which.max(dif)]; atrap <- names(dif)[which.min(dif)]
emit(sprintf("ajudou=%s dAP=%.3f | atrapalhou=%s dAP=%.3f",
             ajudou, dif[[ajudou]], atrap, dif[[atrap]]))
emit(sprintf("top5_%s_antes=%s", ajudou, paste(head(names(rks[[ajudou]]), 5), collapse = " ")))
emit(sprintf("top5_%s_depois=%s", ajudou, paste(head(rank1(ajudou), 5), collapse = " ")))
emit(sprintf("texto_%s_1=%s | %s", ajudou, head(names(rks[[ajudou]]), 1),
             trecho_txt(head(names(rks[[ajudou]]), 1))))
map_te0 <- map_qs(teste, function(q) names(rks[[q]]))
map_te1 <- map_qs(teste, function(q) rank1(q))
nd0 <- mean(vapply(teste, function(q) ndcg_of(names(rks[[q]]), q), numeric(1)))
nd1 <- mean(vapply(teste, function(q) ndcg_of(rank1(q), q), numeric(1)))
emit(sprintf("MAP_teste antes=%.4f depois=%.4f | nDCG antes=%.4f depois=%.4f",
             map_te0, map_te1, nd0, nd1))
emit(sprintf("grade_ord_w3_k5=%.4f livre_w3_k5=%.4f",
             grade1$MAP[grade1$k == 5 & grade1$w == 3 & grade1$versao == "ord"],
             grade1$MAP[grade1$k == 5 & grade1$w == 3 & grade1$versao == "livre"]))

## ========== TEMA 2: frase / trecho ==========
emit("\n## TEMA2 frase_exata")
grade2 <- expand.grid(k = c(3, 5, 10), versao = c("frase", "trecho"),
                      stringsAsFactors = FALSE)
grade2$MAP <- NA_real_
for (i in seq_len(nrow(grade2))) {
  f <- if (grade2$versao[i] == "frase") frase else trecho
  grade2$MAP[i] <- map_qs(dev, function(q) {
    top <- head(names(rks[[q]]), grade2$k[i])
    sc <- sapply(tokens[top], function(dt) f(qts[[q]], dt)); names(sc) <- top
    reordenar(rks[[q]], grade2$k[i], sc)
  })
}
# quantos do top-10 tem frase>0
n_frase <- mean(vapply(dev, function(q) {
  top <- head(names(rks[[q]]), 10)
  mean(sapply(tokens[top], function(dt) frase(qts[[q]], dt) > 0))
}, numeric(1)))
emit(sprintf("fracao_top10_com_frase=%.3f MAP_estagio1=%.4f", n_frase, map0))
best2 <- grade2[which.max(grade2$MAP), ]
if (best2$MAP <= map0 + 1e-12 || n_frase < 0.01) {
  # se frase quase ausente e trecho nao ganha, k=0
  if (max(grade2$MAP) <= map0 + 1e-12) {
    k2 <- 0L; v2 <- "nenhum"; map2 <- map0
  } else {
    cands <- grade2[abs(grade2$MAP - max(grade2$MAP)) < 1e-12, ]
    cands <- cands[order(cands$k, cands$versao), ]
    k2 <- cands$k[1]; v2 <- cands$versao[1]; map2 <- cands$MAP[1]
  }
} else {
  cands <- grade2[abs(grade2$MAP - best2$MAP) < 1e-12, ]
  cands <- cands[order(cands$k, cands$versao), ]
  k2 <- cands$k[1]; v2 <- cands$versao[1]; map2 <- cands$MAP[1]
}
emit(sprintf("escolha k=%d versao=%s MAP_dev=%.4f", k2, v2, map2))
rank2 <- function(q) {
  if (k2 == 0 || v2 == "nenhum") return(names(rks[[q]]))
  f <- if (v2 == "frase") frase else trecho
  top <- head(names(rks[[q]]), k2)
  sc <- sapply(tokens[top], function(dt) f(qts[[q]], dt)); names(sc) <- top
  reordenar(rks[[q]], k2, sc)
}
ap0 <- vapply(dev, function(q) ap_of(names(rks[[q]]), q), numeric(1))
ap2 <- vapply(dev, function(q) ap_of(rank2(q), q), numeric(1))
dif <- ap2 - ap0
ajudou2 <- names(dif)[which.max(dif)]; atrap2 <- names(dif)[which.min(dif)]
emit(sprintf("ajudou=%s dAP=%.3f | atrapalhou=%s dAP=%.3f",
             ajudou2, dif[[ajudou2]], atrap2, dif[[atrap2]]))
emit(sprintf("top5_%s_antes=%s", ajudou2, paste(head(names(rks[[ajudou2]]), 5), collapse = " ")))
emit(sprintf("top5_%s_depois=%s", ajudou2, paste(head(rank2(ajudou2), 5), collapse = " ")))
map_te0 <- map_qs(teste, function(q) names(rks[[q]]))
map_te2 <- map_qs(teste, function(q) rank2(q))
emit(sprintf("MAP_teste antes=%.4f depois=%.4f", map_te0, map_te2))
for (vv in c("frase", "trecho")) for (kk in c(3, 5, 10)) {
  emit(sprintf("grade %s k=%d MAP=%.4f", vv, kk,
               grade2$MAP[grade2$versao == vv & grade2$k == kk]))
}

## ========== TEMA 3: cobertura ==========
emit("\n## TEMA3 cobertura")
rank3 <- function(q, k) {
  if (k == 0) return(names(rks[[q]]))
  top <- head(names(rks[[q]]), k)
  sc <- sapply(tokens[top], function(dt) cobertura(qts[[q]], dt, idf_bm25))
  names(sc) <- top
  reordenar(rks[[q]], k, sc)
}
ks3 <- c(0, 3, 5, 10)
for (k in ks3) {
  m <- map_qs(dev, function(q) rank3(q, k))
  n <- mean(vapply(dev, function(q) ndcg_of(rank3(q, k), q), numeric(1)))
  emit(sprintf("k=%d MAP=%.4f nDCG=%.4f", k, m, n))
}
# termos unicos por consulta
emit(paste0("n_termos_dev=", paste(sprintf("%s=%d", dev, vapply(dev, function(q) length(unique(qts[[q]])), 1L)), collapse = " ")))
best_m <- -Inf; k3 <- 0L
for (k in ks3) {
  m <- map_qs(dev, function(q) rank3(q, k))
  if (m > best_m + 1e-12 || (abs(m - best_m) < 1e-12 && k < k3)) {
    best_m <- m; k3 <- k
  }
}
# se empata com k=0, fica k=0
m0 <- map_qs(dev, function(q) rank3(q, 0))
if (best_m <= m0 + 1e-12) k3 <- 0L
emit(sprintf("escolha k=%d MAP_dev=%.4f", k3, map_qs(dev, function(q) rank3(q, k3))))
ap0 <- vapply(dev, function(q) ap_of(rank3(q, 0), q), numeric(1))
ap3 <- vapply(dev, function(q) ap_of(rank3(q, max(k3, 5)), q), numeric(1))  # para casos, usar k=5 se k=0
k_casos <- if (k3 == 0) 5L else k3
ap3 <- vapply(dev, function(q) ap_of(rank3(q, k_casos), q), numeric(1))
dif <- ap3 - ap0
ajudou3 <- names(dif)[which.max(dif)]; atrap3 <- names(dif)[which.min(dif)]
emit(sprintf("casos_com_k=%d ajudou=%s dAP=%.3f atrapalhou=%s dAP=%.3f",
             k_casos, ajudou3, dif[[ajudou3]], atrap3, dif[[atrap3]]))
emit(sprintf("top5_%s_antes=%s", ajudou3, paste(head(rank3(ajudou3, 0), 5), collapse = " ")))
emit(sprintf("top5_%s_depois=%s", ajudou3, paste(head(rank3(ajudou3, k_casos), 5), collapse = " ")))
for (q in teste) {
  emit(sprintf("teste_%s antes=%.3f depois=%.3f", q,
               ap_of(rank3(q, 0), q), ap_of(rank3(q, k3), q)))
}
emit(sprintf("MAP_teste antes=%.4f depois=%.4f",
             map_qs(teste, function(q) rank3(q, 0)),
             map_qs(teste, function(q) rank3(q, k3))))

## ========== TEMA 4: custo x k (proximidade) ==========
emit("\n## TEMA4 custo_k")
ks4 <- c(0, 1, 2, 3, 5, 10, 20, 50, 100)
ks4 <- ks4[ks4 <= N]
rank4 <- function(q, k, janela = 3) {
  if (k == 0) return(names(rks[[q]]))
  top <- head(names(rks[[q]]), k)
  sc <- sapply(tokens[top], function(dt) proximidade(qts[[q]], dt, janela))
  names(sc) <- top
  reordenar(rks[[q]], k, sc)
}
for (k in ks4) {
  t0 <- system.time({
    for (rep in 1:5) for (q in dev) invisible(rank4(q, k))
  })[["elapsed"]]
  ms <- 1000 * t0 / (5 * length(dev))
  m <- map_qs(dev, function(q) rank4(q, k))
  n <- mean(vapply(dev, function(q) ndcg_of(rank4(q, k), q), numeric(1)))
  emit(sprintf("k=%d MAP=%.4f nDCG=%.4f ms=%.2f", k, m, n, ms))
}
# escolha: menor k entre MAP max
maps4 <- sapply(ks4, function(k) map_qs(dev, function(q) rank4(q, k)))
best_map4 <- max(maps4)
k4 <- min(ks4[abs(maps4 - best_map4) < 1e-12])
if (best_map4 <= maps4[ks4 == 0] + 1e-12) k4 <- 0L
emit(sprintf("escolha k=%d MAP_dev=%.4f", k4, maps4[ks4 == k4][[1]]))
ap0 <- vapply(dev, function(q) ap_of(rank4(q, 0), q), numeric(1))
k_casos4 <- if (k4 == 0) 5L else k4
ap4 <- vapply(dev, function(q) ap_of(rank4(q, k_casos4), q), numeric(1))
dif <- ap4 - ap0
emit(sprintf("ajudou=%s dAP=%.3f atrapalhou=%s dAP=%.3f",
             names(dif)[which.max(dif)], max(dif),
             names(dif)[which.min(dif)], min(dif)))
emit(sprintf("MAP_teste antes=%.4f depois=%.4f",
             map_qs(teste, function(q) rank4(q, 0)),
             map_qs(teste, function(q) rank4(q, k4))))

## ========== TEMA 5: MMR ==========
emit("\n## TEMA5 mmr")
rank5 <- function(q, k = 10, lambda = 1) {
  rk <- rks[[q]]
  top <- head(names(rk), k)
  if (max(rk[top]) <= 0) return(names(rk))
  rel <- rk[top] / max(rk[top])
  S <- t(wn[, top, drop = FALSE]) %*% wn[, top, drop = FALSE]
  mmr(rk, k, rel, S, lambda)
}
for (lam in c(1, 0.9, 0.7, 0.5)) {
  m <- map_qs(dev, function(q) rank5(q, 10, lam))
  n <- mean(vapply(dev, function(q) ndcg_of(rank5(q, 10, lam), q), numeric(1)))
  red <- mean(vapply(dev, function(q) redund(rank5(q, 10, lam), wn, 3), numeric(1)))
  emit(sprintf("lambda=%.1f MAP=%.4f nDCG=%.4f red=%.4f", lam, m, n, red))
}
# escolher: preferir menor red se MAP perto; senao maior MAP; lambda=1 baseline
stats5 <- lapply(c(1, 0.9, 0.7, 0.5), function(lam) {
  list(lam = lam,
       MAP = map_qs(dev, function(q) rank5(q, 10, lam)),
       red = mean(vapply(dev, function(q) redund(rank5(q, 10, lam), wn, 3), numeric(1))))
})
map_base5 <- stats5[[1]]$MAP
# se algum lambda melhora MAP, pega o melhor; senao se red cai sem perder MAP demais, pega; senao lambda=1
best5 <- stats5[[1]]
for (s in stats5) {
  if (s$MAP > best5$MAP + 1e-12) best5 <- s
  else if (abs(s$MAP - best5$MAP) < 1e-12 && s$red < best5$red - 1e-12) best5 <- s
}
lam5 <- best5$lam
emit(sprintf("escolha lambda=%.1f MAP_dev=%.4f red=%.4f", lam5, best5$MAP, best5$red))
ap0 <- vapply(dev, function(q) ap_of(rank5(q, 10, 1), q), numeric(1))
ap5 <- vapply(dev, function(q) ap_of(rank5(q, 10, lam5), q), numeric(1))
dif <- ap5 - ap0
emit(sprintf("ajudou=%s dAP=%.3f atrapalhou=%s dAP=%.3f",
             names(dif)[which.max(dif)], max(dif),
             names(dif)[which.min(dif)], min(dif)))
q_show <- names(dif)[which.max(abs(dif))]
emit(sprintf("top5_%s_lam1=%s", q_show, paste(head(rank5(q_show, 10, 1), 5), collapse = " ")))
emit(sprintf("top5_%s_lam_esc=%s", q_show, paste(head(rank5(q_show, 10, lam5), 5), collapse = " ")))
emit(sprintf("MAP_teste lam1=%.4f lam_esc=%.4f",
             map_qs(teste, function(q) rank5(q, 10, 1)),
             map_qs(teste, function(q) rank5(q, 10, lam5))))

## ========== TEMA 6: Rocchio no topo ==========
emit("\n## TEMA6 rocchio")
rocchio_vec <- function(q0, Dr, a = 1, b = 0.75) {
  cr <- if (length(Dr)) rowMeans(w[, Dr, drop = FALSE]) else 0
  a * q0 + b * cr
}
rank6_topo <- function(q, k = 10, m = 2) {
  rk <- rks[[q]]
  q0 <- consulta_vetor(texto_de(q))
  Dr <- head(names(rk), m)
  qm <- rocchio_vec(q0, Dr)
  top <- head(names(rk), k)
  sc <- sapply(top, function(d) cosseno(qm, w[, d])); names(sc) <- top
  reordenar(rk, k, sc)
}
rank6_todo <- function(q, m = 2) {
  rk <- rks[[q]]
  q0 <- consulta_vetor(texto_de(q))
  Dr <- head(names(rk), m)
  qm <- rocchio_vec(q0, Dr)
  sc <- apply(w, 2, function(d) cosseno(qm, d))
  names(sort(sc, decreasing = TRUE))
}
rank6_prox <- function(q, k = 10, janela = 3) {
  top <- head(names(rks[[q]]), k)
  sc <- sapply(tokens[top], function(dt) proximidade(qts[[q]], dt, janela))
  names(sc) <- top
  reordenar(rks[[q]], k, sc)
}
emit(sprintf("MAP estagio1=%.4f prox_k10=%.4f roc_topo_k10_m2=%.4f roc_todo_m2=%.4f",
             map_qs(dev, function(q) names(rks[[q]])),
             map_qs(dev, function(q) rank6_prox(q, 10)),
             map_qs(dev, function(q) rank6_topo(q, 10, 2)),
             map_qs(dev, function(q) rank6_todo(q, 2))))
for (m in 1:3) {
  emit(sprintf("roc_topo m=%d MAP=%.4f", m, map_qs(dev, function(q) rank6_topo(q, 10, m))))
}
# escolha: melhor m em roc_topo; se nao supera estagio1, nao usar (k=0)
maps6 <- sapply(1:3, function(m) map_qs(dev, function(q) rank6_topo(q, 10, m)))
m6 <- which.max(maps6)
map6 <- maps6[m6]
k6 <- 10L
if (map6 <= map0 + 1e-12) { k6 <- 0L; m6 <- 2L; map6 <- map0 }
emit(sprintf("escolha k=%d m=%d MAP_dev=%.4f", k6, m6, map6))
rank6 <- function(q) if (k6 == 0) names(rks[[q]]) else rank6_topo(q, k6, m6)
ap0 <- vapply(dev, function(q) ap_of(names(rks[[q]]), q), numeric(1))
ap6 <- vapply(dev, function(q) ap_of(rank6_topo(q, 10, m6), q), numeric(1))
dif <- ap6 - ap0
emit(sprintf("ajudou=%s dAP=%.3f atrapalhou=%s dAP=%.3f",
             names(dif)[which.max(dif)], max(dif),
             names(dif)[which.min(dif)], min(dif)))
qa <- names(dif)[which.max(dif)]
emit(sprintf("top5_%s_antes=%s", qa, paste(head(names(rks[[qa]]), 5), collapse = " ")))
emit(sprintf("top5_%s_depois=%s", qa, paste(head(rank6_topo(qa, 10, m6), 5), collapse = " ")))
# termos qm
q0 <- consulta_vetor(texto_de(qa)); Dr <- head(names(rks[[qa]]), m6)
qm <- rocchio_vec(q0, Dr)
emit(sprintf("termos_qm_%s=%s", qa, paste(head(names(sort(qm, decreasing = TRUE)), 8), collapse = " ")))
emit(sprintf("MAP_teste antes=%.4f depois=%.4f",
             map_qs(teste, function(q) names(rks[[q]])),
             map_qs(teste, function(q) rank6(q))))

## ========== TEMA 7: combinar escores ==========
emit("\n## TEMA7 combinar_escores")
fundir <- function(r1, r2, norm, alfa = 0.5) {
  d <- intersect(names(r1), names(r2))
  s <- alfa * norm(r1[d]) + (1 - alfa) * norm(r2[d])
  names(s) <- d
  sort(s, decreasing = TRUE)
}
rank7 <- function(q, norm_name = "minmax", alfa = 0.5, k = 10) {
  rk <- rks[[q]]
  rb <- rks_bm[[q]]; rl <- rks_lsa[[q]]
  norm <- if (norm_name == "minmax") minmax else zscore
  sc <- fundir(rb, rl, norm, alfa)
  if (k == 0) return(names(rk))
  # alinhar sc ao top-k
  top <- head(names(rk), k)
  sc_top <- sc[top]; sc_top[is.na(sc_top)] <- 0
  names(sc_top) <- top
  reordenar(rk, k, sc_top)
}
grade7 <- expand.grid(norm = c("minmax", "zscore"), alfa = c(0.2, 0.5, 0.8),
                      stringsAsFactors = FALSE)
grade7$MAP <- NA_real_
for (i in seq_len(nrow(grade7))) {
  grade7$MAP[i] <- map_qs(dev, function(q) rank7(q, grade7$norm[i], grade7$alfa[i], 10))
}
emit(sprintf("MAP_estagio1=%.4f", map0))
for (i in seq_len(nrow(grade7))) {
  emit(sprintf("norm=%s alfa=%.1f MAP=%.4f", grade7$norm[i], grade7$alfa[i], grade7$MAP[i]))
}
best7 <- grade7[which.max(grade7$MAP), ]
if (best7$MAP <= map0 + 1e-12) {
  n7 <- "nenhum"; a7 <- NA; map7 <- map0; k7 <- 0L
} else {
  n7 <- best7$norm; a7 <- best7$alfa; map7 <- best7$MAP; k7 <- 10L
}
emit(sprintf("escolha norm=%s alfa=%s k=%d MAP_dev=%.4f", n7, a7, k7, map7))
rank7f <- function(q) {
  if (k7 == 0) names(rks[[q]]) else rank7(q, n7, a7, k7)
}
ap0 <- vapply(dev, function(q) ap_of(names(rks[[q]]), q), numeric(1))
ap7 <- vapply(dev, function(q) {
  if (k7 == 0) ap_of(names(rks[[q]]), q)
  else ap_of(rank7(q, n7, if (is.na(a7)) 0.5 else a7, 10), q)
}, numeric(1))
dif <- ap7 - ap0
emit(sprintf("ajudou=%s dAP=%.3f atrapalhou=%s dAP=%.3f",
             names(dif)[which.max(dif)], max(dif),
             names(dif)[which.min(dif)], min(dif)))
emit(sprintf("MAP_teste antes=%.4f depois=%.4f",
             map_qs(teste, function(q) names(rks[[q]])),
             map_qs(teste, function(q) rank7f(q))))
nd0 <- mean(vapply(teste, function(q) ndcg_of(names(rks[[q]]), q), numeric(1)))
nd7 <- mean(vapply(teste, function(q) ndcg_of(rank7f(q), q), numeric(1)))
emit(sprintf("nDCG_teste antes=%.4f depois=%.4f", nd0, nd7))

## ========== TEMA 8: posicao / titulo ==========
emit("\n## TEMA8 posicao_titulo")
tit_tok <- lapply(origem, prep)
bonus_pos <- function(qt, id, campo) {
  b_ini <- inicio(qt, tokens[[id]])
  b_tit <- titulo_sc(qt, tit_tok[[id]])
  if (campo == "inicio") b_ini else if (campo == "titulo") b_tit else b_ini + b_tit
}
rank8 <- function(q, campo = "inicio", k = 5) {
  rk <- rks[[q]]
  if (k == 0) return(names(rk))
  top <- head(names(rk), k)
  sc <- sapply(top, function(id) bonus_pos(qts[[q]], id, campo))
  names(sc) <- top
  reordenar(rk, k, sc)
}
grade8 <- expand.grid(campo = c("inicio", "titulo", "ambos"), k = c(3, 5, 10),
                      stringsAsFactors = FALSE)
grade8$MAP <- NA_real_
for (i in seq_len(nrow(grade8))) {
  grade8$MAP[i] <- map_qs(dev, function(q) rank8(q, grade8$campo[i], grade8$k[i]))
}
emit(sprintf("MAP_estagio1=%.4f", map0))
for (i in seq_len(nrow(grade8))) {
  emit(sprintf("campo=%s k=%d MAP=%.4f", grade8$campo[i], grade8$k[i], grade8$MAP[i]))
}
best8 <- grade8[which.max(grade8$MAP), ]
if (best8$MAP <= map0 + 1e-12) {
  c8 <- "nenhum"; k8 <- 0L; map8 <- map0
} else {
  cands <- grade8[abs(grade8$MAP - best8$MAP) < 1e-12, ]
  cands <- cands[order(cands$k, cands$campo), ]
  c8 <- cands$campo[1]; k8 <- cands$k[1]; map8 <- cands$MAP[1]
}
emit(sprintf("escolha campo=%s k=%d MAP_dev=%.4f", c8, k8, map8))
rank8f <- function(q) if (k8 == 0) names(rks[[q]]) else rank8(q, c8, k8)
ap0 <- vapply(dev, function(q) ap_of(names(rks[[q]]), q), numeric(1))
k_casos8 <- if (k8 == 0) 5L else k8
c_casos8 <- if (c8 == "nenhum") "inicio" else c8
ap8 <- vapply(dev, function(q) ap_of(rank8(q, c_casos8, k_casos8), q), numeric(1))
dif <- ap8 - ap0
emit(sprintf("ajudou=%s dAP=%.3f atrapalhou=%s dAP=%.3f",
             names(dif)[which.max(dif)], max(dif),
             names(dif)[which.min(dif)], min(dif)))
qa <- names(dif)[which.max(dif)]
emit(sprintf("top5_%s_antes=%s", qa, paste(head(names(rks[[qa]]), 5), collapse = " ")))
emit(sprintf("top5_%s_depois=%s", qa, paste(head(rank8(qa, c_casos8, k_casos8), 5), collapse = " ")))
emit(sprintf("titulos_%s=%s", qa, paste(unique(origem[head(names(rks[[qa]]), 5)]), collapse = " | ")))
emit(sprintf("MAP_teste antes=%.4f depois=%.4f",
             map_qs(teste, function(q) names(rks[[q]])),
             map_qs(teste, function(q) rank8f(q))))

# textos das consultas para o consolidado
emit("\n## CONSULTAS")
for (q in c(dev, teste)) {
  emit(sprintf("%s|%s|tokens=%s", q, texto_de(q), paste(qts[[q]], collapse = " ")))
}

emit("\n===== FIM =====")
out_path <- file.path("..", "..", "consolidados", "consolidados-temas", "experimentos-m4-resumo.txt")
writeLines(out_lines, out_path, useBytes = TRUE)
cat("Resumo salvo em", normalizePath(out_path), "\n")
