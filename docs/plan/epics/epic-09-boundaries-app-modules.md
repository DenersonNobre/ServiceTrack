# Épico 09: Fronteiras Arquiteturais entre App e Módulos

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC09` |
| **Dependências Diretas** | `EPIC00`, `EPIC06` |
| **Prioridade** | Alta (risco arquitetural transversal) |
| **Responsável (Arquiteto)** | Denerson Nobre |
| **Status Atual** | `Em andamento (UC-09.01-09.04 concluídos em Gate 3; commit/push pendentes por árvore suja mista)` |
| **Referências** | [SPEC](../../architecture/SPEC.md) (`INV-07`) \| [AGENTS](../../../AGENTS.md) \| [ADR-002](../../architecture/adr-002-app-shell-di-route-bindings.md) |

---

## 1. Objetivo de Negócio & Escopo

Restabelecer uma direção de dependência única: `app` compõe módulos; módulos não importam `app`. O resultado reduz acoplamento circular, permite testar módulos sem inicializar a aplicação e mantém a composição explícita pelo Kortex.

- **Incluso**: expor tokens visuais por `ThemeExtension` em `lib/core/ui`; remover imports de `app` dos módulos nas fatias correspondentes; injetar portas de auth e prova de checklist; manter a composição no `AppModule`; adicionar gate estático para `INV-07`.
- **Decisão sobre `AppServices`**: Kortex não exige essa unit. ServiceTrack pode manter a classe como aggregate interno da raiz (`app`), mas UC-09.03 remove `KortexProvider<AppServices>` de `coreProviders`; `AppModule` continua a compor e passar portas para `AuthContext` e factories de rotas, e pode passar `AppServices` diretamente a `AppController` e outros componentes que pertencem a `app`. Módulos recebem portas explícitas, nunca `AppServices`.
- **Não incluso**: alterar regras de negócio, APIs públicas de domínio, persistência, conteúdo de dados, política de auth/biometria, criptografia, rotas externas ou funcionalidades visíveis.

## 2. Matriz de Casos de Uso (Feature Matrix)

| ID | Caso de Uso | Dependências | Gate 2.5 | Status |
| :--- | :--- | :--- | :--- | :--- |
| `UC-09.00` | Formalizar INV-07 e o plano de migração | Nenhuma | `PULADO` (documentação) | `Concluído (documentação publicada)` |
| `UC-09.01` | Expor tokens visuais via ThemeExtension em core/ui | `UC-09.00` | `PULADO` (sem superfície sensível) | `Concluído (Gate 3 aprovado)` |
| `UC-09.02` | Injetar a porta de prova de checklist sem import de app | `UC-09.00` | `PULADO` (sem mudança de dados/PII; reavaliar se o contrato mudar) | `Concluído (Gate 3 aprovado)` |
| `UC-09.03` | Injetar portas de auth sem expor AppServices ao módulo | `UC-09.02` | `INVOKED` (auth/sessão; confirmar que o diff não altera política de segurança) | `Concluído (Gate 3 aprovado; Security Gate 2.5 aprovado condicionalmente)` |
| `UC-09.04` | Consolidar composição e ativar gate INV-07 | `UC-09.01`, `UC-09.02`, `UC-09.03` | `PULADO` (estrutural/estático; sem mudança auth/PII) | `Concluído (Gate 3 re-aprovado após invalidação; suíte/analyze verdes)` |

## 3. DAG de Precedência

```mermaid
graph TD
    U00[UC-09.00: contrato e plano] --> U01[UC-09.01: tokens visuais]
    U00 --> U02[UC-09.02: porta de checklist]
    U02 --> U03[UC-09.03: portas de auth]
    U01 --> U04[UC-09.04: composição e gate]
    U02 --> U04
    U03 --> U04
```

`UC-09.01` pode ocorrer em paralelo com `.02`. `.03` depende de `.02` porque ambos editam `AppModule`; `.04` integra os resultados e depende dos três. A DAG não contém ciclos.

## 4. Definição de Pronto do Épico

- [ ] `INV-07` está implementado por gate automatizado que examina todos os arquivos Dart sob `lib/modules/` e falha para imports de `lib/app/` por URI package ou caminho relativo.
- [ ] A contagem de imports de `lib/app/` sob `lib/modules/` é zero.
- [ ] Os módulos recebem apenas as portas necessárias e não importam `AppServices`, `AppModule`, cores/tema ou adapters de `app`.
- [ ] A raiz da aplicação é o único composition root e não introduz service locator.
- [ ] Os testes relacionados ao comportamento e lifecycle Kortex passam; `flutter analyze --fatal-infos` e `flutter test` passam antes do commit de cada UC.
- [ ] Cada UC tem revisão independente concluída antes de integrar; documentação de planejamento acompanha a implementação.
- [ ] Nenhuma mudança de comportamento em auth, checklist, roteamento, persistência ou visual é introduzida incidentalmente.

---

## 5. Casos de Uso Atômicos

### UC-09.00 — Formalizar INV-07 e o plano de migração

- **Narrativa**: Como mantenedor, quero uma regra verificável para a fronteira `app`/módulos, para impedir regressão de dependências invertidas.
- **Critérios mensuráveis**: `SPEC.md` define INV-07; este épico declara ownership e DAG sem ciclos; `docs/plan/README.md` referencia EPIC09.
- **Gherkin (fixture normativa inline nesta seção)**:

```gherkin
Esquema do Cenário: Contrato de fronteira publicado
  Dado que a regra de dependência é <estado>
  Quando os documentos de arquitetura forem revisados
  Então a rastreabilidade deve ser <resultado>

  Exemplos:
    | estado | resultado |
    | INV-07 descrita na SPEC | requisito explícito |
    | EPIC09 listado no plano | épico navegável |
    | UC-09.01..04 com ownership e dependências | DAG acíclica e executável |
