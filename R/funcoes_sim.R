# =============================================================================
# Funções auxiliares — download do SIM com cache (Projeto II / AA9)
# -----------------------------------------------------------------------------
# baixar_ano(ano): baixa a Declaração de Óbito (SIM-DO) de TODAS as UFs para
# um ano, filtra imediatamente a causa sorteada (CID-10 V40–V49), roda
# process_sim() apenas no subconjunto e salva em cache/sim_<ano>.rds.
# Se o arquivo de cache já existir, apenas lê do disco.
# =============================================================================

suppressPackageStartupMessages({
  library(microdatasus)
  library(dplyr)
  library(stringr)
})

# Acidentes envolvendo ocupantes de automóvel: V40–V49
CID_CODES <- sprintf("V%02d", 40:49)

PASTA_CACHE <- "cache"

baixar_ano <- function(ano, pasta = PASTA_CACHE, cid = CID_CODES) {
  dir.create(pasta, showWarnings = FALSE, recursive = TRUE)
  arq <- file.path(pasta, sprintf("sim_%d.rds", ano))
  if (file.exists(arq)) return(readRDS(arq))

  message(sprintf(">> Baixando SIM-DO %d (todas as UFs)...", ano))
  sim <- fetch_datasus(
    year_start = ano, year_end = ano,
    uf = "all",                          # todas as UFs (NÃO usar "AC")
    information_system = "SIM-DO",
    vars = c("DTOBITO", "IDADE", "SEXO", "CODMUNRES", "CAUSABAS"),
    stop_on_error = TRUE,                # para se algum arquivo falhar
    timeout = 1200
  )
  n_total <- nrow(sim)                   # total de óbitos (todas as causas)

  # Filtra a causa ANTES do process_sim() para economizar memória
  sim <- sim |>
    filter(str_sub(CAUSABAS, 1, 3) %in% cid)

  sim <- process_sim(sim, municipality_data = FALSE) |>
    mutate(ano_arquivo = ano)

  attr(sim, "n_total_obitos_ano") <- n_total
  saveRDS(sim, arq)
  rm(n_total); gc(verbose = FALSE)
  sim
}

# Permite rodar como: Rscript R/funcoes_sim.R 2000 2001 ...  (pré-aquece cache)
if (sys.nframe() == 0L) {
  anos <- as.integer(commandArgs(trailingOnly = TRUE))
  for (a in anos) {
    x <- baixar_ano(a)
    message(sprintf("OK %d: %d óbitos V40–V49 (de %s óbitos no ano)",
                    a, nrow(x), format(attr(x, "n_total_obitos_ano"))))
  }
}
