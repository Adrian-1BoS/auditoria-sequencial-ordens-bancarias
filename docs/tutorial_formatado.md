# Tutorial - Como Criar e Atualizar a Base de Dados - Auditoria de OBs

> **Nota:** Este documento é a transcrição estruturada do manual operacional elaborado originalmente para a equipe de Jovens Aprendizes e analistas do setor financeiro. Os caminhos de rede internos foram substituídos por diretórios genéricos (`C:\Comprovacoes\...`) por questões de segurança institucional. 

> Voce pode acessar o [manual original em .PDF](Tutorial_original_Basededados.pdf) completo feito na epoca, tambem esta devidamente protegido e com caminhos genericos.

---
## Pré-requisitos
Para executar a extração dos arquivos, é necessário ter instalado o programa **Microsoft Log Parser 2.2** na máquina.
---

## 1. Extração via SQL (`Log Parser 2.2`)
Abra o prompt do **Log Parser 2.2** e utilize o comando SQL abaixo para varrer o diretório do ano desejado e gerar a lista de arquivos em formato `.csv`:

```bash
LogParser "SELECT Path, Name INTO C:\Comprovacoes\2022\listapasta_2022.csv FROM C:\Comprovacoes\2022\20??OB*.*" -i:FS -o:CSV
```

### Anatomia do Comando:
1. `LogParser "SELECT Path, Name INTO` — Sintaxe fixa de extração (não alterar).
2. `C:\Comprovacoes\2022\listapasta_2022.csv FROM` — Caminho de destino onde o arquivo CSV será salvo. Atualize o ano conforme o exercício vigente.
3. `C:\Comprovacoes\2022\` — Diretório de origem onde o programa buscará os comprovantes de Ordens Bancárias. Atualize o ano conforme necessário.
4. `20??OB*.*" -i:FS -o:CSV` — Filtro de nomenclatura dos arquivos (`20??OB*.*`), leitura via sistema de arquivos (`-i:FS`) e saída em CSV (`-o:CSV`). Parâmetro fixo.

---

## 2. Montando a Planilha (`Power Query`)
> **Observação:** Caso a planilha base já esteja criada para anos anteriores, basta duplicar a aba e atualizar a fonte de dados para o CSV do novo ano.

1. No Excel, acesse a guia **Dados** > **Nova Consulta** > **De Arquivo** > **De CSV** e selecione o arquivo `listapasta_2022.csv` gerado na etapa anterior *(o carregamento pode levar alguns instantes)*.
2. No Editor de Consultas (*Power Query*), clique na opção **Usar a Primeira Linha como Cabeçalho** na barra superior.
3. Clique em **Fechar e Carregar** para importar a tabela para a planilha.

---
## 3. Inserindo as Fórmulas de Tratamento
Após carregar as colunas `Path` (Coluna A) e `Name` (Coluna B), crie as seguintes colunas calculadas à direita da tabela:

| Coluna | Cabeçalho | Fórmula | Função na Auditoria |
| :--- | :--- | :--- | :--- |
| **C** | `Nome` | `=ESQUERDA([@Name];12)` | Extrai o identificador principal da OB (12 primeiros caracteres). |
| **D** | `Mês` | `=EXT.TEXTO([@Path];NÚM.CARACT(ESQUERDA([@Path];LOCALIZAR("\";[@Path];21)))+1;6)` | Isola o nome da subpasta mensal a partir do caminho do arquivo. |
| **E** | `Seq` | `=DIREITA([@Nome];6)+0` | Extrai os 6 últimos dígitos e converte em número inteiro (`+0`). |
| **F** | `SeqContinua` | `=SE(E2-E1>1;"Verificar";"Correto")` | Compara a linha atual com a anterior para detectar saltos na numeração. |
| **G** | `DF` | `=EXT.TEXTO([@Name];NÚM.CARACT(ESQUERDA([@Name];LOCALIZAR("DF";[@Name])))+2;30)` | Extrai o número do Documento Fiscal vinculado ao arquivo. |
---

## 4. Configurando a Formatação Condicional
Para destacar visualmente as quebras de sequência, acesse **Página Inicial** > **Formatação Condicional** > **Gerenciar Regras** > **Nova Regra** e crie três regras:

1. **Destaque de Conformidade (Coluna `SeqContinua`):**
   * Tipo: *Formatar apenas células que contenham*
   * Regra: `Valor da Célula` `é igual a` `="Correto"`
   * Formatação: Preenchimento **Verde** | Aplica-se a: `=$F:$F`
2. **Destaque de Pendência (Coluna `SeqContinua`):**
   * Tipo: *Formatar apenas células que contenham*
   * Regra: `Valor da Célula` `é igual a` `="Verificar"`
   * Formatação: Preenchimento **Vermelho** | Aplica-se a: `=$F:$F` 
3. **Destaque no Identificador da OB (Coluna `Nome`):** 
   * Tipo: *Usar uma fórmula para determinar quais células devem ser formatadas* 
   * Fórmula: `=$F1="Verificar"` *(ajuste a letra da coluna caso `SeqContinua` mude de posição)*
   * Formatação: Fonte/Preenchimento **Vermelho** | Aplica-se a: `=$C:$C`
---

## 5. Correção de Erro ao Atualizar a Base de Dados
Ao adicionar novos arquivos na pasta e atualizar a consulta, as linhas novas podem ser inseridas sem puxar automaticamente as fórmulas das colunas `C` a `G`.

**Como corrigir:**
1. Selecione qualquer célula da tabela e vá em **Dados** > **Propriedades** (ao lado do botão *Atualizar Tudo*).
2. Na janela **Propriedades dos Dados Externos**:
   * Desmarque as opções da coluna esquerda (*Incluir números de linha*).
   * Marque **Preservar classificação/filtro/layout da coluna** e **Preservar formatação de célula**.
   * Marque a opção **Inserir células para novos dados, excluir células não utilizadas**.
3. Clique em **OK**.

---
## 6. Rotina de Atualização Diária/Mensal
Com a planilha já configurada, o fluxo de operação resume-se a dois passos:
1. Executar o comando no **Log Parser 2.2** para sobrescrever o arquivo `listapasta.csv` com os novos PDFs da rede.
2. Abrir a planilha no Excel, ir na guia **Dados** e clicar em **Atualizar Tudo**.
---

## 7. Resumo Gerencial via Tabela Dinâmica
Para consolidar a quantidade de OBs conferidas e pendentes por mês:

1. Acesse **Inserir** > **Tabela Dinâmica** e selecione todo o intervalo de colunas da base de dados (`$A:$H`).
2. Na lista de **Campos da Tabela Dinâmica**, distribua os campos nas seguintes áreas:
   * **Colunas:** `SeqContinua`
   * **Linhas:** `Mês`
   * **Valores:** `Contagem de Nome`
3. No filtro de rótulos de coluna (`SeqContinua`), desmarque as opções `#VALOR!` e `(vazio)` para exibir apenas os totais de **Correto**, **Verificar** e **Total Geral** por mês.