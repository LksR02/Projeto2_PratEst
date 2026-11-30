# Roteiro da apresentação — AA11 · Comunicação do Projeto II

**Tema:** mortalidade de ocupantes de automóvel em acidentes de transporte (CID-10 **V40–V49**), Brasil, 2000–2024
**Formato:** ao vivo, navegando no dashboard (sem slides) · **Tempo-alvo: 10 minutos** (o livro não fixa tempo para a AA11; confirmar com o professor)
**Números:** conferidos na base ([`cola_numeros.md`](cola_numeros.md)). Perguntas: [`perguntas_provaveis.md`](perguntas_provaveis.md).

> **Ideia central (repetir no começo e no fim):** *"O risco de morrer como ocupante de automóvel subiu até 2012, caiu e voltou a subir devagar; é muito maior no Sul e no Centro-Oeste, nos homens e, cada vez mais, nos idosos. No RJ, as taxas são baixas e se concentram no interior norte/noroeste."*

---

## Antes de começar (checklist)

- [ ] Abrir o link do **Posit Connect Cloud 5 min antes** (o app pode demorar a "acordar") e deixar na aba **Contextualização**. Navegar **sempre pelo menu** (abrir um link com `#aba` deixa os gráficos em branco).
- [ ] Zoom do navegador em 100% (ou 90% se o projetor for pequeno); fechar outras abas.
- [ ] Testar o hover em um gráfico e o botão **▶ Animar** da aba 3.
- [ ] **Plano B:** prints das 3 abas numa pasta aberta. (Rodar localmente exige R + Quarto.)
- [ ] Relógio/cronômetro visível. Marcos: **3:00** sair da aba 1 · **6:30** sair da aba 2 · **9:00** começar o fechamento.

---

## 0:00 – 1:00 · Abertura — objetivo, causa e estrutura *(critério: clareza)*

> "Bom dia. Meu projeto analisa as mortes de **condutores e passageiros de automóvel** em acidentes de transporte — CID-10 **V40 a V49** — no Brasil, de **2000 a 2024**.
> O objetivo é responder **quando, onde e em quem** esse risco é maior.
> Usei os óbitos do **SIM/DATASUS** e a população do **Ministério da Saúde/DATASUS**, e o indicador é a **taxa bruta por 100 mil habitantes**.
> O dashboard tem três abas: **contextualização**, **comparação entre Brasil, regiões e UFs** e **municípios do Rio de Janeiro**. Em todos os gráficos, passando o mouse aparece o valor exato."

---

## 1:00 – 3:00 · Aba 1 — Contextualização *(clareza + domínio)*

A tela tem, de cima para baixo: **6 indicadores**, **8 caixas de contexto** (os 7 tópicos do enunciado + fontes) e **2 gráficos** (rolar a página).
**Não ler as caixas:** apontar cada uma e dizer **1 frase**, destacando os números da base (caixas azuis):

| Caixa | O que dizer (1 frase cada) |
|---|---|
| O que é + Eventos incluídos | Ocupante de automóvel traumatizado em acidente: colisão com pedestre ou animal, bicicleta, moto, outro carro, caminhão/ônibus, trem, **objeto fixo** e acidente **sem colisão (capotamento)**. |
| Relevância e consequências | Além das mortes, lesões graves (trauma craniano e raquimedular), sequelas, perda de anos produtivos e alta demanda de SAMU, cirurgia e reabilitação no SUS. |
| Fatores associados | **Velocidade** (cada +1% na velocidade média ≈ +4% no risco de sinistro fatal), **álcool**, **não uso do cinto e da cadeirinha**, celular, vias e veículos inseguros, atendimento tardio. |
| Grupos vulneráveis | Homens (**76,9%** dos óbitos, taxa **3,5×**), jovens de **20 a 24 anos** (**12,8%** dos óbitos, a maior parcela entre as faixas de 5 anos), **idosos** (60+: 3,11 → **4,80**, a maior em 2024) e o **Sul** (3,1× o Norte). |
| Prevenção | Cinto em todos os assentos (reduz até **50%** o risco de morte), cadeirinha, gestão de velocidade, tolerância zero ao álcool, vias e veículos seguros, resposta rápida ao trauma. |
| Políticas públicas | **CTB** (1997), **Lei Seca** (2008) e **Nova Lei Seca** (2012), airbag obrigatório (2009), **Programa Vida no Trânsito** (2010), **PNATRANS** (2018) e as Décadas de Ação da ONU (2011–2020 e 2021–2030). |

