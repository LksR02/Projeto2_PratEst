# =============================================================================
# PROJETO II — Prática Estatística II (UFF, 2026.2)
# Atividade Avaliativa 9 — Extração e construção da base de dados
# -----------------------------------------------------------------------------
# Estudante : Lucas Rodrigo de Moura Aragão
# Causa     : Acidentes envolvendo ocupantes de automóvel (CID-10 V40–V49)
# Período   : 2000–2024
# Fontes    : óbitos — SIM/DATASUS via microdatasus (SIM-DO, todas as UFs)
#             população — brpop::mun_sex_pop(source = "datasus2024")
# Saída     : projeto_II.parquet (8 colunas: Ano, Codigo_local, Nome_local,
#             Sexo, Faixa_etaria, Obitos, Populacao, Taxa)
#
# O script roda do início ao fim sem intervenção manual. Os downloads do SIM
# ficam em cache/ (um .rds por ano, já filtrado para V40–V49), então a segunda
# execução é rápida. Todas as verificações usam stopifnot(): se alguma falhar,
# o script para antes de exportar.
# =============================================================================

# ---- 0. Pacotes e parâmetros -------------------------------------------------
suppressPackageStartupMessages({
  library(microdatasus)   # fetch_datasus(), process_sim()
  library(brpop)          # mun_sex_pop()
  library(dplyr)
  library(tidyr)
  library(stringr)
  library(arrow)          # write_parquet()
  library(geobr)          # nomes e malha dos municípios do RJ
  library(sf)
})

source("R/funcoes_sim.R")   # define CID_CODES (V40–V49) e baixar_ano()

CAUSA        <- "Acidentes envolvendo ocupantes de automóvel"
ANOS         <- 2000:2024
ARQ_SAIDA    <- "projeto_II.parquet"
ARQ_DASH     <- "dashboard/projeto_II.parquet"   # cópia usada pelo dashboard
ARQ_SHAPE    <- "dashboard/rj_municipios.rds"    # malha do RJ (para a AA10)

FAIXAS <- c("<5 anos", "5 a 9 anos", "10 a 14 anos", "15 a 19 anos",
            "20 a 24 anos", "25 a 29 anos", "30 a 34 anos", "35 a 39 anos",
            "40 a 44 anos", "45 a 49 anos", "50 a 54 anos", "55 a 59 anos",
            "60 a 64 anos", "65 a 69 anos", "70 a 74 anos", "75 a 79 anos",
            "80 anos ou mais")
FAIXAS_COM_TOTAL <- c(FAIXAS, "Total")
SEXOS <- c("Masculino", "Feminino", "Total")

UFS <- tibble::tribble(
  ~cod_uf, ~sigla, ~nome_uf,
  11, "RO", "Rondônia",            12, "AC", "Acre",
  13, "AM", "Amazonas",            14, "RR", "Roraima",
  15, "PA", "Pará",                16, "AP", "Amapá",
  17, "TO", "Tocantins",           21, "MA", "Maranhão",
  22, "PI", "Piauí",               23, "CE", "Ceará",
  24, "RN", "Rio Grande do Norte", 25, "PB", "Paraíba",
  26, "PE", "Pernambuco",          27, "AL", "Alagoas",
  28, "SE", "Sergipe",             29, "BA", "Bahia",
  31, "MG", "Minas Gerais",        32, "ES", "Espírito Santo",
  33, "RJ", "Rio de Janeiro",      35, "SP", "São Paulo",
  41, "PR", "Paraná",              42, "SC", "Santa Catarina",
  43, "RS", "Rio Grande do Sul",   50, "MS", "Mato Grosso do Sul",
  51, "MT", "Mato Grosso",         52, "GO", "Goiás",
  53, "DF", "Distrito Federal"
)
REGIOES <- tibble::tibble(
  cod_reg  = 1:5,
  nome_reg = c("Norte", "Nordeste", "Sudeste", "Sul", "Centro-Oeste")
)

