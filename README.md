# Projeto II — Prática Estatística II (UFF, 2026.2)

**Mortalidade de ocupantes de automóvel em acidentes de transporte (CID-10 V40–V49) no Brasil, 2000–2024**

Estudante: **Lucas Rodrigo de Moura Aragão** · Professor: Guilherme Augusto Veloso

| Atividade | Entrega | Arquivos |
|---|---|---|
| **AA9** — Base de dados | `projeto_II.parquet` | [`script_AA09.R`](script_AA09.R), [`R/funcoes_sim.R`](R/funcoes_sim.R), [`projeto_II.parquet`](projeto_II.parquet) |
| **AA10** — Dashboard Quarto (3 abas, Shiny) | link publicado | [`dashboard/dashboard.qmd`](dashboard/dashboard.qmd) + dados e malha do RJ + `manifest.json` |
| **AA11** — Apresentação oral | ao vivo | [`AA11_Comunicacao/`](AA11_Comunicacao/): roteiro, perguntas prováveis, cola de números |

## A base (AA9)

- **Óbitos:** SIM/DATASUS (`microdatasus::fetch_datasus`, `SIM-DO`, `uf = "all"`, 2000–2024), causa básica com `str_sub(CAUSABAS, 1, 3) %in% V40:V49`, processada com `process_sim()`.
- **População:** `brpop::mun_sex_pop(source = "datasus2024")`; linhas "Total" descartadas; código do município cortado para 6 dígitos.
- **Níveis:** Brasil (0), 5 regiões (1–5), 27 UFs (2 dígitos) × 3 sexos × 17 faixas + Total; 92 municípios do RJ (6 dígitos) × 3 sexos × faixa Total.
- **Ignorados:** sexo/idade ignorados contam só nas categorias Total; município ignorado (ex.: `330000`) conta só na UF/região/Brasil.
- **Colunas:** `Ano, Codigo_local, Nome_local, Sexo, Faixa_etaria, Obitos, Populacao, Taxa` (as 8 colunas listadas no enunciado — o texto diz "sete", mas lista oito, incluindo a Taxa).
- **Resultado:** 51.450 linhas; 194.249 óbitos; 57 com sexo ignorado, 306 com idade ignorada, 67 residentes do RJ sem município. As **20 verificações** do script (`stopifnot`) passam.

## Como reproduzir

Requisitos: R ≥ 4.3, Quarto ≥ 1.4 e os pacotes:

```r
install.packages(c("dplyr","tidyr","stringr","arrow","brpop","geobr","sf","plotly",
                   "shiny","scales","rmarkdown","knitr","tzdb"))
install.packages("microdatasus", repos = c("https://rfsaldanha.r-universe.dev", "https://cloud.r-project.org"))
```

```bash
Rscript script_AA09.R          # baixa o SIM (cache em cache/), monta e valida a base
Rscript R/cola_numeros.R       # gera AA11_Comunicacao/cola_numeros.md
quarto serve dashboard/dashboard.qmd   # roda o dashboard localmente
```

O download nacional é feito ano a ano e salvo em `cache/sim_<ano>.rds` (já filtrado). Para baixar em paralelo: `Rscript R/funcoes_sim.R 2000 2001 2002 ...` em vários terminais.

## Publicação do dashboard (Posit Connect Cloud)

Como o dashboard usa `server: shiny`, ele **não roda no GitHub Pages** (hospedagem estática). Para publicar:

1. Entrar em <https://connect.posit.cloud> com a conta do GitHub.
2. **Publish → Shiny / Quarto** → escolher este repositório, branch `main`.
3. Arquivo principal: **`dashboard/dashboard.qmd`** (o `dashboard/manifest.json` já lista os pacotes e a versão do R).
4. Publicar, abrir o link, testar os filtros e colar o link no Google Classroom.

## Estrutura

```
├── script_AA09.R              # AA9: construção e validação da base
├── R/funcoes_sim.R            # download do SIM por ano, com cache
├── R/cola_numeros.R           # números-chave para a apresentação
├── projeto_II.parquet         # base final (entrega da AA9)
├── dashboard/
│   ├── dashboard.qmd          # AA10: dashboard Quarto + Shiny (gráficos plotly)
│   ├── fgv.scss               # tema visual com a paleta da FGV
│   ├── projeto_II.parquet     # cópia da base usada pelo app
│   ├── rj_municipios.rds      # malha do RJ (geobr 2020), código com 6 dígitos
│   └── manifest.json          # dependências para o Posit Connect Cloud
└── AA11_Comunicacao/
    ├── roteiro_apresentacao.md
    ├── perguntas_provaveis.md
    └── cola_numeros.md
```

## Limitações

Taxas **brutas** (não padronizadas por idade); possível sub-registro e óbitos de trânsito codificados como veículo não especificado (V89) ou intenção indeterminada ficam fora de V40–V49; municípios pequenos têm taxas instáveis. As análises são descritivas e ecológicas: não estabelecem causalidade.