**Mostrar (indicadores do topo):** **194.249 óbitos** em 25 anos · taxa **3,01 → 3,53** (+17,2%) · pico **5,14 em 2012** · **76,9%** homens.

**Ação:** rolar até os gráficos e passar o mouse no gráfico *Óbitos e taxa* em **2012** → *10.154 óbitos, taxa 5,14*.
> "As barras são óbitos e a linha é a taxa: as duas sobem até 2012, caem até 2020 e voltam a subir."

**Ação:** passar o mouse na **pirâmide** na faixa de 20–24 anos (lado masculino).
> "A pirâmide mostra a concentração nos homens adultos; 81% dos óbitos ocorreram entre 15 e 59 anos, idade economicamente ativa."

---

## 3:00 – 6:30 · Aba 2 — Brasil, regiões e UFs *(uso do dashboard + interpretação)*

> Regra de síntese: **1 achado por gráfico**, sem descrever eixos e cores.

**1. Série temporal** (filtros padrão) — passar o mouse em **2012** e depois em **2024**.
- Brasil: 3,01 → **5,14 (2012)** → 3,23 (2020) → 3,53 (2024).
- **Sul e Centro-Oeste sempre acima; Norte sempre abaixo** (2024: Sul 6,57 × Norte 2,14). Todas as regiões têm o pico entre **2011 e 2014**: o formato é parecido, o nível é diferente.
- Interpretação: a queda após 2012 **coincide** com a Nova Lei Seca e a Década de Ação da ONU, mas também com a crise de 2015–2016 (menos circulação). **Não dá para afirmar efeito causal.** A alta desde 2020 merece atenção.

**2. Ranking das UFs** (ano 2024) — passar o mouse no Paraná.
- **Paraná 7,54**, Mato Grosso 7,19, Tocantins 7,10 no topo; Amazonas 0,54 no fim. O **RJ é o 24º de 27 (1,02)**. A linha tracejada é o Brasil (3,53).
- Hipótese: estados com grandes rodovias e dependência de deslocamento rodoviário, frota crescente.

**3. Mapa de calor UF × ano** — só mostrar (10 s).
- "De uma vez: o Sul e o Centro-Oeste ficam escuros o período todo."

**4. Sexo** (local Brasil) — passar o mouse em 2024.
- Taxa masculina **3,5 vezes** a feminina no período (6,22 × 1,78); em 2024, 5,47 × 1,69 (**3,2 vezes**). O hover mostra a razão M/F de cada ano.
- Hipótese: homens dirigem mais, mais à noite e em rodovias, e se expõem mais a velocidade e álcool.

**5. Idade** — **filtro ao vivo:** "Ano de referência" **2000 → 2024** (ou ▶ Animar).
- Em 2000 a maior taxa era a de **35–39 anos (4,71)**; em 2012, a de **20–24 anos (8,22)**; em **2024, 75–79 anos (5,02)**.
- **Filtro ao vivo:** "Faixa etária" → **60 anos ou mais** na série: o grupo foi de **3,11 (2000) para 4,80 (2024)** e hoje tem a **maior taxa** entre os grupos.
- **Justificativa dos grupos (exigida no enunciado):** 0–14 (crianças, quase sempre passageiras), 15–29 (início da vida de motorista, mais exposição), 30–59 (adultos economicamente ativos), 60+ (maior fragilidade ao trauma). A taxa do grupo é **soma dos óbitos / soma da população**, não média das taxas.
- Interpretação: o risco **está envelhecendo** — mais idosos dirigindo e maior letalidade do trauma nessa idade (hipótese; a taxa é bruta).

---

## 6:30 – 9:00 · Aba 3 — Municípios do RJ *(uso do dashboard + interpretação crítica)*

**1. Mapa** — apertar **▶ Animar** (ou slider em **2000 → 2005 → 2012 → 2024**); passar o mouse em um município do noroeste.
- Cores mais fortes no **Norte e Noroeste Fluminense**; a **Região Metropolitana fica clara**.
- Estado do RJ: 1,24 (2000) → **pico 3,74 (2005)** → **1,02 (2024)**, sempre abaixo do Brasil.

