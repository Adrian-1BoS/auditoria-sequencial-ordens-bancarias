-- Execução via CLI:
-- LogParser file:extracao_obs.sql -i:FS -o:CSV

SELECT
    Path,
    Name
INTO
    'C:\Comprovacoes\2022\listapasta_2022.csv'
FROM
    'C:\Comprovacoes\2022\20??OB*.*'