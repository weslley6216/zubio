# Zubio — Guia para Claude Code

## O que é o projeto

SaaS de agendamentos online, multi-tenant e whitelabel, para salões, barbearias e profissionais autônomos (psicólogos etc.). Subdomínio por tenant (`<estabelecimento>.zubio.com.br`). PWA servido pelo próprio Rails.

## Stack

- **Backend**: Ruby 4.0.1, Rails 8.1, PostgreSQL
- **Frontend**: Phlex (componentes Ruby, sem ERB), Hotwire (Turbo + Stimulus), Tailwind v4 (`@theme inline`)
- **Jobs / Cache / Cable**: Solid Queue + Solid Cache + Solid Cable — padrão Rails 8, **sem Redis**
- **Tenancy**: row-level (`tenant_id` em toda tabela de negócio), banco único, `acts_as_tenant`
- **Testes**: RSpec + FactoryBot, SimpleCov 100% desde o primeiro commit
- **Deploy**: Render (app, git push → build automático) + Supabase (Postgres, session pooler) — ver [[Deploy]] no vault. Kamal foi descartado para este ambiente e removido do repo ([[ADR-011 Deploy em Northflank com Postgres no Supabase]]; migração de Northflank para Render em [[ADR-012 Deploy migra de Northflank para Render]]) — se a rota VPS voltar, o histórico do git tem os arquivos.

Decisões completas e o porquê de cada uma: ADRs em `01-Arquitetura/ADR/` do vault Obsidian (ver Documentação completa).

## Comandos essenciais

Ambiente via Docker Compose (`docker-compose.yml` + `Dockerfile.dev`), serviços `app` + `db` (Postgres 16, sem Redis). Copiar `.env.example` para `.env` antes do primeiro uso.

```bash
docker compose up                                    # sobe app (bin/dev: Puma + Tailwind watch) + db
docker compose run --rm app bin/rails console
docker compose run --rm app bin/rails db:create db:migrate
docker compose run --rm app bundle exec rspec spec/models/user_spec.rb   # specs de um arquivo; sai 0 se passar
docker compose run --rm -e RAILS_ENV=test -e COVERAGE_GATE=1 app bin/rails parallel:spec   # suíte completa em paralelo, exige 100%
docker compose run --rm app bundle exec rubocop
docker compose run --rm app bundle install            # após alterar o Gemfile
```

O mínimo de 100% de cobertura só é exigido com `COVERAGE_GATE=1` (ligado no CI), para que rodar um arquivo isolado não falhe por cobertura. A suíte completa roda uma vez por entrega, localmente, no `/deliver` (em background, enquanto os gates de leitura acontecem). O `/execute` roda só os specs da tarefa e não dá push. A branch só sobe depois da suíte local verde, e o CI reconfirma o mesmo SHA: o `/deliver` só faz merge com o run do SHA atual verde e nenhum run vermelho da branch sem causa reproduzida. Bancos paralelos (`zubio_test2..N`): `RAILS_ENV=test bin/rails parallel:create parallel:load_schema`, uma vez e depois de cada migration.

`config/database.yml` lê `POSTGRES_HOST`/`POSTGRES_USER`/`POSTGRES_PASSWORD` do `.env` (default local: `localhost`/`postgres`/`postgres`, coerente com o app rodando fora do compose se preciso). CI usa o mesmo `database.yml` com um serviço `postgres:16-alpine` e essas variáveis.

## Arquitetura em uma linha

`Controller → Model → DB`, sem camada de service — ver [[ADR-006 MVC sem camada de service]]. Views Phlex renderizam o que o model/controller já preparou.

## Regras críticas

- **Sem camada de orquestração**: a arquitetura é **domain model rico com value objects sob o model dono** — invariante no model que a possui, escrita multi-tabela como método de classe transacional na raiz do agregado (`Tenant.provision_owner!`), cálculo sem persistência em PORO namespaced (`Branding::ColorScale`). Os três gatilhos para revisitar — (1) um método de model precisa orquestrar 2+ models fora das próprias associações, (2) a mesma lógica se repete em 2+ controllers, (3) aprendizado deliberado, que dispara **uma vez** em `TSK-CLI02-03` — estão em [[ADR-006 MVC sem camada de service]].
- **Query object e form object não são camada nova** e não acionam gatilho: são PORO e `ActiveModel::Model`, sem gem e sem orquestração.
- **Colisão de nome a vigiar**: o domínio tem um substantivo de negócio "serviço" (o que o estabelecimento oferece — corte, sessão) sem relação com "service object". `app/models/service.rb` é válido; `app/services/` não deve existir.
- **Toda tabela de negócio tem `tenant_id`, todo model correspondente declara `acts_as_tenant`.** Nenhuma query em model com `tenant_id` pode rodar sem o escopo do tenant atual. Todo background job recebe `tenant_id` explícito e reabre o escopo dentro do `perform` — nunca herda do momento de enfileiramento. Toda chave de cache é prefixada por tenant.
- **Resolução de tenant é sempre pelo host da requisição**, nunca por parâmetro vindo do usuário.
- **Todo valor de estilo do whitelabel vindo do banco passa por allowlist antes de virar CSS custom property** — ver [[ADR-017 Tema em três papéis]], que mantém essa invariante da [[ADR-004 Whitelabel por CSS custom properties]].
- **`users` (autenticação) é separado de `professionals` (agenda)** — `professionals.user_id` é nullable. Agendamento referencia `professional_id`, nunca `user_id`. Ver [[ADR-002 Separação Usuário x Profissional]].
- **Autenticação dupla**: `User` com senha (Admin/Owner/Professional) e `Client` sem senha, com conta Google opcional, sessões desacopladas — não confundir os dois sistemas no mesmo código. Ver [[ADR-008 Autenticação dupla User e Client]] e [[ADR-016 Cliente entra com o Google, conta opcional]].
- **Controllers namespaced por persona desde o primeiro commit**: `app/controllers/{admin,owner,professional,client}/`, cada namespace com seu próprio `BaseController`. Ver [[ADR-007 Controllers namespaced por persona]].
- **Phlex, não ERB**: views são arquivos `.rb`.
- **Cobertura 100%**: SimpleCov bloqueia se cair. Toda linha nova precisa de spec.