# Converte idade (anos) em rótulo de faixa quinquenal; NA continua NA
faixa_de_idade <- function(idade) {
  li <- pmin(floor(idade / 5) * 5, 80)
  out <- case_when(
    is.na(li) ~ NA_character_,
    li == 0   ~ "<5 anos",
    li == 80  ~ "80 anos ou mais",
    TRUE      ~ paste0(li, " a ", li + 4, " anos")
  )
  out
}

num <- function(x) suppressWarnings(as.numeric(as.character(x)))

# ---- 1. Óbitos: download ano a ano (com cache) -------------------------------
lista_sim <- lapply(ANOS, baixar_ano)
names(lista_sim) <- ANOS

n_total_ano <- sapply(lista_sim, attr, "n_total_obitos_ano")
sim <- bind_rows(lista_sim)

# Confere se os 25 anos vieram e se nenhum ano tem volume estranho
stopifnot(setequal(unique(sim$ano_arquivo), ANOS))
stopifnot(all(n_total_ano > 0))
resumo_download <- sim |>
  count(ano_arquivo, name = "obitos_V40_V49") |>
  mutate(obitos_todas_causas = n_total_ano[as.character(ano_arquivo)],
         var_pct = round(100 * (obitos_V40_V49 / lag(obitos_V40_V49) - 1), 1))
cat("\n== Óbitos por ano de arquivo (V40–V49) ==\n")
print(resumo_download, n = Inf)

# ---- 2. Tratamento das variáveis ---------------------------------------------
cat("\n== Valores de SEXO após process_sim() ==\n")
print(count(sim, SEXO))

# Malha/nomes dos municípios do RJ (geobr devolve código de 7 dígitos)
rj_shape <- geobr::read_municipality(code_muni = "RJ", year = 2020,
                                     showProgress = FALSE) |>
  mutate(Codigo_local = as.integer(substr(code_muni, 1, 6)))
dir.create(dirname(ARQ_SHAPE), showWarnings = FALSE, recursive = TRUE)
saveRDS(rj_shape, ARQ_SHAPE)
MUN_RJ <- rj_shape |> st_drop_geometry() |>
  transmute(Codigo_local, Nome_local = name_muni)

obitos <- sim |>
  mutate(
    # Ano de ocorrência a partir de DTOBITO; se faltar, usa o ano do arquivo
    data_obito = as.Date(DTOBITO),
    Ano = as.integer(format(data_obito, "%Y")),
    Ano = if_else(is.na(Ano), as.integer(ano_arquivo), Ano),

    # Sexo: só Masculino/Feminino são válidos; o resto é ignorado (NA)
    Sexo = if_else(SEXO %in% c("Masculino", "Feminino"), SEXO, NA_character_),

    # Idade em anos. IDADEanos = NA NÃO é idade ignorada: se a idade veio em
    # minutos/horas/dias/meses, o óbito é de menor de 1 ano (idade 0).
    idade_anos = num(IDADEanos),
    menor_1ano = !is.na(num(IDADEminutos)) | !is.na(num(IDADEhoras)) |
                 !is.na(num(IDADEdias))    | !is.na(num(IDADEmeses)),
    # Código SIM com 1º dígito 5 = 100 anos ou mais (garantia extra)
    idade_100  = str_sub(IDADE, 1, 1) == "5" & !is.na(IDADE),
    idade = case_when(
      !is.na(idade_anos) ~ idade_anos,
      idade_100          ~ 100 + num(str_sub(IDADE, 2, 3)),
      menor_1ano         ~ 0,
      TRUE               ~ NA_real_
    ),
    Faixa = faixa_de_idade(idade),

    # Geografia de residência
    mun6   = str_sub(CODMUNRES, 1, 6),
    cod_uf = as.integer(str_sub(mun6, 1, 2)),
    cod_uf = if_else(cod_uf %in% UFS$cod_uf, cod_uf, NA_integer_),
    cod_reg = cod_uf %/% 10L,
    # Município do RJ só se o código estiver entre os 92 (330000 = ignorado)
    cod_mun_rj = if_else(num(mun6) %in% MUN_RJ$Codigo_local,
                         as.integer(mun6), NA_integer_)
  ) |>
  filter(Ano %in% ANOS)

stopifnot(all(obitos$Faixa %in% c(FAIXAS, NA)))