```

- **Gate 2.5**: `PULADO` — esta fatia altera apenas documentação.
- **Ownership**: `docs/architecture/SPEC.md`, `docs/plan/epics/epic-09-boundaries-app-modules.md`, `docs/plan/README.md`.
- **NFR verificável**: as três rotas documentais existem e se referenciam; nenhuma unit de produção é alterada.

### UC-09.01 — Expor tokens visuais via ThemeExtension em core/ui

- **Narrativa**: Como mantenedor de módulos, quero ler os tokens visuais do tema por um contrato em core/ui, para que consumidores de cor não importem a implementação de tema do app.
- **Critérios mensuráveis**: `IAppColors` permanece em `lib/app/theme/app_colors.dart` e só é consumido pela composição de tema; `IServiceTrackPalette` é o contrato neutro em `lib/core/ui`; `ServiceTrackColors` é uma `ThemeExtension` que recebe uma paleta; `IAppTheme` registra a implementação concreta em `ThemeData.extensions`; os consumidores visuais em módulos e `core/ui` leem tokens por `Theme.of(context)`; nenhum módulo importa `lib/app/theme/app_colors.dart` ou referencia `IAppColors`; nomes e valores dos tokens permanecem iguais.
- **Gherkin (fixture normativa inline nesta seção)**:

```gherkin
Esquema do Cenário: Tokens compartilhados não dependem de app
  Dado que o consumidor está em <camada>
  Quando importa tokens de cor
  Então a origem permitida é <origem>

  Exemplos:
    | camada | origem |
    | lib/modules/customers/ui | lib/core/ui ThemeExtension via ThemeData |
    | lib/modules/auth/features | lib/core/ui ThemeExtension via ThemeData |
    | lib/app/theme | IAppColors local, somente composição de tema |
