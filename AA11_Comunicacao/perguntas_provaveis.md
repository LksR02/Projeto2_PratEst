# Perguntas prováveis e respostas curtas — AA11

Números conferidos em [`cola_numeros.md`](cola_numeros.md).

**1. Por que usar taxa e não número de óbitos? Por que por 100 mil?**
Porque a população muda entre locais e anos: São Paulo tem mais óbitos (1.020 em 2024) que o Paraná (892), mas a taxa do Paraná é mais de 3 vezes maior (7,54 × 2,22). "Por 100 mil" é a convenção para eventos raros: dá números legíveis (3,53 em vez de 0,0000353).

**2. Como tratou sexo, idade e município ignorados? Por que a soma das categorias não bate com o Total?**
Os ignorados entram só nas categorias **Total**: 57 óbitos com sexo ignorado e 306 com idade ignorada no período. Por isso Masculino + Feminino (194.192) é menor que o Total (194.249). Município ignorado no RJ (67 óbitos, códigos como 330000) conta no estado, na região e no Brasil, mas em nenhum município.

**3. Por que menores de 1 ano entram em "<5 anos" se `IDADEanos` é NA?**
No SIM a idade de bebês vem em minutos, horas, dias ou meses; o `process_sim()` preenche `IDADEmeses`, `IDADEdias` etc. e deixa `IDADEanos` vazio. Se qualquer uma dessas colunas tem valor, o óbito é de menor de 1 ano (idade 0). Só é idade ignorada quando todas estão vazias.

**4. O que acontece com a taxa em municípios pequenos? Como lidou com isso?**
Ela oscila muito: São José de Ubá tem a maior taxa de 2024 (13,67) com **1 óbito** em 7.315 habitantes, e 40 dos 92 municípios tiveram zero óbitos. Por isso mostrei óbitos e população junto da taxa e ofereci a **taxa trienal** (óbitos de 3 anos / população dos 3 anos) como complemento, sem substituir a anual.

**5. As taxas são padronizadas por idade? Que diferença faria?**
Não, são brutas. Como a taxa cresce nos idosos, UFs mais envelhecidas (Sul, Sudeste) tendem a ter a taxa bruta "inflada" em relação a UFs mais jovens (Norte). A padronização direta (por exemplo, pela população do Brasil em 2010) tornaria a comparação mais justa e pode reduzir parte da diferença Sul × Norte.

**6. Por que filtrar pelos 3 primeiros caracteres da CAUSABAS?**
A causa básica vem com 4 caracteres (ex.: V435 = condutor de automóvel em colisão com outro automóvel, acidente de trânsito). Com os 3 primeiros (`V40`–`V49`), pego todas as subcategorias de uma vez; a igualdade exata perderia quase tudo.

**7. Mudanças na qualidade do registro podem afetar a tendência?**
Sim. Parte dos óbitos de trânsito é codificada como **V89 (veículo não especificado)** ou como intenção indeterminada (Y10–Y34), e fica fora de V40–V49. Se a qualidade da codificação melhorou com o tempo, parte da alta até 2012 pode ser melhor classificação, não mais mortes. Diferenças entre UFs também podem refletir qualidade de registro (ex.: o Distrito Federal cai de 11,7 em 2000 para 2,51 em 2024).

**8. Por que agrupou as faixas etárias desse jeito?**
0–14 (crianças, quase sempre passageiras, risco baixo), 15–29 (início da vida de motorista, maior exposição), 30–59 (adultos economicamente ativos) e 60+ (maior fragilidade ao trauma, taxa em alta). A taxa do grupo é **soma dos óbitos / soma da população**, não a média das taxas.

**9. A queda depois de 2012 prova o efeito da Lei Seca?**
Não. Os dados são descritivos e ecológicos: a queda **coincide** com a Nova Lei Seca (Lei 12.760/2012) e a Década de Ação da ONU, mas também com a crise econômica de 2015–2016 (menos circulação), mudanças na frota e na codificação. Para atribuir efeito seria preciso um desenho causal (série interrompida com grupo controle etc.).

**10. Como a população foi obtida e compatibilizada?**
`brpop::mun_sex_pop(source = "datasus2024")`: população por município, sexo e faixa quinquenal, 2000–2024. Descartei as linhas "Total" do brpop (para não contar em dobro), traduzi sexo/faixa e cortei o código do município de 7 para **6 dígitos** (padrão do SIM). As populações de UF, região e Brasil são **somas** dos municípios, e o script verifica que Brasil = soma das regiões = soma das UFs.

**11. (extra) Por que a taxa caiu tanto no RJ?**
O estado foi de 3,74 (2005) para 1,02 (2024), e a capital de 3,46 para 0,62. Pode estar associado a fiscalização (Operação Lei Seca no RJ desde 2009), à mudança de modais e à codificação. Não testei nenhuma dessas hipóteses.

**12. (extra) Quantas linhas tem a base e como garantiu que está completa?**
51.450 linhas = 33 locais × 25 anos × 3 sexos × 18 faixas + 92 municípios × 25 anos × 3 sexos (só faixa Total). Montei a grade completa com `expand_grid()`, juntei óbitos e população e preenchi com 0 as combinações sem óbito. O script tem 20 verificações com `stopifnot()`.