cat("\n== Informações ignoradas (óbitos V40–V49, 2000–2024) ==\n")
ignorados <- obitos |>
  summarise(total = n(),
            sexo_ignorado  = sum(is.na(Sexo)),
            idade_ignorada = sum(is.na(Faixa)),
            uf_ignorada    = sum(is.na(cod_uf)),
            rj_mun_ignorado = sum(cod_uf %in% 33 & is.na(cod_mun_rj)),
            menores_1ano   = sum(idade == 0, na.rm = TRUE))
print(ignorados)

# ---- 3. População (brpop) ----------------------------------------------------
pop_raw <- mun_sex_pop(source = "datasus2024")

cat("\n== Categorias do brpop ==\n")
print(distinct(pop_raw, sex))
print(distinct(pop_raw, age_group), n = Inf)

pop <- pop_raw |>
  filter(age_group != "Total", year %in% ANOS) |>   # descarta totais (evita dupla contagem)
  mutate(
    Ano  = as.integer(year),
    # "Female" contém "male": testar feminino primeiro
    Sexo = case_when(str_detect(str_to_lower(sex), "^female") ~ "Feminino",
                     str_detect(str_to_lower(sex), "^male")   ~ "Masculino"),
    li   = as.integer(str_extract(age_group, "\\d+")),
    Faixa = faixa_de_idade(li),
    mun6  = as.integer(substr(sprintf("%07d", as.integer(code_muni)), 1, 6)),
    cod_uf  = mun6 %/% 10000L,
    cod_reg = cod_uf %/% 10L,
    cod_mun_rj = if_else(mun6 %in% MUN_RJ$Codigo_local, mun6, NA_integer_)
  ) |>
  group_by(Ano, mun6, cod_uf, cod_reg, cod_mun_rj, Sexo, Faixa) |>
  summarise(pop = sum(pop), .groups = "drop")

stopifnot(
  !anyNA(pop$Sexo), !anyNA(pop$Faixa),
  n_distinct(pop$Faixa) == 17, n_distinct(pop$Sexo) == 2,
  setequal(unique(pop$Ano), ANOS),
  all(pop$cod_uf %in% UFS$cod_uf),
  n_distinct(pop$cod_mun_rj, na.rm = TRUE) == 92
)
cat("\nMunicípios por ano na população:",
    paste(range(count(distinct(pop, Ano, mun6), Ano)$n), collapse = "–"), "\n")

# ---- 4. Agregação com a regra dos totais -------------------------------------
# Empilha cada registro em todos os níveis geográficos a que pertence.
empilhar_niveis <- function(df) {
  bind_rows(
    df |> mutate(Codigo_local = 0L),
    df |> filter(!is.na(cod_reg))    |> mutate(Codigo_local = as.integer(cod_reg)),
    df |> filter(!is.na(cod_uf))     |> mutate(Codigo_local = as.integer(cod_uf)),
    df |> filter(!is.na(cod_mun_rj)) |> mutate(Codigo_local = as.integer(cod_mun_rj))
  )
}

# 4 blocos: (sexo, faixa) específicos; sexo × Total; Total × faixa; Total × Total.
# 'valor' = NULL conta registros (óbitos); senão soma a coluna (população).
agregar_4_blocos <- function(df, valor = NULL) {
  resumir <- function(d, ...) {
    if (is.null(valor)) d |> group_by(Ano, Codigo_local, ...) |> summarise(v = n(), .groups = "drop")
    else d |> group_by(Ano, Codigo_local, ...) |> summarise(v = sum(.data[[valor]]), .groups = "drop")
  }
  bind_rows(
    df |> filter(!is.na(Sexo), !is.na(Faixa)) |> resumir(Sexo, Faixa),
    df |> filter(!is.na(Sexo)) |> resumir(Sexo) |> mutate(Faixa = "Total"),
    df |> filter(!is.na(Faixa)) |> resumir(Faixa) |> mutate(Sexo = "Total"),
    df |> resumir() |> mutate(Sexo = "Total", Faixa = "Total")
  )
}

obitos_agg <- obitos |> empilhar_niveis() |> agregar_4_blocos() |>
  rename(Obitos = v)