```

- **Gate 2.5**: `PULADO` — alteração de localização de tokens, sem superfície sensível.
- **Ownership**: `lib/app/theme/app_colors.dart`, `lib/app/theme/app_theme.dart`, `lib/core/ui/**`, consumidores visuais e testes dos consumidores em módulos/core/UI, e este épico. `SignaturePadController` recebe `penColor` por parâmetro para não depender de App ou ThemeData.
- **NFR verificável**: em consumidores visuais, contagem de imports de `lib/app/theme/app_colors.dart` e referências a `IAppColors` é `0`; nenhum valor de cor é alterado. Evidência: suíte serial `flutter test --no-pub --concurrency=1 --reporter expanded` passou 354/354 (após UC-09.02); `app_theme_test.dart` passou 4/4. Replay TDD isolado (reconstrução do slice, não cronologia original), worktree detached no baseline `02e6a84646501b45f9be6f78858711e0ad5a6504`: `flutter test test/core/ui/service_track_colors_contract_test.dart --reporter expanded` retornou Red (exit 1), pois o baseline não continha `service_track_colors.dart`, `ServiceTrackColors` ou `IServiceTrackPalette`; após aplicar contrato, export e registro/adaptador de tema na worktree, o mesmo teste com `flutter test --no-pub test/core/ui/service_track_colors_contract_test.dart --reporter expanded` passou 3/3 (exit 0). O replay usa os nomes `AppColors`/`AppTheme` existentes naquele SHA; o slice atual usa `IAppColors`/`IAppTheme`. Analyze foi adiado por steering do PO; Gate 3 está pendente.

### UC-09.02 — Injetar a porta de prova de checklist sem import de app

- **Narrativa**: Como mantenedor de ordens de serviço, quero que o módulo receba a prova de checklist por porta, para não depender de adapters localizados na aplicação.
- **Critérios mensuráveis**: `WorkOrdersRoutes` não importa `lib/app/**`; recebe `IChecklistProofPort` explicitamente; `AppModule` liga a implementação concreta; o contrato e comportamento existente da prova permanecem iguais.
- **Gherkin (fixture normativa inline nesta seção)**:

```gherkin
Esquema do Cenário: Prova de checklist é fornecida pela porta
  Dado que a composição usa <implementacao>
  Quando uma rota de OS cria seu controller
  Então a dependência recebida é <contrato>

  Exemplos:
    | implementacao | contrato |
    | adapter real composto no app | IChecklistProofPort |
    | fake de teste | IChecklistProofPort |
    | implementação ausente | falha explícita de composição |
```

- **Gate 2.5**: `PULADO` enquanto o slice só altera composição da porta, sem mudar coleta, persistência ou conteúdo de evidências/PII; se o diff cruzar essa linha, reabrir Gate 2.5 antes do Coder.
- **Ownership**: `lib/app/adapters/checklist_proof_adapter.dart`; callsite/imports específicos em `lib/app/app_module.dart`; `lib/modules/work_orders/ui/work_orders_routes.dart`; `test/modules/work_orders/ui/work_orders_routes_test.dart`; `test/modules/checklists/ui/checklist_templates_reachable_test.dart`. O adapter pode continuar na raiz, desde que somente `app` o importe.
- **NFR verificável**: exatamente zero imports de `lib/app/**` em `WorkOrdersRoutes`; `fromDatabase` exige `IChecklistProofPort`; criação/disposal do controller mantém o ciclo de vida atual. TDD: antes da implementação, `flutter test --no-pub test/modules/work_orders/ui/work_orders_routes_test.dart --plain-name "fromDatabase rejects calls without the checklist proof port" --reporter expanded` retornou Red (exit 1), com `Expected: throws anything` e `Actual: returned <Instance of 'WorkOrdersRoutes'>`. Após tornar a porta obrigatória e injetar o adapter no AppModule, o teste isolado passou (exit 0; 3/3 no arquivo); os três arquivos `work_orders_routes_test.dart`, `checklist_templates_reachable_test.dart` e `app_routing_test.dart` passaram em conjunto (11/11, exit 0); a suíte serial completa pós-UC-09.02 passou 354/354 (exit 0). `flutter analyze --no-pub --fatal-infos` também passou sem issues.

### UC-09.03 — Injetar portas de auth sem expor AppServices ao módulo

- **Narrativa**: Como mantenedor do módulo auth, quero depender somente das portas de credencial e biometria, para manter auth independente da composição da aplicação.
- **Critérios mensuráveis**: remove `AuthContext.fromServices` e import de `AppServices`; `AppModule` passa `IAuthCredentialRepositoryPort` e `IBiometricAuthPort`; remove `KortexProvider<AppServices>` de `coreProviders`; `AppServices`, caso mantido, só é referenciado em `lib/app/**`; `AppController` e componentes de `app` podem continuar recebendo o aggregate diretamente; política e sequência funcional de autenticação não mudam.
- **Gherkin (fixture normativa inline nesta seção)**:

```gherkin
Esquema do Cenário: Auth recebe dependências pela fronteira
  Dado que a implementação de cada porta é <origem>
  Quando AuthContext é composto
  Então sua dependência arquitetural é <resultado>

  Exemplos:
    | origem | resultado |
    | adapter local de credenciais | IAuthCredentialRepositoryPort |
    | adapter biométrico de plataforma | IBiometricAuthPort |
    | fake controlado em teste | mesmas portas, sem AppServices |
```

- **Gate 2.5**: `INVOKED` por superfície auth/sessão. O escopo precisa confirmar que não modifica autenticação, armazenamento de credenciais, proteção de chaves ou tratamento de falhas.
- **Ownership**: `lib/modules/auth/auth_context.dart`, wiring específico em `lib/app/app_module.dart`, `test/modules/auth/auth_context_test.dart`, `test/modules/auth/ui/auth_context_routes_test.dart`, `test/app/app_controller_test.dart` e este épico. Sem alteração em adapters, política de auth, domínio ou segredos.
- **NFR verificável**: zero referências a `AppServices` em `lib/modules/auth/**`; `AuthContext` recebe as duas portas explicitamente; `coreProviders` não publica `AppServices` nem providers globais das portas; ausência de porta obrigatória falha explicitamente; sem novas dependências no `pubspec.yaml`. TDD: antes de remover os providers globais, o teste `AppModule provides auth ports by identity and omits AppServices provider` falhou (exit 1), pois encontrou `KortexProvider<IAuthCredentialRepositoryPort>` em `coreProviders`. Após remover ambos, o teste e os quatro arquivos focados passaram 22/22 (exit 0): `flutter test --no-pub test/modules/auth/auth_context_test.dart test/modules/auth/ui/auth_context_routes_test.dart test/app/app_controller_test.dart test/app/app_routing_test.dart --reporter expanded`. `AppController` ainda conserva a mesma instância de `AppServices`. Analyze e suíte completa não foram executados para esta fatia por steering.

### UC-09.04 — Consolidar composição e ativar gate INV-07

- **Narrativa**: Como mantenedor, quero bloquear imports de App em módulos no CI/local, para que a direção de dependência não regrida.
- **Critérios mensuráveis**: gate varre recursivamente todos os `*.dart` em `lib/modules`; detecta import package e relativo que alcance `lib/app`; no baseline limpo retorna zero achados; fixtures positivas para as duas formas de import falham e fixture negativa de import permitido `core` passa.
- **Gherkin (fixture normativa inline nesta seção)**:

```gherkin
Esquema do Cenário: Gate de fronteira por forma de import
  Dado um arquivo de módulo com import <forma>
  Quando o gate INV-07 executa
  Então o resultado é <resultado>

  Exemplos:
    | forma | resultado |
    | package:service_track/app/app_services.dart | falha com arquivo e linha |
    | caminho relativo até lib/app/theme/app_colors.dart | falha com arquivo e linha |
    | package:service_track/core/ui/.index.dart | passa |
```

- **Gate 2.5**: `PULADO` (integração estrutural/estática; sem alteração auth/PII).
- **Ownership**: `test/architecture/module_app_boundary_gate_test.dart` (gate/fixtures); `build-all.ps1` não exigiu mudança (gate roda via `flutter test`). Fechamento documental neste épico.
- **NFR verificável**: cada achado informa arquivo normalizado + linha + URI; zero falso negativo nos cenários cobertos (package, relativo absoluto, relativo com root relativo, multiline, condicional com múltiplas URIs). Não há meta temporal até existir medição de baseline.
- **Evidência (2026-12-30, sessão `ses_d3c80e7cfffeYYzzRGhKlZnvfs`, AGENT `opc02@d3c80e7c`)**:
  - **Gate 3 inicial (INVALIDADO)**: review `ses_d38bac7efffer9Ued2qYSDVW4B` PASS Alta, depois invalidado por auditoria AGY separada.
  - **AGY auditoria 1 (fonte separada, read-only, `gemini-4-hydrogen-low`/`gemini-helium-low`, effort low)**: (1) falso negativo com root relativo (`Directory('lib/modules')` → path `lib/app/...` sem `/` inicial, fora do match `contains('/lib/app/')|endsWith('/lib/app')`); (2) falso negativo para import multiline (regex ancorada + leitura linha-a-linha); (3) falso positivo para import dentro de `/* */` (`split('//')`).
  - **RBG AGY1/2/3**: RED `+4 -3` (7 testes; falharam exatamente root-relativo, multiline e block-comment; 4 anteriores verdes). GREEN após correção `+7 All tests passed!`.
  - **AGY auditoria 2 (fonte separada, read-only, `gemini-helium-low`, effort low)**: falso negativo remanescente em import condicional Dart (`firstMatch` inspecionava só a 1ª URI literal; ex.: `import 'safe.dart' if (dart.library.io) 'package:service_track/app/app_services.dart';`).
  - **RBG condicional**: RED `+7 -2` (falharam condicional package e condicional relativo; 7 anteriores verdes). GREEN após inspeção de todas as URIs quoted na diretiva `+9: All tests passed!` (`flutter test --no-pub test/architecture/module_app_boundary_gate_test.dart --reporter expanded`, exit 0).
  - **Gate 3 re-auditoria (substitui anterior)**: review `ses_d38940d86ffeouW2Jr3brfiybS` => **PASS (confiança Média)**. Limitações residuais registradas (não bloqueantes): `contains('/lib/app/')` pode dar falso positivo se um diretório pai do repo contiver `/lib/app/`; diretivas `export` estão fora do critério literal INV-07 (import-only); evidência RBG explícita dos casos AGY1/2/3 registrada por transcript do coder (não rerodada isoladamente na re-auditoria).
  - **Verificação final**: `flutter analyze --no-pub --fatal-infos` => `No issues found!` (44.0s, pós-fix condicional + cleanup import não usado em `app_module.dart`). `flutter test --no-pub --concurrency=1 --reporter expanded` => `+365: All tests passed!` (EXIT=0, log `st_full_test_uc0904_final.txt`).

## 6. Regras de execução e commits

- Cada UC começa com claim exclusivo de seus paths e DoR satisfeita; preservar e acomodar qualquer diff pré-existente.
- `UC-09.01` pode executar em paralelo com `.02`; `.03` só inicia após `.02` terminar e liberar o claim compartilhado de `lib/app/app_module.dart`; `.04` integra depois de `.01`, `.02` e `.03`.
- Conventional commits atômicos por UC, com testes e documentação daquele slice; sem push sem autorização explícita.
- Red-Before-Green para novos gates/testes; registrar prova negativa de imports proibidos.
