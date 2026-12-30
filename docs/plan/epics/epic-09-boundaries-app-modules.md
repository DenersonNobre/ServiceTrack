# Épico 09: Fronteiras Arquiteturais entre App e Módulos

## Metadados

| Atributo | Valor |
| :--- | :--- |
| **Identificador** | `EPIC09` |
| **Dependências Diretas** | `EPIC00`, `EPIC06` |
| **Prioridade** | Alta (risco arquitetural transversal) |
| **Responsável (Arquiteto)** | Denerson Nobre |
| **Status Atual** | `Proposto; UC-09.00 em documentação` |
| **Referências** | [SPEC](../../architecture/SPEC.md) (`INV-07`) \| [AGENTS](../../../AGENTS.md) \| [ADR-002](../../architecture/adr-002-app-shell-di-route-bindings.md) |

---

## 1. Objetivo de Negócio & Escopo

Restabelecer uma direção de dependência única: `app` compõe módulos; módulos não importam `app`. O resultado reduz acoplamento circular, permite testar módulos sem inicializar a aplicação e mantém a composição explícita pelo Kortex.

- **Incluso**: mover tokens visuais compartilhados para `core`; remover imports de `app` dos módulos; injetar portas de auth e prova de checklist; manter a composição no `AppModule`; adicionar gate estático para `INV-07`.
- **Decisão sobre `AppServices`**: Kortex não exige essa unit. ServiceTrack pode manter a classe como aggregate interno da raiz (`app`), mas UC-09.03 remove `KortexProvider<AppServices>` de `coreProviders`; `AppModule` continua a compor e passar portas para `AuthContext` e factories de rotas, e pode passar `AppServices` diretamente a `AppController` e outros componentes que pertencem a `app`. Módulos recebem portas explícitas, nunca `AppServices`.
- **Não incluso**: alterar regras de negócio, APIs públicas de domínio, persistência, conteúdo de dados, política de auth/biometria, criptografia, rotas externas ou funcionalidades visíveis.

## 2. Matriz de Casos de Uso (Feature Matrix)

| ID | Caso de Uso | Dependências | Gate 2.5 | Status |
| :--- | :--- | :--- | :--- | :--- |
| `UC-09.00` | Formalizar INV-07 e o plano de migração | Nenhuma | `PULADO` (documentação) | `Em andamento` |
| `UC-09.01` | Mover tokens visuais compartilhados para core | `UC-09.00` | `PULADO` (sem superfície sensível) | `Pendente` |
| `UC-09.02` | Injetar a porta de prova de checklist sem import de app | `UC-09.00` | `PULADO` (sem mudança de dados/PII; reavaliar se o contrato mudar) | `Pendente` |
| `UC-09.03` | Injetar portas de auth sem expor AppServices ao módulo | `UC-09.02` | `INVOKED` (auth/sessão; confirmar que o diff não altera política de segurança) | `Pendente` |
| `UC-09.04` | Consolidar composição e ativar gate INV-07 | `UC-09.01`, `UC-09.02`, `UC-09.03` | `PULADO` se apenas estrutural; reavaliar se houver mudança de auth/PII | `Pendente` |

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

### UC-09.01 — Mover tokens visuais compartilhados para core

- **Narrativa**: Como mantenedor de módulos, quero importar tokens visuais de uma camada compartilhada, para que módulos não dependam de `app`.
- **Critérios mensuráveis**: `app_colors.dart` sai de `lib/app/theme`; todos os consumidores sob `lib/modules/**` usam a localização em `core`; zero imports de `lib/app/theme/app_colors.dart` ficam em módulos; valores e nomes de tokens permanecem iguais.
- **Gherkin (fixture normativa inline nesta seção)**:

```gherkin
Esquema do Cenário: Tokens compartilhados não dependem de app
  Dado que o consumidor está em <camada>
  Quando importa tokens de cor
  Então a origem permitida é <origem>

  Exemplos:
    | camada | origem |
    | lib/modules/customers/ui | lib/core/design |
    | lib/modules/auth/features | lib/core/design |
    | lib/app/theme | lib/core/design ou tokens locais de tema |
```

- **Gate 2.5**: `PULADO` — alteração de localização de tokens, sem superfície sensível.
- **Ownership**: `lib/app/theme/app_colors.dart`; novo `lib/core/design/**`; `lib/core/.index.dart`; imports e testes dos módulos UI impactados. Não altera controllers, rotas ou tokens/valores.
- **NFR verificável**: contagem de imports proibidos para `app_colors.dart` em `lib/modules/**` igual a `0`; diff não muda valores RGB/hex nem comportamento de tema.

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
- **Ownership**: `lib/app/adapters/checklist_proof_adapter.dart`; `lib/app/app_module.dart`; `lib/modules/work_orders/ui/work_orders_routes.dart`; testes de composição/rota de work orders. O adapter pode continuar na raiz, desde que somente `app` o importe.
- **NFR verificável**: exatamente zero imports de `lib/app/adapters/**` sob `lib/modules/**`; criação/disposal do controller mantém o ciclo de vida atual.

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
- **Ownership**: `lib/app/app_services.dart` (se necessário para API privada da raiz), `lib/app/app_module.dart`, `lib/modules/auth/auth_context.dart`, testes de contexto/composição auth. `.02` deve ser concluído e seu claim liberado antes de `.03` reivindicar/editar `AppModule`. Sem alteração em adapters de cofre, biometria ou domínio.
- **NFR verificável**: zero referências a `AppServices` em `lib/modules/auth/**`; construção de auth recebe as duas portas explicitamente; sem novas dependências no `pubspec.yaml`.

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
    | package:service_track/core/design/app_colors.dart | passa |
```

- **Gate 2.5**: `PULADO` se a integração for somente estrutural/estática; reavaliar caso a composição altere auth ou dados pessoais.
- **Ownership**: `test/architecture/**` ou `scripts/gates/**` para gate/fixtures; `build-all.ps1` apenas se necessário para integrá-lo; `docs/architecture/SPEC.md`, este épico e `docs/plan/README.md` para fechamento documental. Não alterar regras de negócio.
- **NFR verificável**: cada achado informa arquivo e linha; há zero falso negativo nas fixtures de import package e relativo. Não há meta temporal até existir medição de baseline.

## 6. Regras de execução e commits

- Cada UC começa com claim exclusivo de seus paths e DoR satisfeita; preservar e acomodar qualquer diff pré-existente.
- `UC-09.01` pode executar em paralelo com `.02`; `.03` só inicia após `.02` terminar e liberar o claim compartilhado de `lib/app/app_module.dart`; `.04` integra depois de `.01`, `.02` e `.03`.
- Conventional commits atômicos por UC, com testes e documentação daquele slice; sem push sem autorização explícita.
- Red-Before-Green para novos gates/testes; registrar prova negativa de imports proibidos.