pop_agg <- pop |> empilhar_niveis() |> agregar_4_blocos(valor = "pop") |>
  rename(Populacao = v)

# ---- 5. Grade completa e junção ----------------------------------------------
locais <- bind_rows(
  tibble(Codigo_local = 0L, Nome_local = "Brasil"),
  REGIOES |> transmute(Codigo_local = cod_reg, Nome_local = nome_reg),
  UFS     |> transmute(Codigo_local = as.integer(cod_uf), Nome_local = nome_uf)
)

grade <- bind_rows(
  expand_grid(Ano = ANOS, locais, Sexo = SEXOS, Faixa = FAIXAS_COM_TOTAL),
  expand_grid(Ano = ANOS, MUN_RJ, Sexo = SEXOS, Faixa = "Total")
)

base_final <- grade |>
  left_join(obitos_agg, by = c("Ano", "Codigo_local", "Sexo", "Faixa")) |>
  left_join(pop_agg,    by = c("Ano", "Codigo_local", "Sexo", "Faixa")) |>
  mutate(Obitos = as.integer(coalesce(Obitos, 0L)),
         Populacao = as.numeric(Populacao),
         Taxa = Obitos / Populacao * 100000) |>
  rename(Faixa_etaria = Faixa) |>
  select(Ano, Codigo_local, Nome_local, Sexo, Faixa_etaria,
         Obitos, Populacao, Taxa) |>
  arrange(Ano, Codigo_local, match(Sexo, SEXOS),
          match(Faixa_etaria, FAIXAS_COM_TOTAL))

# ---- 6. Verificações obrigatórias --------------------------------------------
cat("\n== Verificações ==\n")
chk <- function(desc, cond) { cat(sprintf("[%s] %s\n", if (cond) "OK" else "FALHOU", desc)); stopifnot(cond) }

chk("51.450 linhas (33 locais × 25 × 3 × 18 + 92 mun. × 25 × 3)",
    nrow(base_final) == 33 * 25 * 3 * 18 + 92 * 25 * 3)
chk("sem duplicatas de Ano × Codigo_local × Sexo × Faixa_etaria",
    !anyDuplicated(base_final[c("Ano", "Codigo_local", "Sexo", "Faixa_etaria")]))
chk("25 anos presentes", setequal(unique(base_final$Ano), ANOS))
chk("33 + 92 locais presentes", n_distinct(base_final$Codigo_local) == 125)
chk("categorias de sexo corretas", setequal(unique(base_final$Sexo), SEXOS))
chk("categorias de faixa corretas", setequal(unique(base_final$Faixa_etaria), FAIXAS_COM_TOTAL))
chk("municípios do RJ só com faixa Total",
    all(base_final$Faixa_etaria[base_final$Codigo_local > 100000] == "Total"))
chk("nenhum Nome_local / Populacao NA", !anyNA(base_final$Nome_local) && !anyNA(base_final$Populacao))
chk("população > 0 e taxa finita", all(base_final$Populacao > 0) && all(is.finite(base_final$Taxa)))

tt <- base_final |> filter(Sexo == "Total", Faixa_etaria == "Total")
br_ano <- tt |> filter(Codigo_local == 0) |> select(Ano, br = Obitos, pop_br = Populacao)
reg_ano <- tt |> filter(Codigo_local %in% 1:5) |> group_by(Ano) |>
  summarise(reg = sum(Obitos), pop_reg = sum(Populacao))
uf_ano <- tt |> filter(Codigo_local %in% UFS$cod_uf) |> group_by(Ano) |>
  summarise(uf = sum(Obitos), pop_uf = sum(Populacao))
reg_cmp <- br_ano |> left_join(reg_ano, by = "Ano") |> left_join(uf_ano, by = "Ano") |>
  left_join(count(obitos, Ano, name = "registros"), by = "Ano")

chk("Brasil (Total/Total) = nº de registros filtrados, por ano", all(reg_cmp$br == reg_cmp$registros))
chk("óbitos: soma UFs = soma regiões <= Brasil, por ano",
    all(reg_cmp$uf == reg_cmp$reg) && all(reg_cmp$reg <= reg_cmp$br))