**2. Série temporal** (Rio de Janeiro, Campos dos Goytacazes, Itaperuna)
- A **capital caiu de 3,46 (2005) para 0,62 (2024)**.
- **Campos** tem 6,89 por 100 mil no período, com **826 óbitos**: não é efeito de população pequena.
- Hipótese: municípios do interior dependem mais de rodovias (BR-101, BR-356) para deslocamentos entre cidades; na capital pode haver efeito da Operação Lei Seca (desde 2009), da mudança de modais e da codificação — **nenhuma testada**.

**3. 10 maiores taxas no ano** (2024) — passar o mouse em São José de Ubá.
- **São José de Ubá lidera com 1 óbito** em 7.315 habitantes (13,7). O número entre parênteses é o de óbitos; barras claras = menos de 3 óbitos.
- **Cautela (exigida no enunciado):** **40 dos 92 municípios** não tiveram nenhum óbito em 2024. Taxa alta em município pequeno pode ser 1 óbito.
- **Filtro ao vivo:** marcar **Taxa trienal** → "o mapa e a série ficam mais estáveis; a taxa anual continua sendo o indicador principal". Desmarcar.

---

## 9:00 – 10:00 · Fechamento *(síntese + interpretação crítica)*

Voltar à aba 2, **Série temporal**.

**3 achados**
1. A taxa nacional teve **pico em 2012 (5,14)**, caiu até **3,23 em 2020** e mostra **leve alta desde então** (3,53 em 2024, ainda **31% abaixo do pico**).
2. **Desigualdade forte:** Sul e Centro-Oeste com taxas **2 a 3 vezes** as do Norte; **homens 3,5 vezes** mais que mulheres.
3. **O risco está envelhecendo:** em 2024 a maior taxa é a dos idosos. No RJ, as taxas são baixas e se concentram no **interior norte/noroeste**.

**1 limitação:** taxas **brutas** (sem padronização por idade) e possível má classificação — óbitos codificados como **V89 (veículo não especificado)** ficam fora da análise.

**1 implicação:** priorizar **fiscalização de velocidade e álcool nas rodovias** do Sul, do Centro-Oeste e do interior do RJ, e incluir os **idosos** nas ações de segurança viária.
> "Os dados descritivos mostram **onde e em quem** agir; não provam **o que** funciona. Obrigado."

---

## Onde cada critério da AA11 é atendido

| Critério | Momento |
|---|---|
| Clareza (objetivo, causa, estrutura, resultados) | Abertura + ideia central + fechamento |
| Organização | Ordem fixa: aba 1 → 2 → 3 → fechamento, com marcos de tempo |
| Domínio do conteúdo | Taxa por 100 mil, soma/soma nos grupos, ignorados, cautela com municípios pequenos |
| Capacidade de síntese | 1 achado por gráfico; mapa de calor em 10 s |
| Uso do dashboard | Hover, ano de referência, faixa etária, ▶ Animar, seleção de municípios, taxa trienal |
| Interpretação crítica | Hipóteses + "coincide com", limitação e implicação no fechamento |
| Postura e tempo | Cronômetro; cortes abaixo |

## Se o tempo apertar (cortar nesta ordem)
1. Mapa de calor (aba 2, item 3).
2. Filtro "60 anos ou mais" (manter só a troca de ano no painel Idade).
3. Série de municípios: falar só da capital.

## Linguagem (evitar causalidade)
- ✅ "coincide com", "pode estar associado a", "uma hipótese é", "os dados sugerem"
- ❌ "a Lei Seca causou a queda", "os idosos dirigem pior", "o interior é mais perigoso por causa de…"

## Filtros a clicar (resumo)
| Aba | Ação | Valor |
|---|---|---|
| 1 | Mouse | 2012 no gráfico de óbitos; pirâmide 20–24 |
| 2 | Mouse | Série em 2012 e 2024; Paraná no ranking; 2024 no Sexo |
| 2 | Ano de referência | 2000 → 2024 (painel Idade) |
| 2 | Faixa etária | 60 anos ou mais (série) → voltar para Todas as idades |
| 3 | ▶ Animar / ano do mapa | 2000 → 2005 → 2012 → 2024 |
| 3 | Mouse | São José de Ubá no top 10 |
| 3 | Taxa trienal | marcar e desmarcar |
