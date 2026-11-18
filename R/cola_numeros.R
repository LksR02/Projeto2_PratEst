# =============================================================================
# Gera AA11_Comunicacao/cola_numeros.md a partir de projeto_II.parquet
# (todos os números da apresentação saem daqui — nada digitado à mão)
# Uso: Rscript R/cola_numeros.R
# =============================================================================
suppressPackageStartupMessages({ library(dplyr); library(arrow) })

b  <- read_parquet("projeto_II.parquet")
fn <- function(x, d = 0) format(round(x, d), nsmall = d, big.mark = ".",
                                decimal.mark = ",", trim = TRUE)
tx <- function(df) sum(df$Obitos) / sum(df$Populacao) * 1e5

tt <- b |> filter(Sexo == "Total", Faixa_etaria == "Total")
br <- tt |> filter(Codigo_local == 0) |> arrange(Ano)
t00 <- br$Taxa[br$Ano == 2000]; t24 <- br$Taxa[br$Ano == 2024]
pico <- br[which.max(br$Taxa), ]
pos  <- br |> filter(Ano > pico$Ano); vale <- pos[which.min(pos$Taxa), ]

reg <- tt |> filter(Codigo_local %in% 1:5)
reg24 <- reg |> filter(Ano == 2024) |> arrange(desc(Taxa))
regp  <- reg |> group_by(Nome_local) |> summarise(t = tx(pick(everything()))) |> arrange(desc(t))
uf  <- tt |> filter(Codigo_local > 10, Codigo_local < 100)
uf24 <- uf |> filter(Ano == 2024) |> arrange(desc(Taxa))
ufp  <- uf |> group_by(Nome_local) |> summarise(t = tx(pick(everything()))) |> arrange(desc(t))

sx <- b |> filter(Codigo_local == 0, Faixa_etaria == "Total") |>
  group_by(Sexo) |> summarise(ob = sum(Obitos), t = tx(pick(everything())))
sx24 <- b |> filter(Codigo_local == 0, Faixa_etaria == "Total", Ano == 2024)
fx <- b |> filter(Codigo_local == 0, Sexo == "Total", Faixa_etaria != "Total") |>
  group_by(Faixa_etaria) |>
  summarise(t = tx(pick(everything())), t24 = Taxa[Ano == 2024], t00 = Taxa[Ano == 2000])

rj  <- tt |> filter(Codigo_local == 33) |> arrange(Ano)
mun <- tt |> filter(Codigo_local > 100000)
m24 <- mun |> filter(Ano == 2024) |> arrange(desc(Taxa), desc(Obitos))
m24g <- m24 |> filter(Obitos >= 10) |> arrange(desc(Taxa))
mp  <- mun |> group_by(Nome_local) |> summarise(ob = sum(Obitos), t = tx(pick(everything()))) |> arrange(desc(t))
cap <- mun |> filter(Codigo_local == 330455) |> arrange(Ano)

ign_sexo  <- sum(br$Obitos) - sum(sx$ob[sx$Sexo != "Total"])
ign_idade <- sum(br$Obitos) - sum(b$Obitos[b$Codigo_local == 0 & b$Sexo == "Total" & b$Faixa_etaria != "Total"])
ign_mun   <- sum(rj$Obitos) - sum(mun$Obitos)

