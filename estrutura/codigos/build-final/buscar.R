# buscar.R - uma consulta no motor final
# Uso:
#   Rscript buscar.R "localizacao porto de santos"
#   Rscript buscar.R "o que e porto organizado"

args_cmd <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args_cmd, value = TRUE)
if (length(file_arg) == 1) {
  setwd(dirname(normalizePath(sub("^--file=", "", file_arg))))
}

source("motor.R")

args <- commandArgs(trailingOnly = TRUE)
if (!length(args) || !nzchar(trimws(paste(args, collapse = " ")))) {
  cat("Uso: Rscript buscar.R \"sua consulta aqui\"\n")
  cat("Ex.:  Rscript buscar.R \"localizacao porto de santos\"\n")
  quit(save = "no", status = 1)
}
consulta <- paste(args, collapse = " ")
imprimir_busca(consulta, top = 5L)
