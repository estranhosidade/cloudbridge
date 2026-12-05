# Relatório de filtragem — lista01.tsv

Arquivo de origem: `lista01.tsv` (branch `main`), SHA do blob: `1db34c8add10350d577148e2bba37dd0388bc67b`.

A lista original não foi alterada. Foram criados três arquivos derivados:

- `lista01_90s_filtrada.tsv`: registros com evidência explícita de conteúdo dos anos 1990.
- `lista01_90s_revisao.tsv`: registros ambíguos; inclui uma coluna `review_reason`.
- `lista01_90s_excluidos.tsv`: registros claramente fora do recorte; inclui `filter_reason`.

## Resultado

- Registros originais: 7557
- Mantidos na lista filtrada: 5367
- Encaminhados para revisão: 2099
- Excluídos por não pertencerem ao recorte: 91

## Critérios

1. A data de publicação no YouTube (`upload_date`) não é usada para determinar a época do conteúdo.
2. Uma data de edição/transmissão entre 1990 e 1999 no título é evidência positiva.
3. Datas posteriores a 1999 no título são excluídas quando indicam a própria edição ou gravação.
4. Datas anteriores a 1990, intervalos que cruzam décadas, compilações e registros sem data ficam em revisão quando não é possível concluir a época do vídeo.
5. Notícias e transmissões contemporâneas claramente identificáveis são excluídas mesmo quando usam uma data antiga irrelevante no título.
6. TBTs sem data original explícita ficam em revisão; a data do quadro não é confundida com a data da gravação.
7. O nome do programa, isoladamente, não determina a época de cada episódio.

## Linha Direta

O programa não foi excluído como um todo. A Memória Globo documenta duas fases relevantes para este recorte: 29/03/1990–17/07/1990 e 27/05/1999–06/12/2007 ([Memória Globo](https://memoriaglobo.globo.com/google/amp/jornalismo/jornalismo-e-telejornais/linha-direta/noticia/linha-direta.ghtml)).

Por isso, estes registros foram mantidos:
- `_P4z1MSVotA` — chamada de estreia, 1990
- `LpaRJLSB3Po`, `ZQ7BDyBtOQA`, `qURosGzX43s` — episódios de 1999

Estes registros específicos foram excluídos por terem datas de edição posteriores a 1999:
- `UFkHt3XHR4Y` — 06/04/2000
- `HZTbeIUOGiA` — 20/07/2000
- `e7hJRmWM9Ac` — 23/03/2000
- `SMPUa8PltLQ` — 24/07/2003

Os arquivos TSV derivados preservam os campos e valores originais da lista sempre que possível. Nenhuma linha foi reescrita no arquivo-fonte.
