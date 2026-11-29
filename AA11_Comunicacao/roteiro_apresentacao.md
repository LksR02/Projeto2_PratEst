# Roteiro da apresentação — AA11 (alvo: ~10 minutos)

**Tema:** Mortalidade de ocupantes de automóvel em acidentes de transporte (CID-10 V40–V49), Brasil, 2000–2024
**Formato:** ao vivo, navegando no dashboard (sem slides).
**Números:** todos conferidos em [`cola_numeros.md`](cola_numeros.md) (gerado da base).

> **Antes de começar:** abrir o link do Posit Connect Cloud **5 minutos antes** (o app pode demorar a "acordar"). Plano B: rodar localmente (`quarto serve dashboard/dashboard.qmd`) e ter prints das 3 abas.
> **Confirmar com o professor o tempo exato** — o roteiro foi pensado para 10 min e pode ser encurtado cortando os itens marcados com (opcional).

---

## 0:00–1:00 · Abertura (tela inicial, aba Visão geral)

- "Estudei as mortes de **condutores e passageiros de automóvel** em acidentes de transporte — CID-10 **V40 a V49** — no Brasil, de **2000 a 2024**."
- Fontes: **SIM/DATASUS** (declarações de óbito, causa básica) pelo pacote `microdatasus`; população **MS/DATASUS 2024** pelo `brpop`.
- Indicador: **taxa bruta por 100 mil habitantes**. Base com 51.450 linhas: Brasil, 5 regiões, 27 UFs (por sexo e faixa etária) e 92 municípios do RJ.
- "O dashboard tem três abas: visão geral, comparação nacional e municípios do RJ. Todos os gráficos mostram o valor exato ao passar o mouse."

## 1:00–2:30 · Aba 1 — Visão geral

**Mostrar:** os 6 indicadores do topo e os dois gráficos (o contexto é falado, não está escrito na tela).

- **O que vemos:** 194.249 óbitos em 25 anos; taxa de 3,01 em 2000 e 3,53 em 2024, com pico de 5,14 em 2012. 76,9% dos óbitos são de homens.
- **Por que importa:** no mundo, o trânsito é a principal causa de morte entre 5 e 29 anos (OMS). Fatores conhecidos: velocidade, álcool, não uso de cinto/cadeirinha, celular, vias e veículos inseguros.
- **Grupos vulneráveis:** homens, adultos jovens e, cada vez mais, idosos.
- Passar o mouse no gráfico **"Óbitos e taxa por 100 mil"** em 2012 (barras = óbitos, linha = taxa): "a curva sobe até 2012 e depois cai."
- Passar o mouse na **pirâmide**: mostra óbitos e % de cada faixa dentro do sexo.

## 2:30–6:00 · Aba 2 — Brasil, regiões e UFs

1. **Série temporal** (filtros padrão: Total, todas as idades)
   - O que vemos: Brasil sobe de 3,01 para 5,14 (2012), cai até 3,23 em 2020 e volta a subir até 3,53.
   - O que pode significar: a queda após 2012 **coincide** com a Nova Lei Seca (2012) e a Década de Ação da ONU — **não prova efeito** da política. A alta recente merece atenção.
   - Sul e Centro-Oeste ficam sempre acima; Norte sempre abaixo. **O formato da curva é parecido em todas as regiões** (pico entre 2011 e 2014).
2. **Ranking das UFs** (ano de referência 2024)
   - Paraná (7,54), Mato Grosso (7,19) e Tocantins (7,10) no topo (passar o mouse mostra óbitos e população); Amazonas, Amapá e Acre no fim, com poucos óbitos.
   - O Rio de Janeiro é a 24ª de 27 (1,02).
3. **Mapa de calor UF × ano** (rápido)
   - "Dá para ver de uma vez as UFs do Sul e do Centro-Oeste mais escuras durante todo o período."
4. **Sexo** → **filtro ao vivo:** deixar "Brasil".
   - A taxa masculina é **3,5 vezes** a feminina no período (6,22 × 1,78).
5. **Idade** → **filtro ao vivo:** mudar "Ano de referência" para **2000** e depois para **2024**.
   - Em 2000 o destaque eram os jovens; em 2024 a maior taxa é a dos **75 a 79 anos (5,02)**. A taxa de 75–79 subiu de 3,02 para 5,02, enquanto a de 20–24 ficou estável (4,47 → 4,24).
   - Hipótese: envelhecimento dos motoristas e maior fragilidade dos idosos ao trauma (lembrar que a taxa é bruta).
6. (opcional) **Faixa etária → "15 a 29 anos"** na série para mostrar o filtro de grupos etários (taxa recalculada como soma/soma).

## 6:00–8:30 · Aba 3 — Municípios do RJ

1. **Mapa:** mover o slider para **2000 → 2005 → 2012 → 2024** (ou apertar **▶ Animar**). Passar o mouse num município mostra taxa, óbitos e população.
   - O que vemos: as cores mais fortes ficam no **Norte e Noroeste Fluminense**; a Região Metropolitana fica clara.
   - Estado do RJ: 1,24 (2000) → pico de 3,74 (2005) → 1,02 (2024), sempre abaixo do Brasil.
2. **Série temporal:** já vem com Rio de Janeiro, Campos dos Goytacazes e Itaperuna.
   - A capital caiu de 3,46 (2005) para 0,62 (2024). Campos tem 6,89 no período, com 826 óbitos, então a taxa não é efeito de população pequena.
3. **Gráfico "10 maiores taxas no ano" (2024):** São José de Ubá lidera com **1 óbito** em 7.315 habitantes (13,7). O número entre parênteses é o de óbitos; barras claras = menos de 3 óbitos.
   - **Cautela:** 40 dos 92 municípios não tiveram nenhum óbito em 2024. Taxa alta em município pequeno pode ser 1 óbito.
   - **Filtro ao vivo:** marcar **"Taxa trienal"** para mostrar que a série e o mapa ficam mais estáveis.

## 8:30–10:00 · Fechamento (voltar à aba 2, Série temporal)

**3 achados**
1. A taxa nacional teve pico em **2012 (5,14)**, caiu cerca de 31% até 2024 e mostra **leve alta desde 2020**.
2. Desigualdade forte: **Sul e Centro-Oeste** com taxas de 2 a 3 vezes as do Norte; **homens 3,5×** mais que mulheres.
3. O risco está **envelhecendo**: em 2024 a maior taxa é a dos 75–79 anos. No RJ as taxas são baixas e se concentram no interior norte/noroeste.

**1 limitação:** taxas **brutas** (não padronizadas por idade) e possível má classificação do tipo de vítima (óbitos de trânsito codificados como V89, "veículo não especificado", ficam fora da análise).

**1 implicação:** priorizar fiscalização de velocidade e álcool nas rodovias do Sul/Centro-Oeste e do interior do RJ, e incluir os **idosos** nas ações de segurança viária. Os dados descritivos indicam **onde** agir, não provam **o que** funciona.

---

### Lembretes de linguagem (evitar causalidade)
- ✅ "coincide com", "pode estar associado a", "uma hipótese é"
- ❌ "a Lei Seca causou a queda", "os idosos dirigem pior"

### Filtros a clicar (resumo)
| Aba | Filtro | Valor |
|---|---|---|
| 2 | Ano de referência | 2000 → 2024 (painel Idade; tem ▶ Animar) |
| 2 | Faixa etária (opcional) | 15 a 29 anos |
| 3 | Ano do mapa | 2000 → 2005 → 2012 → 2024 |
| 3 | Taxa trienal | marcar e desmarcar |
| todas | Mouse sobre o gráfico | mostra o valor exato |
