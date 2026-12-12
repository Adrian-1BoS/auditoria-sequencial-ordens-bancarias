# Pipeline ETL para Auditoria Sequencial de Ordens Bancarias

Meu primeiro contato pratico com engenharia de dados, SQL e documentação técnica de processos: um pipeline de **Extração, Transformação e Carga - ETL** utilizado para auditar milhares de comprovantes em .PDF de Ordens Bancarias - OB's e identificar quebras de sequência numerica.

<img src="img/planilha_verificar.png">

## Contexto e Colaboração
Este projeto foi desenvolvido durante a minha atuação como **Jovem Aprendiz via CIEE** no setor financeiro da **Amazônia Azul Tecnologias de Defesa S.A. - Amazul**.

Diante do desafio operacional de conferir manualmente milhares de comprovantes de Ordens Bancárias arquivados em rede, atuei junto ao contador responsável pela equipe de aprendizes para buscar uma solução automatizada com um profissional de TI da organização:
* **Arquitetura Base (TI):** Estruturação da consulta SQL via *Microsoft Log Parser 2.2* e do esqueleto inicial de ingestão no Excel.
* **Estruturação e Documentação (Minha Atuação):** Finalização e organização das regras na planilha (fórmulas de extração, formatação condicional e Tabela Dinâmica) e elaboração do manual técnico passo a passo para padronizar e repassar o procedimento à equipe.
---

## O Problema Operacional
O setor financeiro precisava verificar trimestralmente centenas de arquivos PDF distribuídos em diretórios de rede para a auditoria, garantindo que nenhuma Ordem Bancária tivesse sido emitida sem a respectiva comprovação arquivada. A conferência manual era lenta e suscetível a falhas humanas.

### Comparativo: Antes e Depois da Aplicação
| Ano Anterior - Arquivo Físico Predominante | Ano Vigente Pipeline Ativo |
| :---: | :---: |
| <img src="img/tabela_dinamica_ano_anterior.png" width="400"> | <img src="img/tabela_dinamica.png" width="400"> |

* **À esquerda:** Exercício encerrado onde a maioria dos comprovantes era armazenada apenas fisicamente sem a devida digitalização padronizada na rede, resultando em **1.581** arquivos catalogados e **154** quebras de sequência (`Verificar`).
* **À direita:** Exercício em andamento já sob o monitoramento do pipeline ETL, elevando a rastreabilidade para **2.869** arquivos digitalizados e reduzindo as pendências de sequência para apenas **47** registros.

## Arquitetura da Solução
```text
[Sistema de Arquivos (.pdf)] 
       │  (Log Parser 2.2 / SQL -i:FS)
       ▼
[Arquivo Bruto (.csv)] 
       │  (Excel Power Query)
       ▼
[Tratamento & Regras de Sequência] 
       │  (Fórmulas de Texto + Lógica Condicional)
       ▼
[Painel Gerencial (Tabela Dinâmica)]
```

### 1. Extração (`Log Parser 2.2` + SQL)
Consulta em linha de comando tratando o sistema de arquivos do Windows como um banco de dados relacional (`-i:FS`), filtrando o padrão de nomenclatura (`20??OB*.*`) e exportando caminhos e nomes para CSV (`-o:CSV`):

```bash
LogParser "SELECT Path, Name INTO C:\Comprovacoes\2022\listapasta_2022.csv FROM C:\Comprovacoes\2022\20??OB*.*" -i:FS -o:CSV
```

### 2. Carga (`Power Query`)
Ingestão automatizada do arquivo `.csv` no Excel com promoção de cabeçalhos e configuração de propriedades de conexão (*Inserir células para novos dados / Preservar formatação*) para permitir atualizações em lote via **Atualizar Tudo** sem quebrar as fórmulas adjacentes.

### 3. Transformação e Validação de Integridade
Aplicação de funções de manipulação de strings, coerção de tipos e lógica condicional para isolar os metadados de cada arquivo:

| Coluna | Objetivo | Fórmula Aplicada |
| :--- | :--- | :--- |
| **Nome** | Isolar o identificador principal da OB (12 caracteres) | `=ESQUERDA([@Name];12)` |
| **Mês** | Extrair a pasta mensal de origem a partir do `Path` | `=EXT.TEXTO([@Path];NÚM.CARACT(ESQUERDA([@Path];LOCALIZAR("\";[@Path];21)))+1;6)` |
| **Seq** | Converter os últimos 6 dígitos em número inteiro para cálculo | `=DIREITA([@Nome];6)+0` |
| **SeqContinua** | Detectar saltos na numeração entre linhas consecutivas | `=SE(E2-E1>1;"Verificar";"Correto")` |
| **DF** | Extrair o número do Documento Fiscal vinculado (se tiver) | `=EXT.TEXTO([@Name];NÚM.CARACT(ESQUERDA([@Name];LOCALIZAR("DF";[@Name])))+2;30)` |

### 4. Visualização e Alertas
* **Formatação Condicional:** Destaque visual automático aplicado tanto na coluna de status quanto no identificador da OB sempre que a fórmula detecta uma lacuna (`Verificar`).
* **Tabela Dinâmica:** Consolidação mensal contabilizando o volume de documentos conformes e a quantidade exata de pendências a investigar.

---

## Arquivos e Documentação
* **Script SQL:** [`queries/extracao_obs.sql`](queries/extracao_obs.sql)
* **Planilha Modelo:** [`data/BaseDeDados_exemplar.xlsx`](data/BaseDeDados_exemplar.xlsx)
* **Tutorial Formatado para Markdown:** [`docs/tutorial_formatado.md`](docs/tutorial_formatado.md)
* **Manual Original:** [`docs/Tutorial_original_Basededados.pdf`](docs/Tutorial_original_Basededados.pdf)


### Nota
Isso pode ser algo tecnicamente simples, mas teve um impacto positivo no setor em questão. Essa ideia foi de alguem curiosos e com pouco conhecimento, um jovem aprendiz querendo resolver um problema real no setor. E no tutorial original deixei uma menssagem para os aprendizes posteriores. "*Não é preciso seguir o tutorial à risca e sem fazer nenhuma mudança, se a mudança for produtiva aplique-a...*" 