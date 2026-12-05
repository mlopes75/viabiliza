# Viabiliza

### Simulador e Gerador de Estudos de Viabilidade Económica e Financeira

[![Flutter](https://img.shields.io/badge/Flutter-Web-blue?logo=flutter)](https://flutter.dev) [![Dart](https://img.shields.io/badge/Dart-Language-0175C2?logo=dart)](https://dart.dev) ![License: MIT](https://img.shields.io/badge/License-MIT-green.svg) [![Web App](https://img.shields.io/badge/Demo-Online-success)](https://github.io) ![Open Source](https://img.shields.io/badge/Open%20Source-Yes-brightgreen)

**Transforme ideias de negócio em projetos estruturados, quantificados e analisados financeiramente.**

O **Viabiliza** é uma aplicação web open source, desenvolvida em Flutter, destinada à elaboração, simulação e comparação de Estudos de Viabilidade Económica e Financeira.

A ferramenta permite construir cenários de investimento, projetar receitas e despesas, calcular indicadores financeiros, avaliar necessidades de financiamento e gerar relatórios executivos em PDF.

Foi concebida para empreendedores, investidores, consultores, estudantes, gestores, técnicos de planeamento e todos os que necessitam de avaliar a viabilidade económica de um projeto.

\<details\> \<summary\>\<strong\>🌐 Aceder à aplicação\</strong\>\</summary\>

<details>
<summary><strong>🌐 Aceder à aplicação</strong></summary>

**[ABRIR VIABILIZA — ONLINE](https://mlopes75.github.io/viabiliza/)**

Aplicação web disponível através do GitHub Pages.

</details>

---

# 🇵🇹 Português

## 1\. Visão Geral

O Viabiliza disponibiliza um ambiente integrado para simulação financeira e análise de investimentos em diferentes setores económicos.

A aplicação organiza o estudo em quatro grandes áreas:

- **Comércio:** compra e venda de produtos, gestão de stocks, margens comerciais e custos operacionais.
- **Serviços:** prestação de serviços, capacidade operacional, produtividade e faturação.
- **Indústria e Transformação:** produção, matérias-primas, custos industriais, capacidade instalada e eficiência.
- **Agronegócio:** produção agrícola, sazonalidade, períodos de carência, calendário de colheitas e ciclos produtivos.

Cada modelo setorial permite estruturar as principais premissas económicas e financeiras do projeto.

## 2\. Funcionalidades Principais

### 2.1. Modelos Setoriais

Templates preparados para quatro setores:

| Setor | Principais características |
| --- | --- |
| Comércio | Produtos, quantidades, preços, margens e stocks |
| Serviços | Serviços, faturação, capacidade e custos |
| Indústria | Produção, transformação e custos industriais |
| Agronegócio | Sazonalidade, carência e ciclos de colheita |

Os modelos permitem adaptar os parâmetros às características de cada atividade.

### 2.2. Motor de Cálculo Financeiro

O Viabiliza integra um conjunto de indicadores utilizados na avaliação de projetos de investimento.

| Indicador | Descrição |
| --- | --- |
| VPL / VAL | Valor Presente Líquido / Valor Atual Líquido |
| TIR | Taxa Interna de Rentabilidade |
| ROI | Retorno sobre o Investimento |
| Payback Simples | Prazo de recuperação do investimento sem desconto |
| Payback Descontado | Prazo de recuperação considerando o valor temporal do dinheiro |
| EBITDA | Resultado antes de juros, impostos, depreciações e amortizações |
| Ponto de Equilíbrio Contábil | Volume necessário para cobrir os custos contabilísticos considerados |
| Ponto de Equilíbrio Financeiro | Volume necessário para cobrir os desembolsos financeiros considerados |
| Ponto de Equilíbrio Económico | Volume necessário para cobrir custos e retorno económico pretendido |
| Markup | Formação do preço de venda |
| NCG | Necessidade de Capital de Giro |
| CAC | Custo de Aquisição de Clientes |
| LTV | Valor do Ciclo de Vida do Cliente |

Os indicadores são calculados a partir dos dados e das premissas introduzidas pelo utilizador.

### 2.3. Projeções Financeiras

A aplicação permite estruturar:

- Investimento inicial.
- Receitas previstas.
- Custos fixos e variáveis.
- Despesas operacionais.
- Margens de contribuição.
- Fluxos de caixa projetados.
- Necessidades de capital de giro.
- Capital próprio disponível.
- Défice ou reserva de capital.
- Impostos sobre os resultados.
- Necessidades de financiamento.

### 2.4. Financiamento e Amortização

Inclui funcionalidades para simular operações de financiamento:

- Capital financiado.
- Taxas de juro.
- Prazo de financiamento.
- Períodos de carência, quando aplicáveis.
- Prestação periódica.
- Amortização do capital.
- Juros.
- Saldo devedor.

A amortização utiliza a **Tabela Price**, permitindo visualizar a evolução das prestações e do saldo da dívida.

### 2.5. Mix Multiproduto e Multisserviço

Permite trabalhar com diferentes produtos ou serviços num mesmo projeto.

Possibilita analisar:

- Composição do portefólio.
- Ponderação das vendas.
- Preços individuais.
- Custos associados.
- Margens de contribuição.
- Impacto do mix na rentabilidade global.

### 2.6. Comparador de Estudos — Cenário A vs. Cenário B

Uma funcionalidade destinada à análise de alternativas de investimento.

Permite comparar dois estudos ou duas escalas de operação, apresentando:

- Investimento inicial.
- Receitas.
- Custos.
- Resultados operacionais.
- Indicadores financeiros.
- Fluxos de caixa acumulados.
- Diferenças entre cenários.

Inclui representação gráfica sobreposta dos fluxos de caixa acumulados e tabela comparativa.

### 2.7. Análise de Sensibilidade

Permite estudar diferentes condições de desempenho de um projeto através de três cenários:

| Cenário | Objetivo |
| --- | --- |
| Pessimista | Avaliar condições desfavoráveis |
| Realista | Representar as premissas consideradas mais prováveis |
| Otimista | Avaliar condições favoráveis |

Esta funcionalidade ajuda a compreender como alterações nas premissas podem afetar os resultados económicos e financeiros.

### 2.8. Assistente de Pesquisa com Inteligência Artificial

O Viabiliza disponibiliza duas modalidades de apoio à construção de estudos.

**Modo automático**

Integração opcional com APIs de:

- Google Gemini.
- OpenAI GPT.

O utilizador pode configurar a sua própria chave de API localmente, quando suportado pela aplicação.

**Modo manual gratuito**

Permite:

1. Copiar um guião estruturado.
2. Utilizar o guião num assistente de IA à escolha.
3. Solicitar a elaboração de um estudo.
4. Copiar o resultado em JSON.
5. Importar os dados para o Viabiliza.

A utilização da IA constitui um apoio à pesquisa e à estruturação de premissas, não substituindo a validação dos dados.

### 2.9. Exportação e Importação JSON

Cada estudo pode ser guardado num ficheiro `.json`.

Funcionalidades:

- Exportação de estudos.
- Importação de estudos existentes.
- Criação de cópias de segurança.
- Transferência de estudos entre dispositivos.
- Continuação de trabalhos anteriormente realizados.

O formato JSON facilita a portabilidade dos dados.

### 2.10. Relatórios PDF

Geração de documentos para apresentação e análise dos projetos.

Inclui:

- Relatório Executivo Detalhado.
- Relatório Comparativo.
- Indicadores financeiros.
- Projeções económicas.
- Análise de cenários.
- Recomendações estratégicas.

Os relatórios podem ser utilizados como apoio à apresentação de projetos a parceiros, investidores e instituições financeiras.

### 2.11. Multilinguismo e Multimoeda

O **Viabiliza** foi desenvolvido para utilização em diferentes contextos geográficos, permitindo selecionar independentemente o idioma e a moeda de apresentação dos valores.

#### Idiomas disponíveis

* **Português de Portugal** (`PT`)
* **Português do Brasil** (`BR`)
* **Inglês** (`EN`)
* **Espanhol** (`ES`)

#### 28 moedas disponíveis

| Código | Símbolo | Moeda | Países / Regiões |
| :--- | :---: | :--- | :--- |
| **EUR** | `€` | Euro | Portugal, Espanha e Europa |
| **BRL** | `R$` | Real brasileiro | Brasil |
| **USD** | `$` | Dólar americano | EUA, Equador, Panamá e Timor-Leste |
| **GBP** | `£` | Libra esterlina | Reino Unido |
| **AOA** | `Kz` | Kwanza | Angola |
| **MZN** | `MT` | Metical | Moçambique |
| **CVE** | `Esc` | Escudo cabo-verdiano | Cabo Verde |
| **STN** | `Db` | Dobra | São Tomé e Príncipe |
| **XOF** | `CFA` | Franco CFA | Guiné-Bissau |
| **CAD** | `CA$` | Dólar canadiano | Canadá |
| **AUD** | `A$` | Dólar australiano | Austrália |
| **NZD** | `NZ$` | Dólar neozelandês | Nova Zelândia |
| **CHF** | `CHF` | Franco suíço | Suíça |
| **ZAR** | `R` | Rand sul-africano | África do Sul |
| **NGN** | `₦` | Naira | Nigéria |
| **INR** | `₹` | Rupia indiana | Índia |
| **SGD** | `S$` | Dólar de Singapura | Singapura |
| **MXN** | `MX$` | Peso mexicano | México |
| **COP** | `COL$` | Peso colombiano | Colômbia |
| **ARS** | `AR$` | Peso argentino | Argentina |
| **CLP** | `CLP$` | Peso chileno | Chile |
| **PEN** | `S/` | Sol peruano | Peru |
| **UYU** | `$U` | Peso uruguaio | Uruguai |
| **PYG** | `₲` | Guarani | Paraguai |
| **BOB** | `Bs.` | Boliviano | Bolívia |
| **CRC** | `₡` | Colón costarriquenho | Costa Rica |
| **DOP** | `RD$` | Peso dominicano | República Dominicana |
| **GTQ** | `Q` | Quetzal | Guatemala |


A seleção da moeda é independente da seleção do idioma, permitindo combinar livremente os idiomas suportados com qualquer uma das 28 moedas disponíveis.

Nota: a seleção da moeda define a unidade monetária utilizada na apresentação dos valores. Não implica necessariamente conversão cambial automática ou atualização de taxas de câmbio.

### 2.12. Guia Didático e Ajuda Contextual

A aplicação disponibiliza orientação para apoiar o utilizador na construção e interpretação dos estudos.

Inclui explicações sobre:

- Pesquisa de mercado.
- Estruturação de investimentos.
- Formação de preços.
- Custos operacionais.
- Indicadores financeiros.
- Interpretação de resultados.
- Análise de riscos.

---

## 3\. Público-Alvo

O Viabiliza pode ser utilizado por:

- Empreendedores e novos empresários.
- Pequenas e médias empresas.
- Consultores empresariais.
- Analistas económicos e financeiros.
- Gestores de projetos.
- Investidores.
- Estudantes universitários.
- Professores e investigadores.
- Técnicos de desenvolvimento económico.
- Organizações de apoio ao empreendedorismo.

## 4\. Como Utilizar

### Passo 1 — Aceder à aplicação

Abrir:

https://mlopes75.github.io/viabiliza/

### Passo 2 — Selecionar o setor

Escolher o modelo correspondente à atividade:

- Comércio.
- Serviços.
- Indústria e Transformação.
- Agronegócio.

### Passo 3 — Introduzir os dados do projeto

Preencher as principais informações:

- Identificação do projeto.
- Investimento inicial.
- Produtos ou serviços.
- Preços de venda.
- Quantidades previstas.
- Custos e despesas.
- Estrutura de financiamento.
- Premissas operacionais.

### Passo 4 — Analisar os resultados

Consultar os indicadores calculados pela aplicação, incluindo VPL, TIR, ROI, Payback, EBITDA e pontos de equilíbrio.

### Passo 5 — Comparar cenários

Quando necessário, criar cenários alternativos e avaliar as diferenças de desempenho.

### Passo 6 — Guardar e exportar

Guardar uma cópia em JSON e gerar os relatórios PDF disponíveis.

---

## 5\. Tecnologias Utilizadas

| Tecnologia | Finalidade |
| --- | --- |
| Flutter | Desenvolvimento da aplicação |
| Dart | Linguagem de programação |
| Flutter Web | Execução no navegador |
| GitHub | Repositório e controlo de versões |
| GitHub Pages | Publicação da aplicação web |
| Google Gemini API | Integração opcional com IA |
| OpenAI API | Integração opcional com IA |
| JSON | Portabilidade e armazenamento de estudos |
| PDF | Exportação de relatórios |

## 6\. Estrutura do Repositório

Estrutura principal disponibilizada:

text

```text
viabiliza/
│
├── docs/
│   └── Aplicação Web compilada
│
├── README.md
│
└── LICENSE
```

A pasta `docs/` contém a versão web compilada utilizada na publicação através do GitHub Pages.

## 7\. Executar Localmente

Para executar ou desenvolver a aplicação a partir do código-fonte Flutter, é necessário ter o Flutter SDK instalado.

### Pré-requisitos

- Flutter SDK.
- Dart SDK (incluído no Flutter).
- Git.
- Navegador compatível com Flutter Web.

### Clonar o repositório

bash

```bash
git clone https://github.com/mlopes75/viabiliza.git
```

bash

```bash
cd viabiliza
```

### Instalar dependências

bash

```bash
flutter pub get
```

### Executar a versão Web

bash

```bash
flutter run -d chrome
```

### Gerar a versão de produção

bash

```bash
flutter build web
```

**Nota:** a estrutura pública apresentada neste repositório inclui a pasta `docs/` com a aplicação compilada. Para executar os comandos de desenvolvimento, é necessário que o código-fonte Flutter e o respetivo `pubspec.yaml` estejam disponíveis.

## 8\. Publicação no GitHub Pages

A aplicação web pode ser publicada utilizando o GitHub Pages.

Procedimento geral:

1. Gerar a versão Web de produção.
2. Preparar os ficheiros compilados para publicação.
3. Colocar os ficheiros na pasta configurada para publicação.
4. Configurar o GitHub Pages para utilizar a pasta `docs/` da branch principal.
5. Guardar as configurações.
6. Aceder ao endereço público da aplicação.

**online:**

https://mlopes75.github.io/viabiliza/

## 9\. Segurança e Privacidade

O Viabiliza foi concebido para permitir a utilização e gestão de estudos financeiros pelo próprio utilizador.

Recomendações:

- Não introduzir informações pessoais desnecessárias.
- Não partilhar ficheiros JSON sem verificar o seu conteúdo.
- Proteger as chaves de API utilizadas nas integrações de IA.
- Evitar disponibilizar chaves privadas em código público.
- Validar a segurança de qualquer integração externa.
- Manter cópias de segurança dos estudos importantes.

As chaves de API não devem ser consideradas seguras apenas por serem guardadas localmente numa aplicação web. Aplicações executadas no navegador não oferecem armazenamento secreto equivalente a um servidor protegido.

A utilização de APIs externas pode estar sujeita às condições, limites e custos definidos pelos respetivos fornecedores.

## 10\. Limitações e Considerações

O Viabiliza é uma ferramenta de simulação e apoio à análise.

A qualidade dos resultados depende de fatores como:

- Precisão das estimativas de vendas.
- Fiabilidade dos custos introduzidos.
- Taxas de juro consideradas.
- Horizonte temporal.
- Taxas de desconto.
- Regime fiscal aplicável.
- Condições do mercado.
- Riscos operacionais e comerciais.

Os resultados não substituem estudos de mercado, auditorias, avaliações especializadas ou análises profissionais.

---

## 11\. Contribuições

O Viabiliza é um projeto aberto à comunidade.

São bem-vindas contribuições que permitam melhorar a aplicação, ampliar as suas funcionalidades e aumentar a sua utilidade.

Possíveis áreas de contribuição:

- Correção de erros.
- Melhoria da interface.
- Novos modelos setoriais.
- Novos indicadores financeiros.
- Melhorias nos cálculos.
- Traduções.
- Documentação.
- Acessibilidade.
- Testes.
- Novas funcionalidades.

### Como contribuir

1. Fazer um Fork do repositório.
2. Criar uma branch para a alteração.
3. Implementar a melhoria.
4. Testar as alterações.
5. Submeter um Pull Request com a descrição da contribuição.

Repositório:

https://github.com/mlopes75/viabiliza

---

## 12\. Licença

Este projeto é distribuído sob a licença **MIT**.

A licença permite utilizar, copiar, modificar, distribuir e integrar o software noutros projetos, respeitando as condições previstas no ficheiro `LICENSE`.

Consulte:

LICENSE

---

## 13\. Isenção de Responsabilidade

As projeções, indicadores financeiros, cálculos, simulações e relatórios produzidos pelo Viabiliza têm caráter exclusivamente informativo, educativo e de apoio à tomada de decisão.

Os resultados dependem integralmente da qualidade, consistência e precisão das premissas introduzidas pelo utilizador.

O Viabiliza não constitui:

- Aconselhamento financeiro.
- Aconselhamento contabilístico.
- Aconselhamento fiscal.
- Aconselhamento jurídico.
- Recomendação de investimento.
- Garantia de rentabilidade ou sucesso empresarial.

Antes de realizar investimentos, contrair financiamentos ou assumir compromissos financeiros, recomenda-se a validação das premissas e dos resultados com profissionais devidamente habilitados, nomeadamente contabilistas certificados e consultores financeiros.

O autor não garante a exatidão dos resultados para todas as situações e não se responsabiliza por perdas, prejuízos ou decisões tomadas exclusivamente com base nas simulações realizadas na aplicação.

---

## 14\. Acesso ao Projeto

\<details\> \<summary\>\<strong\>Links oficiais\</strong\>\</summary\>

- **Aplicação Web:** https://mlopes75.github.io/viabiliza/
- **Repositório GitHub:** https://github.com/mlopes75/viabiliza
- **Documentação:** README.md
- **Licença:** MIT

\</details\>

**Viabiliza — Da ideia ao investimento, com método, números e visão estratégica.**

---

# 🇬🇧 English

## Overview

**Viabiliza** is an open-source Flutter web application designed to build, simulate and compare Economic and Financial Feasibility Studies across multiple business sectors.

It provides entrepreneurs, consultants, investors, students and business managers with an integrated environment for financial projections, investment analysis and decision support.

**Online:** https://mlopes75.github.io/viabiliza/

### Main Features

- **Four business sectors:** Retail, Services, Manufacturing and Agribusiness.
- **Financial indicators:** NPV, IRR, ROI, Simple and Discounted Payback, Break-Even Points, EBITDA, Working Capital, Markup, CAC and LTV.
- **Financial projections:** Revenue, costs, operating expenses, cash flow and investment requirements.
- **Financing:** Loan simulation and Price amortization schedule.
- **Multiple products and services:** Weighted sales mix and contribution margin analysis.
- **Scenario comparison:** Side-by-side Scenario A vs. Scenario B analysis.
- **Sensitivity analysis:** Pessimistic, Realistic and Optimistic scenarios.
- **AI assistance:** Optional Google Gemini and OpenAI integrations, plus a free manual prompt workflow.
- **JSON backup:** Import and export of feasibility studies.
- **PDF reports:** Executive and comparative reports.
- **Internationalization:** Portuguese (Portugal and Brazil), English and Spanish.
- **Multiple currencies:** Euro, Brazilian Real, Angolan Kwanza, Mozambican Metical, Dollar/Peso and Pound Sterling.
- **Educational guidance:** Contextual explanations and practical financial guidance.


### Multilingual & Multi-Currency Support

**Viabiliza** was built for use across different geographic contexts, allowing you to independently select the interface language and the currency used to display values.

#### Available languages

* **European Portuguese** (`PT`)
* **Brazilian Portuguese** (`BR`)
* **English** (`EN`)
* **Spanish** (`ES`)

#### 28 available currencies

| Code | Symbol | Currency | Countries / Regions |
| :--- | :---: | :--- | :--- |
| **EUR** | `€` | Euro | Portugal, Spain, and Europe |
| **BRL** | `R$` | Brazilian Real | Brazil |
| **USD** | `$` | US Dollar | USA, Ecuador, Panama, and Timor-Leste |
| **GBP** | `£` | British Pound | United Kingdom |
| **AOA** | `Kz` | Angolan Kwanza | Angola |
| **MZN** | `MT` | Mozambican Metical | Mozambique |
| **CVE** | `Esc` | Cape Verdean Escudo | Cape Verde |
| **STN** | `Db` | São Tomé Dobra | São Tomé and Príncipe |
| **XOF** | `CFA` | West African CFA Franc | Guinea-Bissau |
| **CAD** | `CA$` | Canadian Dollar | Canada |
| **AUD** | `A$` | Australian Dollar | Australia |
| **NZD** | `NZ$` | New Zealand Dollar | New Zealand |
| **CHF** | `CHF` | Swiss Franc | Switzerland |
| **ZAR** | `R` | South African Rand | South Africa |
| **NGN** | `₦` | Nigerian Naira | Nigeria |
| **INR** | `₹` | Indian Rupee | India |
| **SGD** | `S$` | Singapore Dollar | Singapore |
| **MXN** | `MX$` | Mexican Peso | Mexico |
| **COP** | `COL$` | Colombian Peso | Colombia |
| **ARS** | `AR$` | Argentine Peso | Argentina |
| **CLP** | `CLP$` | Chilean Peso | Chile |
| **PEN** | `S/` | Peruvian Sol | Peru |
| **UYU** | `$U` | Uruguayan Peso | Uruguay |
| **PYG** | `₲` | Paraguayan Guaraní | Paraguay |
| **BOB** | `Bs.` | Bolivian Boliviano | Bolivia |
| **CRC** | `₡` | Costa Rican Colón | Costa Rica |
| **DOP** | `RD$` | Dominican Peso | Dominican Republic |
| **GTQ** | `Q` | Guatemalan Quetzal | Guatemala |

Currency selection is independent of language selection, allowing you to freely combine any supported language with any of the 28 available currencies.

> **Note:** Selecting a currency defines the monetary unit used to display values. It does not automatically convert amounts or fetch live exchange rates.


### Technology Stack

- Flutter.
- Dart.
- Flutter Web.
- GitHub Pages.
- Google Gemini API (optional).
- OpenAI API (optional).
- JSON.
- PDF.

### Running Locally

Requirements:

- Flutter SDK.
- Dart SDK.
- Git.
- Compatible web browser.

bash

```bash
git clone https://github.com/mlopes75/viabiliza.git
cd viabiliza
flutter pub get
flutter run -d chrome
```

To build the production web version:

bash

```bash
flutter build web
```

Development commands require the Flutter source code and `pubspec.yaml`.

### Repository Structure

text

```text
viabiliza/
├── docs/
│   └── Compiled Web Application
├── README.md
└── LICENSE
```

### Contributions

Contributions are welcome\!

You can contribute through bug reports, feature requests, financial calculation improvements, translations, documentation and code submissions.

Please use GitHub Forks and Pull Requests.

### License

Released under the MIT License. See the LICENSE file.

### Disclaimer

All projections, financial indicators and reports are provided for informational, educational and simulation purposes only.

Results depend on the assumptions and information supplied by users. They do not constitute financial, accounting, tax or legal advice, nor investment recommendations or guarantees of profitability.

Users should independently validate assumptions and results with qualified professionals before making investment or financing decisions.

**Viabiliza — Turning business ideas into structured financial decisions.**

---

# 🇪🇸 Español

## Descripción General

**Viabiliza** es una aplicación web de código abierto desarrollada con Flutter para elaborar, simular y comparar Estudios de Viabilidad Económica y Financiera en diferentes sectores empresariales.

Ofrece un entorno integrado para realizar proyecciones financieras, evaluar inversiones, analizar escenarios y generar informes ejecutivos.

**Demostración online:** https://mlopes75.github.io/viabiliza/

### Funcionalidades Principales

- **Cuatro sectores económicos:** Comercio, Servicios, Industria y Agroindustria.
- **Indicadores financieros:** VAN, TIR, ROI, Payback Simple y Descontado, Puntos de Equilibrio, EBITDA, Capital de Trabajo, Markup, CAC y LTV.
- **Proyecciones financieras:** Ingresos, costes, gastos operativos y flujos de caja.
- **Financiación:** Simulación de préstamos y amortización mediante Tabla Price.
- **Multiproducto y multiservicio:** Análisis de combinaciones de productos y servicios.
- **Comparación de escenarios:** Análisis A vs. B.
- **Análisis de sensibilidad:** Escenarios Pesimista, Realista y Optimista.
- **Asistente de IA:** Integración opcional con Google Gemini y OpenAI, además de un modo manual gratuito.
- **Copias de seguridad JSON:** Importación y exportación de estudios.
- **Informes PDF:** Informes ejecutivos y comparativos.
- **Multilingüe:** Portugués de Portugal, Portugués de Brasil, Inglés y Español.
- **Multimoneda:** Euro, Real brasileño, Kwanza, Metical, Dólar/Peso y Libra.
- **Guía didáctica:** Explicaciones contextuales e interpretación de indicadores.

### Multilingüismo y Multimoneda

**Viabiliza** ha sido desarrollado para su uso en diferentes contextos geográficos, permitiendo seleccionar de forma independiente el idioma de la interfaz y la moneda de presentación de los valores.

#### Idiomas disponibles

* **Portugués de Portugal** (`PT`)
* **Portugués de Brasil** (`BR`)
* **Inglés** (`EN`)
* **Español** (`ES`)

#### 28 monedas disponibles

| Código | Símbolo | Moneda | Países / Regiones |
| :--- | :---: | :--- | :--- |
| **EUR** | `€` | Euro | Portugal, España y Europa |
| **BRL** | `R$` | Real brasileño | Brasil |
| **USD** | `$` | Dólar estadounidense | EE. UU., Ecuador, Panamá y Timor Oriental |
| **GBP** | `£` | Libra esterlina | Reino Unido |
| **AOA** | `Kz` | Kwanza | Angola |
| **MZN** | `MT` | Metical | Mozambique |
| **CVE** | `Esc` | Escudo caboverdiano | Cabo Verde |
| **STN** | `Db` | Dobra | Santo Tomé y Príncipe |
| **XOF** | `CFA` | Franco CFA | Guinea-Bisáu |
| **CAD** | `CA$` | Dólar canadiense | Canadá |
| **AUD** | `A$` | Dólar australiano | Australia |
| **NZD** | `NZ$` | Dólar neozelandés | Nueva Zelanda |
| **CHF** | `CHF` | Franco suizo | Suiza |
| **ZAR** | `R` | Rand sudafricano | Sudáfrica |
| **NGN** | `₦` | Naira | Nigeria |
| **INR** | `₹` | Rupia india | India |
| **SGD** | `S$` | Dólar de Singapur | Singapur |
| **MXN** | `MX$` | Peso mexicano | México |
| **COP** | `COL$` | Peso colombiano | Colombia |
| **ARS** | `AR$` | Peso argentino | Argentina |
| **CLP** | `CLP$` | Peso chileno | Chile |
| **PEN** | `S/` | Sol peruano | Perú |
| **UYU** | `$U` | Peso uruguayo | Uruguay |
| **PYG** | `₲` | Guaraní | Paraguay |
| **BOB** | `Bs.` | Boliviano | Bolivia |
| **CRC** | `₡` | Colón costarricense | Costa Rica |
| **DOP** | `RD$` | Peso dominicano | República Dominicana |
| **GTQ** | `Q` | Quetzal | Guatemala |

La selección de la moneda es independiente de la selección del idioma, lo que permite combinar libremente cualquiera de los idiomas admitidos con cualquiera de las 28 monedas disponibles.

> **Nota:** La selección de la moneda define la unidad monetaria utilizada para mostrar los valores. No implica conversión cambiaria automática ni actualización de tipos de cambio en tiempo real.



### Tecnologías

- Flutter.
- Dart.
- Flutter Web.
- GitHub Pages.
- Google Gemini API (opcional).
- OpenAI API (opcional).
- JSON.
- PDF.

### Ejecución Local

Requisitos:

- Flutter SDK.
- Dart SDK.
- Git.
- Navegador compatible.

bash

```bash
git clone https://github.com/mlopes75/viabiliza.git
cd viabiliza
flutter pub get
flutter run -d chrome
```

Para generar la versión web de producción:

bash

```bash
flutter build web
```

Los comandos de desarrollo requieren el código fuente Flutter y el archivo `pubspec.yaml`.

### Estructura del Repositorio

text

```text
viabiliza/
├── docs/
│   └── Aplicación Web compilada
├── README.md
└── LICENSE
```

### Contribuciones

Las contribuciones son bienvenidas.

Se aceptan mejoras de funcionalidades, correcciones de errores, nuevos indicadores financieros, traducciones, documentación y propuestas de desarrollo.

### Licencia

Distribuido bajo la licencia MIT. Consulte el archivo LICENSE.

### Aviso Legal

Las proyecciones, indicadores financieros y los informes generados tienen carácter exclusivamente informativo, educativo y de simulación.

Los resultados dependen de las hipótesis y los datos introducidos por el usuario. No constituyen asesoramiento financiero, contable, fiscal o jurídico, ni recomendaciones de inversión o garantías de rentabilidad.

Antes de tomar decisiones de inversión o financiación, se recomienda validar los datos y resultados con profesionales cualificados.

**Viabiliza — De la idea a la inversión, con método, números y visión estratégica.**

---

\<p align="center"\> \<strong\>VIABILIZA\</strong\>\<br\> Estudos de Viabilidade Económica e Financeira\<br\> \<a href="https://mlopes75.github.io/viabiliza/"\> Aceder à Aplicação\</a\> \</p\>

