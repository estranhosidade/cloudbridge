# Revisão de DADOS_BRUTOS_002.tsv

**Resultado:** 100.000 registros, divididos em 20 arquivos de 5.000 registros cada. Todos os arquivos usam o cabeçalho de 20 colunas definido no pedido. O arquivo original em `main` não foi alterado.

## Arquivos

- [DADOS_BRUTOS_002_REVISADO_PARTE_01.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_01.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_02.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_02.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_03.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_03.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_04.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_04.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_05.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_05.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_06.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_06.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_07.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_07.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_08.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_08.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_09.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_09.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_10.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_10.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_11.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_11.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_12.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_12.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_13.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_13.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_14.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_14.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_15.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_15.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_16.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_16.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_17.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_17.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_18.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_18.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_19.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_19.tsv)
- [DADOS_BRUTOS_002_REVISADO_PARTE_20.tsv](./DADOS_BRUTOS_002_REVISADO_PARTE_20.tsv)

## Recompor um único TSV (WSL/Linux)

Baixe os 20 arquivos para a mesma pasta e execute:

```bash
cp DADOS_BRUTOS_002_REVISADO_PARTE_01.tsv DADOS_BRUTOS_002_REVISADO.tsv
for i in $(seq -w 2 20); do
  tail -n +2 "DADOS_BRUTOS_002_REVISADO_PARTE_${i}.tsv" >> DADOS_BRUTOS_002_REVISADO.tsv
done
```

## Limitações da revisão

- A fonte era um TSV sem cabeçalho, com 10 campos por registro. A coluna 3 (descrição) estava vazia em todos os 100.000 registros.
- A revisão foi realizada por triagem dos títulos e metadados disponíveis; os 100.000 vídeos não foram reproduzidos/inspecionados. A classificação deve ser entendida como triagem inicial, não como autenticação visual.
- O upload_date do YouTube não foi tratado como data de transmissão televisiva.
- Dias e períodos históricos ficaram em branco porque não havia documentação confiável para preenchê-los. Não foram inventados.
- Campos de destino sem fonte equivalente (playlist, is_original_entry e weight) ficaram vazios. O marcador técnico original `video` foi omitido por não possuir coluna correspondente no novo cabeçalho.
- A emissora ficou UNKNOWN quando não havia indicação confiável em título ou quando a afiliada não correspondia exatamente aos valores canônicos.
- Pontuações 1–4 são acompanhadas de nota de incerteza. As pontuações avaliam a decisão KEEP/REMOVE, não a precisão dos metadados.

## Estatísticas desta triagem

- KEEP: 13.513
- REMOVE: 86.487
- confidence 3: 46.056
- confidence 6: 4.238
- confidence 7: 48.918
- confidence 8: 788

**Atenção:** como os vídeos não foram inspecionados e não havia descrições, faça revisão humana adicional dos registros com confiança baixa e de qualquer classificação cuja autenticidade dependa de evidência visual/sonora.
