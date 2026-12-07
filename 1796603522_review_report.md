# Revisão preliminar da lista de programas de TV dos anos 1990

Arquivo-fonte: `1796603522.tsv` (branch `main`), SHA `7b682da17531c02fbc79a353fa1f7959a104b7ae`.

## Resultado da triagem por metadados

- Registros de entrada: 2631
- Mantidos na lista filtrada: 1966
- Encaminhados para revisão manual: 292
- Excluídos com motivo: 373

A lista filtrada contém apenas o estado `keep`. O arquivo de auditoria preserva os registros dos três estados, a ordem original, os metadados do YouTube, a decisão e o motivo de exclusão/revisão.

## Limitações importantes

- A versão da TSV lida tem 12 colunas sem cabeçalho. Não existe coluna `review_note` (coluna 20) nesta fonte. Assim, `review_note` e `review_note_original` ficam vazios para não fingir que observações originais foram recuperadas. As anotações desta análise foram colocadas em `analysis_note`.
- A classificação usa títulos, descrições, URLs e metadados do YouTube. Não foi possível assistir integralmente aos 2.631 vídeos; registros ambíguos foram direcionados para `review`, não forçados para manter/excluir.
- A lista contém principalmente resultados relacionados a MTV Brasil, Xou da Xuxa e Programa Hebe. Não encontrei um conjunto de vídeos da TV Cultura nem títulos identificáveis de tokusatsu como Shurato nesta versão.
- As categorias infantis foram atribuídas apenas a atrações claramente infantojuvenis (por exemplo, Xou da Xuxa e Xuxa Park). Planeta Xuxa, Xuxa (1993), Hebe e programas musicais/de variedades não foram automaticamente marcados como infantis.
- O campo `tv90_channel` usa o número de sintonia da TV 90 em São Paulo: Cultura 2, SBT 4, Globo 5, Record 7, Manchete 9, Band 13 e MTV 32. Esse código é o canal de referência da interface, não uma afirmação de que a frequência era idêntica em todas as cidades.
- `dia` e `horarios` só são preenchidos quando foi possível apoiar a programação em fonte histórica. Horários exatos não fazem parte do schema de exemplo; por isso, `horarios` usa os períodos `MANHA`, `TARDE`, `NOITE` e `MADRUGADA`, e fica como `[]` quando não confirmado.
- As datas de upload foram copiadas da fonte para `upload_date_raw`; `upload_date`/ `upload_date_iso` representam a data de publicação no YouTube, não a data da transmissão original.

## Fontes históricas utilizadas

- TV 90 / numeração dos canais em São Paulo: https://fofoka.com.br/internet/tv-90-nogy-sai-do-ar-por-que-site-anos-90/
- Xou da Xuxa, periodicidade e horários: https://memoriaglobo.globo.com/google/amp/entretenimento/infantojuvenil/xou-da-xuxa/noticia/xou-da-xuxa.ghtml
- Xuxa Park e mudanças de horário: https://memoriaglobo.globo.com/entretenimento/infantojuvenil/xuxa-park/noticia/xuxa-park.ghtml
- Xuxa (1993), domingo às 14h: https://memoriaglobo.globo.com/entretenimento/infantojuvenil/xuxa/noticia/xuxa.ghtml
- Xuxa Hits, domingo às 13h30 em 1995 e posterior migração para Xuxa Park: https://memoriaglobo.globo.com/entretenimento/infantojuvenil/xuxa-hits/noticia/xuxa-hits.ghtml
- Planeta Xuxa e a mudança de sábado para domingo: https://memoriaglobo.globo.com/entretenimento/infantojuvenil/planeta-xuxa/noticia/planeta-xuxa.ghtml
- Hebe, grade de segunda-feira em agosto de 1997: https://www1.folha.uol.com.br/fsp/1997/8/02/ilustrada/13.html
- MTV Brasil, horários de 1999 (Disk MTV e Top 2000): https://www.udesc.br/arquivos/faed/id_cpmenu/8524/TESE_CARLOS_EDUARDO_17097503290524_8524.pdf
- Yo! MTV, dias/horários de 1990–1998: https://teses.usp.br/teses/disponiveis/8/8132/tde-09092020-190245/publico/2019_PaulaCostaNunesDeCarvalho_VCorr.pdf
- MTV Brasil, descrição do Lado B à meia-noite e Top 20 Brasil aos sábados: https://vejasp.abril.com.br/coluna/memoria/mtvbrasil/
- Hebe às 22h30 em uma grade do SBT de julho de 1995 (fonte secundária): https://televisao-brasileira.fandom.com/pt-br/wiki/Lista_de_Programa%C3%A7%C3%A3o_das_Emissoras_do_SBT

## Campos acrescentados

O arquivo usa o formato normalizado do exemplo: `id`, `title`, `duration`, `duration_string`, `upload_date`, `upload_date_iso`, `tv90_channel`, `dia`, `horarios`, `kids`, `show_name` e `review_note`. Também preserva uploader, URLs, descrição e demais metadados originais, adicionando `filter_status`, `exclude_reason`, `confidence`, `content_type`, `analysis_note` e `source_urls`.