chk("população: Brasil = soma regiões = soma UFs",
    isTRUE(all.equal(reg_cmp$pop_br, reg_cmp$pop_reg)) && isTRUE(all.equal(reg_cmp$pop_br, reg_cmp$pop_uf)))

rj_cmp <- tt |> filter(Codigo_local == 33) |> select(Ano, rj_ob = Obitos, rj_pop = Populacao) |>
  left_join(tt |> filter(Codigo_local > 100000) |> group_by(Ano) |>
              summarise(mun_ob = sum(Obitos), mun_pop = sum(Populacao)), by = "Ano")
chk("população RJ (UF 33) = soma dos 92 municípios", isTRUE(all.equal(rj_cmp$rj_pop, rj_cmp$mun_pop)))
chk("óbitos: soma dos 92 municípios <= RJ (UF)", all(rj_cmp$mun_ob <= rj_cmp$rj_ob))

# Para todos os estratos da população, Total por soma; para óbitos, <= Total
sx <- base_final |> filter(Sexo != "Total") |>
  group_by(Ano, Codigo_local, Faixa_etaria) |>
  summarise(ob_mf = sum(Obitos), pop_mf = sum(Populacao), .groups = "drop") |>
  inner_join(base_final |> filter(Sexo == "Total"),
             by = c("Ano", "Codigo_local", "Faixa_etaria"))
chk("Masculino + Feminino <= Total (óbitos)", all(sx$ob_mf <= sx$Obitos))
chk("Masculino + Feminino = Total (população)", isTRUE(all.equal(sx$pop_mf, sx$Populacao)))

fx <- base_final |> filter(Faixa_etaria != "Total") |>
  group_by(Ano, Codigo_local, Sexo) |>
  summarise(ob_fx = sum(Obitos), pop_fx = sum(Populacao), .groups = "drop") |>
  inner_join(base_final |> filter(Faixa_etaria == "Total"),
             by = c("Ano", "Codigo_local", "Sexo"))
chk("soma das 17 faixas <= Total (óbitos)", all(fx$ob_fx <= fx$Obitos))
chk("soma das 17 faixas = Total (população)", isTRUE(all.equal(fx$pop_fx, fx$Populacao)))
chk("taxa recalculada = taxa salva",
    isTRUE(all.equal(base_final$Taxa, base_final$Obitos / base_final$Populacao * 1e5)))
chk("há combinações com Obitos = 0 (grade completa)", any(base_final$Obitos == 0))

cat("\n== Diferença entre Total e soma das categorias (ignorados), Brasil 2000–2024 ==\n")
br <- base_final |> filter(Codigo_local == 0)
dif <- tibble(
  `Total de óbitos (Brasil)`         = sum(br$Obitos[br$Sexo == "Total" & br$Faixa_etaria == "Total"]),
  `Masc. + Fem. (faixa Total)`       = sum(br$Obitos[br$Sexo != "Total" & br$Faixa_etaria == "Total"]),
  `Soma das 17 faixas (sexo Total)`  = sum(br$Obitos[br$Sexo == "Total" & br$Faixa_etaria != "Total"]),
  `Óbitos sem UF (só no Brasil)`     = sum(reg_cmp$br - reg_cmp$uf),
  `RJ: óbitos sem município`         = sum(rj_cmp$rj_ob - rj_cmp$mun_ob)
)
print(t(dif))

# ---- 7. Exportação -----------------------------------------------------------
write_parquet(base_final, ARQ_SAIDA)
dir.create(dirname(ARQ_DASH), showWarnings = FALSE, recursive = TRUE)
file.copy(ARQ_SAIDA, ARQ_DASH, overwrite = TRUE)

conf <- read_parquet(ARQ_SAIDA)
cat("\nArquivo:", ARQ_SAIDA, "—", nrow(conf), "linhas ×", ncol(conf), "colunas\n")
str(conf)
cat("\nTotal de óbitos por", CAUSA, "no Brasil, 2000–2024:",
    format(dif$`Total de óbitos (Brasil)`, big.mark = ".", decimal.mark = ","), "\n")
