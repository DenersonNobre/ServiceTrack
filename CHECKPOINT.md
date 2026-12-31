# CHECKPOINT — ServiceTrack (Mobile Standalone)

> Protocolo de Continuidade Canônico (Budget: <= 60 linhas).
> Ponteiro da verdade viva; sem duplicação de backlog ou código.

## Contexto
App Flutter 100% standalone para técnicos autônomos com `kortex: ^0.4.1` (umbrella), SQLite local, biometria/PIN e geração de laudos em PDF no aparelho.

## Estado Real (Verificado em 2026-12-31)
- **Git local**: `main`; HEAD `ebfdbba` (sincronizado com `origin` e `github`). Árvore limpa, sem claims ativos e sem worktrees órfãos.
- **Dependências & Lint**: `kortex: ^0.4.1`, `kortex_lint: ^0.2.0` (`kortex_lib` removido); `analysis_options.yaml` mesclado (`formatter: trailing_commas: preserve` + `kortex_lint` + `strict-*`).
- **Arquitetura & Shell**: `AppModule` (`IKortexAppModule`) + `AppShell` + `AppRouter` (`KortexRouter`); `app_services.dart`, `app.dart`, `app_pages.dart` e `app_gate.dart` removidos.
- **Módulos Padronizados (`IKortexRoutedModule` + `features/{usecases,presentation}/` + barrels `.index.dart`)**:
  - `auth` (`AuthContext`) e `home` (`HomeContext`) concluídos.
  - Pendentes: `settings`, `profile`, `customers`, `work_orders`, `checklists`, `evidences`, `reports`, `schedule`, `backup`.
- **Suíte & Qualidade (2026-12-31)**: `puro flutter analyze --fatal-infos` limpo (0 issues). `puro flutter test --concurrency=1` **366/366 passed**.

## Próximo Passo Acionável
1. Padronizar os módulos restantes para `IKortexRoutedModule` (`*_context.dart`) + `features/{usecases,presentation}/` um módulo por vez (sugestão: `settings` ou `profile`).
