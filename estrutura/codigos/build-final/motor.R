# motor.R - carrega corpus + config e expoe buscar()
# Team Shannon · PI III · build-final

user_lib <- path.expand("~/R/win-library/4.6")
if (dir.exists(user_lib)) .libPaths(c(user_lib, .libPaths()))
if (!requireNamespace("SnowballC", quietly = TRUE)) {
  stop("Instale SnowballC: install.packages('SnowballC')")
}
library(SnowballC)

ROOT <- normalizePath(file.path(".."), winslash = "/", mustWork = TRUE)
setwd(ROOT)
source("config.R")
source("01a-ler-frases.R")

if (!exists("modelo"))  modelo  <- "hibrido"
if (!exists("lsa_k"))   lsa_k   <- 20L
if (!exists("rrf_c"))   rrf_c   <- 60
if (!exists("rerank_k")) rerank_k <- 5L
if (!exists("janela"))  janela  <- 3L

docs <- carregar_docs_canonico(file.path("..", "corpus"))
docs <- docs[grepl("^d[0-9]+\\.[0-9]+$", names(docs))]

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

cosseno <- function(a, b) {
  na <- sqrt(sum(a^2)); nb <- sqrt(sum(b^2))
  if (na == 0 || nb == 0) return(0)
  sum(a * b) / (na * nb)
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

reordenar <- function(rk, k, sc) {
  k <- min(k, length(rk))
  if (k <= 0) return(names(rk))
  top <- names(rk)[1:k]
  sc_top <- sc[top]; sc_top[is.na(sc_top)] <- 0
  nova <- top[order(-sc_top, seq_along(top))]
  c(nova, names(rk)[-(1:k)])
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
  k <- min(as.integer(k), min(dim(wmat)) - 1L)
  s <- svd(wmat)
  Uk <- s$u[, 1:k, drop = FALSE]
  Sk <- s$d[1:k]
  Dk <- s$v[, 1:k, drop = FALSE] %*% diag(Sk, nrow = k)
  rownames(Dk) <- colnames(wmat)
  list(Uk = Uk, Dk = Dk)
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

fit_lsa <- lsa_fit(w, lsa_k)
estagio1 <- function(texto) {
  rb <- rank_bm25(texto)
  if (modelo == "bm25") return(rb)
  rl <- rank_lsa(consulta_vetor(texto), fit_lsa)
  if (modelo == "lsa") return(rl)
  rrf(rb, rl, c = rrf_c)
}

trecho <- function(id, n = 120) {
  t <- docs[[id]]
  if (nchar(t) > n) paste0(substr(t, 1, n), "...") else t
}

#' Busca no motor final (hibrido + proximidade)
#' @return data.frame pos, id, score_estagio1, prox, texto
buscar <- function(consulta, top = 5L, k = rerank_k, wjan = janela) {
  rk <- estagio1(consulta)
  qt <- prep(consulta)
  if (k > 0 && length(qt) > 1) {
    topk <- head(names(rk), k)
    sc <- sapply(tokens[topk], function(dt) proximidade(qt, dt, wjan))
    names(sc) <- topk
    ranking <- reordenar(rk, k, sc)
  } else {
    ranking <- names(rk)
    sc <- setNames(numeric(0), character(0))
  }
  ids_out <- head(ranking, top)
  data.frame(
    pos = seq_along(ids_out),
    id = ids_out,
    score_estagio1 = as.numeric(rk[ids_out]),
    prox = vapply(ids_out, function(id) {
      if (!length(qt)) return(0)
      proximidade(qt, tokens[[id]], wjan)
    }, numeric(1)),
    texto = vapply(ids_out, trecho, character(1)),
    stringsAsFactors = FALSE
  )
}

imprimir_busca <- function(consulta, top = 5L) {
  cat("============================================================\n")
  cat("Team Shannon · motor final · modelo =", modelo,
      "| rerank_k =", rerank_k, "| janela =", janela, "\n")
  cat("Consulta:", consulta, "\n")
  cat("============================================================\n")
  res <- buscar(consulta, top = top)
  for (i in seq_len(nrow(res))) {
    cat(sprintf("%d. %-6s  s1=%.4f  prox=%.3f\n   %s\n",
                res$pos[i], res$id[i], res$score_estagio1[i],
                res$prox[i], res$texto[i]))
  }
  invisible(res)
}

cat("Motor carregado:", N, "frases | modelo =", modelo,
    "| rerank_k =", rerank_k, "| janela =", janela, "\n")
