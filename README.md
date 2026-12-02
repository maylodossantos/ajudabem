# AjudaBem

## Rodar a apresentação em outro PC

Estas instruções usam PowerShell, Docker Desktop com containers Linux, JDK 17 e Flutter com um emulador Android. O projeto inclui o Maven Wrapper. A primeira execução precisa de internet para baixar as dependências. Os mapas usam internet durante a demonstração.

### O que receber de quem preparou a apresentação

| Arquivo | Onde colocar no outro PC | Uso |
| --- | --- | --- |
| `10-base.sql.gz` | `Downloads` do usuário | Base de demonstração preparada em um banco novo com as contas fictícias e os pontos públicos de Cascavel. |
| `stadia_maps_key.local` | `client/assets/maps/` | Chave Stadia Maps para carregar o mapa. O colega também pode usar uma chave própria. |

Transfira esses dois arquivos por um canal privado. O repositório já contém as cargas SQL do mutirão, do Mapa de Focos e da notícia. Use a base fictícia preparada para distribuição. Uma exportação completa do banco de trabalho pode conter cadastros, documentos e dados de autenticação.

### Preparar o banco na primeira execução

1. Clone o repositório e abra um PowerShell em `api`. Se estiver usando a versão do pull request antes do merge, selecione a branch da apresentação.
2. Com o Docker Desktop iniciado, execute o bloco abaixo. Ele importa a base em um volume novo. Se o PC já estava executando o AjudaBem no modo persistente, execute `docker compose down` nessa pasta antes de trocar de modo. Os volumes persistentes são preservados.

```powershell
$base = (Resolve-Path "$env:USERPROFILE\Downloads\10-base.sql.gz").Path
$cargas = (Resolve-Path '.\demo').Path
docker volume create ajudabem-apresentacao-base
docker run --rm --network none `
  --mount "type=bind,source=$base,target=/entrada/base.sql.gz,readonly" `
  --mount "type=bind,source=$cargas,target=/cargas,readonly" `
  --mount "type=volume,source=ajudabem-apresentacao-base,target=/base" `
  postgres:16-alpine sh -ec 'gzip -t /entrada/base.sql.gz; test ! -e /base/10-base.sql.gz; cp /cargas/*.sql /base/; cp /entrada/base.sql.gz /base/.base.tmp; mv /base/.base.tmp /base/10-base.sql.gz'
```

3. Crie o arquivo de texto `api/.env` com as duas linhas abaixo. Se ele já existir, ajuste somente estas opções. O Compose usa os dois arquivos para que o comando de reinício restaure a apresentação.

```dotenv
COMPOSE_PATH_SEPARATOR=;
COMPOSE_FILE=docker-compose.yml;compose.demo.yml
```

### Executar e conferir

Em `api`, inicie o banco e o serviço de e-mail local. Deixe a API Java rodando nesse terminal.

```powershell
docker compose up -d --wait db maildev
.\mvnw.cmd spring-boot:run
```

Em outro terminal, abra a pasta `client` e inicie o emulador Android. Com a chave no local indicado, execute:

```powershell
flutter pub get
flutter devices
flutter run -d emulator-5554
```

Substitua `emulator-5554` pelo identificador listado no seu PC. O emulador Android já usa `10.0.2.2:8080` para acessar a API do computador. A triagem de novas indicações por IA usa o serviço opcional Ollama, descrito no [guia da API](api/README.md#habilitar-a-triagem-por-ia).

- **Início → Novidades** exibe “Mutirão de alimentos abre vagas em Cascavel”.
- **Usuário → Ser voluntário** mostra a distribuição de alimentos com 12 vagas. **ONG → Iniciativas** mostra a mesma ação para a organizadora.
- **ONG → Mapa de focos** abre os bairros de Cascavel com 29 pessoas fictícias. O círculo do Centro reúne seis delas.

### Recomeçar o ensaio

Em `api`, execute:

```powershell
docker compose restart db
docker compose ps db
```

Quando `db` aparecer como `healthy`, reabra ou atualize a tela do app. As candidaturas e alterações feitas durante o ensaio são descartadas. A notícia, o mutirão e os focos voltam ao estado inicial. Depois de reiniciar o computador, inicie a API Java novamente.

Para executar o ambiente de desenvolvimento persistente ou usar um celular físico, consulte o [guia da API](api/README.md) e o [guia do aplicativo](client/README.md).