Checklist completo (13 princípios, o que analisar em cada revisão): [[Checklist de Revisão]].

## Convenções de código

- **Sem comentários em `.rb`.** Sem exceção por "é o não óbvio": se um trecho precisa de justificativa, ela vai para o vault (`decisions/` da task, ou o ADR que fixou a regra), não para o arquivo. Código explica o quê pelo nome; o porquê é documentação, e documentação tem lugar próprio neste projeto. Vale para specs também.
- **Sem variáveis de bloco de uma letra**: usar o nome do domínio (`|appointment|`, `|professional|`).
- **Idiomas**: código, commits e símbolos Ruby em inglês; comunicação humana (docs, ADRs) em pt-BR.
- **Documentação é atemporal**: docs do vault descrevem estado e decisão, nunca a sessão em que a coisa aconteceu. Nada de "hoje", "atualmente", "nesta sessão", "confirmado ao vivo em <data>" — afirmar o fato, não narrar o experimento. Data só onde ela é a informação (frontmatter de ADR, `merged:` em `decisions/`). Exceção: `decisions/` e cards em `done` são histórico e ficam no passado. Ver [[Convenções]] § Escrita.

## Convenções de specs (RSpec)

- **Sem `let!`**: usar `let` + referência explícita, ou `create` dentro do `it`.
- **AAA com linha vazia** entre Arrange/Act/Assert quando as três fases estão no `it`, uma fase de cada (assert → act → assert vira dois exemplos). Nunca comentários no spec.
- **Sem `def` em arquivo de spec**: o teste é a documentação da funcionalidade e se lê sem saltar para helper. Arrange literal dentro do `it`, leitura da página inline; vocabulário compartilhado (login, matcher) em `spec/support/`, sem `expect` dentro. System spec arranja pelo banco o estado que vive no servidor e só age pela tela; estado que só existe no cliente (rascunho do onboarding em `localStorage`) é arranjado pela tela.
- **Sem `expect_any_instance_of`/`allow_any_instance_of`**: mockar classe/instância específica.
- **Teste só-negativo exige par positivo discriminante** — exceção: isolamento entre tenants (`not_to include` de dado de outro tenant sempre tem par: "inclui o do próprio tenant").
- **Todo spec de model/controller que toca dado escopado por tenant precisa de um caso de isolamento entre tenants.**

Detalhamento e *shape* de spec por camada: skill `arch-spec`.

## Fluxo de trabalho e git

- **`/discovery NN` → `/plan NN` → `/execute NN` → `/deliver`** — skills locais deste repo (`.claude/skills/`, não versionadas, exceto `arch-*`). Gates de qualidade do `/deliver` substituem revisão de PR: um único OK humano, depois `git merge --no-ff` na main + push.
- **Commits**: em inglês, Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`, `chore:`, `docs:`), **sem `Co-authored-by`**.
- Artefatos do fluxo no vault Obsidian (`~/Obsidian/Zubio/`), nunca em `docs/` deste repo.
- **O protótipo vence.** Todo elemento desenhado é entrega; onde o código divergir do protótipo, o código é corrigido. Exceção: quando o desenho esbarra em segurança, contraste mínimo de leitura ou limite técnico, mostrar o caso ao usuário e, com o OK dele, ajustar o protótipo na mesma tarefa. As divergências listadas em [[Design System]] § Divergências valem até o usuário revê-las.
- **Design**: o protótipo é desenhado no artifact "Design system do Zubio" do Claude. A skill pessoal `/design` (`.claude/skills/design/`) faz `pull` (páginas + cards do `project/outbox/tasks/` → vault, numerados no épico) no começo do `/discovery` e `push` (páginas + contexto da main, do vault e dos épicos em `project/context/`) no fim do `/deliver`. O vault segue sendo o que o fluxo lê; ver [[Design System]].

## Documentação completa

Vault Obsidian em `~/Obsidian/Zubio/` — decisões de arquitetura e ADRs em `01-Arquitetura/`, checklist de revisão em `01-Arquitetura/Checklist de Revisão.md`, convenções do vault em `00-Meta/Convenções.md`, escopo de release em `90-Releases/`.
