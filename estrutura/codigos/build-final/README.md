# build-final — demo do motor (Team Shannon)

Produto para a apresentação: busca ao vivo com o motor final  
(`modelo = hibrido` + proximidade `rerank_k` / `janela` de `../config.R`).

## Como rodar

```bash
cd estrutura/codigos/build-final

# roteiro das 3 perguntas da ficha
Rscript demo.R

# consulta livre
Rscript buscar.R "localizacao porto de santos"
Rscript buscar.R "porto organizado santos"
```

Requisito: pacote R `SnowballC`.

## Arquivos

| Arquivo | Papel |
|---|---|
| `motor.R` | Carrega corpus + `config.R` e define `buscar()` / `imprimir_busca()` |
| `buscar.R` | CLI: uma consulta → top-5 |
| `demo.R` | Três consultas da ficha, em sequência |

Não altera `config.R`. Para mudar o motor, edite `../config.R` e rode de novo.
