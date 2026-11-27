# demo.R - roteiro ao vivo (3 perguntas da ficha do projeto)
# Na apresentacao: Rscript demo.R

args_cmd <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args_cmd, value = TRUE)
if (length(file_arg) == 1) {
  setwd(dirname(normalizePath(sub("^--file=", "", file_arg))))
}

source("motor.R")

consultas <- c(
  "localizacao porto de santos guarujá cubatão",
  "quem administra o porto de santos autoridade portuaria",
  "francisco de paula ribeiro porto santos"
)

cat("\n*** DEMO Team Shannon · 3 consultas da ficha ***\n\n")
for (q in consultas) {
  imprimir_busca(q, top = 5L)
  cat("\n")
}
cat("Fim da demo. Para consulta livre: Rscript buscar.R \"...\"\n")
