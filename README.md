# Automação do @leglocks_

Publicador independente baseado no workflow de feed do BJJ do commit `7a328bb`. Usa os mesmos dez horários e publica um Reel por execução. O convite de colaboração para `@bjj_creative` é enviado na criação do Reel. O convite precisa ser aceito no perfil convidado para a publicação aparecer nas duas contas.

O Drive recebe o MP4, a capa `.thumb.jpg` e a legenda original `.description` em `Leglocks_fila`. O publicador espera o trio e arquiva o grupo em `Leglocks_postados` após a confirmação da Meta. Uma falha com resultado incerto fica identificada no Drive para evitar publicar o mesmo Reel outra vez. A legenda usa o mesmo formato bilíngue do BJJ quando a tradução está disponível.

## Configuração

Configure os secrets deste repositório no GitHub Actions.

| Secret | Valor |
| --- | --- |
| `IG_USER_ID` | ID profissional do `@leglocks_` no app da Meta |
| `IG_ACCESS_TOKEN` | Token do `@leglocks_` para Instagram Login com permissão de publicação |
| `GDRIVE_SERVICE_ACCOUNT_JSON` | JSON da conta de serviço com acesso de Editor às duas pastas Leglock |
| `GDRIVE_FOLDER_ID` | ID da pasta `Leglocks_fila` |
| `GDRIVE_POSTED_FOLDER_ID` | ID da pasta `Leglocks_postados` |
| `ANTHROPIC_API_KEY` | Chave que gera a legenda bilíngue |

O Agendador de Tarefas do Windows chama `disparar_leglocks.ps1` nos horários UTC do workflow. O PC precisa estar disponível para enviar uma tag por horário ao GitHub. O GitHub Actions usa essa tag para publicar um Reel. O mesmo horário gera sempre a mesma tag, o que evita criar outro disparo ao repetir a tarefa.

A variável de repositório `LEGLOCKS_AUTO_POST` com valor `false` pausa os disparos automáticos. `LEGLOCKS_SCHEDULER=github` seleciona o cron nativo e `LEGLOCKS_SCHEDULER=windows` seleciona o Agendador de Tarefas. Use `verificar` para checar a conta e as pastas e `publicar_um` para publicar um Reel da fila sob demanda.

Este publicador remove da legenda as menções a `@assassinsapparel`, `@leglockassassins` e `@leglock_library`. As hashtags que contêm esses nomes também são removidas, incluindo versões com e sem sublinhados.

Se houver um `ranking_reels_leglock.json` na fila, o publicador prioriza os Reels com mais visualizações registradas e usa as curtidas para os Reels sem contagem de visualizações. Os comentários servem de desempate. Cada chave é um shortcode. Cada valor pode conter `views`, `likes` e `comments`.

## No Gi Culture (`@nogiplanet`)

O workflow `.github/workflows/post_nogi.yml` publica a fila `nogiplanet_fila` no perfil `@nogiplanet` com a mesma lógica do Leglock. Ele não mexe no workflow do Leglock. Os secrets são separados:

| Secret | Valor |
| --- | --- |
| `NOGI_IG_USER_ID` | ID profissional do `@nogiplanet` no app da Meta |
| `NOGI_IG_ACCESS_TOKEN` | Token do `@nogiplanet` com permissão de publicação |
| `NOGI_GDRIVE_SERVICE_ACCOUNT_JSON` | JSON da conta de serviço com acesso de Editor às duas pastas do No Gi |
| `NOGI_GDRIVE_FOLDER_ID` | ID da pasta `nogiplanet_fila` |
| `NOGI_GDRIVE_POSTED_FOLDER_ID` | ID da pasta `nogiplanet_postados` |

`ANTHROPIC_API_KEY` é o mesmo secret do Leglock. A variável `NOGI_AUTO_POST=false` pausa os disparos automáticos. O convite de colaboração vai para `@bjj_creative`, definido em `COLABORADOR_IG` dentro do workflow. Para trocar, edite essa linha; se ficar vazia, o post sai sem convite.