L <- c(
"# Cola de números — Ocupantes de automóvel (CID-10 V40–V49), 2000–2024",
"",
"> Gerado automaticamente por `R/cola_numeros.R` a partir de `projeto_II.parquet`. Taxas por 100 mil habitantes (brutas).",
"",
"## Brasil",
"",
"| # | Indicador | Valor |",
"|---|---|---|",
sprintf("| 1 | Total de óbitos 2000–2024 | **%s** |", fn(sum(br$Obitos))),
sprintf("| 2 | Taxa Brasil 2000 → 2024 | **%s → %s** (%s óbitos → %s óbitos) |", fn(t00, 2), fn(t24, 2), fn(br$Obitos[1]), fn(br$Obitos[25])),
sprintf("| 3 | Variação da taxa 2000 → 2024 | **%s%%** |", fn(100 * (t24 / t00 - 1), 1)),
sprintf("| 4 | Pico da taxa | **%s em %d** (%s óbitos) |", fn(pico$Taxa, 2), pico$Ano, fn(pico$Obitos)),
sprintf("| 5 | Menor taxa após o pico | **%s em %d**; queda de %s%% do pico até 2024 |", fn(vale$Taxa, 2), vale$Ano, fn(100 * (1 - t24 / pico$Taxa), 1)),
sprintf("| 6 | %% de óbitos masculinos | **%s%%** |", fn(100 * sx$ob[sx$Sexo == "Masculino"] / sum(br$Obitos), 1)),
sprintf("| 7 | Taxa M × F no período (razão) | **%s × %s (%s vezes)**; em 2024: %s × %s |", fn(sx$t[sx$Sexo == "Masculino"], 2), fn(sx$t[sx$Sexo == "Feminino"], 2),
        fn(sx$t[sx$Sexo == "Masculino"] / sx$t[sx$Sexo == "Feminino"], 1), fn(sx24$Taxa[sx24$Sexo == "Masculino"], 2), fn(sx24$Taxa[sx24$Sexo == "Feminino"], 2)),
sprintf("| 8 | Faixa com maior taxa no período | **%s (%s)** |", fx$Faixa_etaria[which.max(fx$t)], fn(max(fx$t), 2)),
sprintf("| 9 | Faixa com maior taxa em 2024 | **%s (%s)** |", fx$Faixa_etaria[which.max(fx$t24)], fn(max(fx$t24), 2)),
sprintf("| 10 | 20–24 anos: 2000 → 2024 | %s → %s |", fn(fx$t00[fx$Faixa_etaria == "20 a 24 anos"], 2), fn(fx$t24[fx$Faixa_etaria == "20 a 24 anos"], 2)),
sprintf("| 11 | 75–79 anos: 2000 → 2024 | %s → %s |", fn(fx$t00[fx$Faixa_etaria == "75 a 79 anos"], 2), fn(fx$t24[fx$Faixa_etaria == "75 a 79 anos"], 2)),
"",
"## Regiões e UFs",
"",
"| # | Indicador | Valor |",
"|---|---|---|",
sprintf("| 12 | Região com maior / menor taxa em 2024 | **%s (%s)** / **%s (%s)** |", reg24$Nome_local[1], fn(reg24$Taxa[1], 2), reg24$Nome_local[5], fn(reg24$Taxa[5], 2)),
sprintf("| 13 | Região com maior / menor taxa no período | **%s (%s)** / **%s (%s)** |", regp$Nome_local[1], fn(regp$t[1], 2), regp$Nome_local[5], fn(regp$t[5], 2)),
sprintf("| 14 | UF com maior / menor taxa em 2024 | **%s (%s; %s óbitos)** / **%s (%s; %s óbitos)** |", uf24$Nome_local[1], fn(uf24$Taxa[1], 2), uf24$Obitos[1], uf24$Nome_local[27], fn(uf24$Taxa[27], 2), uf24$Obitos[27]),
sprintf("| 15 | UF com maior / menor taxa no período | **%s (%s)** / **%s (%s)** |", ufp$Nome_local[1], fn(ufp$t[1], 2), ufp$Nome_local[27], fn(ufp$t[27], 2)),
sprintf("| 16 | Top 3 UFs em 2024 | %s |", paste0(uf24$Nome_local[1:3], " (", fn(uf24$Taxa[1:3], 2), ")", collapse = ", ")),
"",
"## Rio de Janeiro",
"",
"| # | Indicador | Valor |",
"|---|---|---|",
sprintf("| 17 | Taxa do estado do RJ 2000 → pico → 2024 | %s → **%s (%d)** → **%s** (%d óbitos em 2024) |", fn(rj$Taxa[1], 2), fn(max(rj$Taxa), 2), rj$Ano[which.max(rj$Taxa)], fn(rj$Taxa[25], 2), rj$Obitos[25]),
sprintf("| 18 | Posição do RJ entre as UFs em 2024 | %dª maior taxa de 27 |", which(uf24$Nome_local == "Rio de Janeiro")),
sprintf("| 19 | Capital (Rio de Janeiro) 2000 → pico → 2024 | %s → %s (%d) → %s (%d óbitos) |", fn(cap$Taxa[1], 2), fn(max(cap$Taxa), 2), cap$Ano[which.max(cap$Taxa)], fn(cap$Taxa[25], 2), cap$Obitos[25]),
sprintf("| 20 | Maior taxa municipal em 2024 | %s: %s (%d óbito(s), pop. %s) — instável |", m24$Nome_local[1], fn(m24$Taxa[1], 2), m24$Obitos[1], fn(m24$Populacao[1])),
sprintf("| 21 | Maior taxa em 2024 entre municípios com ≥ 10 óbitos | %s |", if (nrow(m24g)) sprintf("%s: %s (%d óbitos)", m24g$Nome_local[1], fn(m24g$Taxa[1], 2), m24g$Obitos[1]) else "nenhum município com 10+ óbitos"),
sprintf("| 22 | Maiores taxas no período (2000–2024) | %s |", paste0(mp$Nome_local[1:3], " (", fn(mp$t[1:3], 1), "; ", mp$ob[1:3], " óbitos)", collapse = ", ")),
sprintf("| 23 | Campos dos Goytacazes, período | %s por 100 mil; %s óbitos |", fn(mp$t[mp$Nome_local == "Campos dos Goytacazes"], 2), fn(mp$ob[mp$Nome_local == "Campos dos Goytacazes"])),
sprintf("| 24 | Municípios sem óbito em 2024 | %d de 92 |", sum(m24$Obitos == 0)),
"",
"## Qualidade da informação",
"",
"| # | Indicador | Valor |",
"|---|---|---|",
sprintf("| 25 | Óbitos com sexo ignorado (só no Total) | %d |", ign_sexo),
sprintf("| 26 | Óbitos com idade ignorada (só no Total) | %d |", ign_idade),
sprintf("| 27 | Óbitos de residentes do RJ sem município | %d |", ign_mun),
sprintf("| 28 | Linhas da base | %s (33 locais × 25 anos × 3 sexos × 18 faixas + 92 municípios × 25 × 3) |", fn(nrow(b)))
)

dir.create("AA11_Comunicacao", showWarnings = FALSE)
writeLines(L, "AA11_Comunicacao/cola_numeros.md", useBytes = FALSE)
cat(L, sep = "\n")
