# Plano Mestre de Implementação — ServiceTrack (Mobile Standalone)

> **Responsável do Plano (DevOps / Arch)**: Denerson Nobre  
> **Status Geral**: `Em execução — EPIC-00/01/02/03/05/06/07 concluídos; EPIC-04 implementado com E2E device verde (M2010J19CG, Android 10, 2026-11-25) e D-01/C-01 parcialmente mitigado (cifragem de campo AES-GCM; residual LGPD/full-db/iOS). EPIC-08 em andamento; EPIC-09 proposto para fronteiras App/módulos.`
>
> **Arquitetura**: Flutter 100% Autocontido (Zero Backend / Zero Infraestrutura de Nuvem)  
> **Referências**: [PRD](../product/PRD.md) \| [SPEC](../architecture/SPEC.md) \| [DESIGN](../architecture/DESIGN.md)

---

## 1. Relação de Épicos Fatiados & Matriz de Status

| Épico | Arquivo | Dependências | Prioridade | Status |
| :--- | :--- | :--- | :---: | :---: |
| **00 — Fundação Flutter** | [epic-00-fundacao.md](epics/epic-00-fundacao.md) | Nenhuma (Alicerce Técnico) | Crítica | `Concluído` |
| **01 — Onboarding, Auth Local & Perfil** | [epic-01-auth-perfil.md](epics/epic-01-auth-perfil.md) | EPIC00 | Alta | `Concluído` |
| **02 — Gestão Local de Clientes** | [epic-02-clientes.md](epics/epic-02-clientes.md) | EPIC00, EPIC01 | Alta | `Concluído` |
| **03 — Ordens de Serviço & Ciclo de Vida** | [epic-03-ordens-servico.md](epics/epic-03-ordens-servico.md) | EPIC00, EPIC02 | Alta | `Concluído` |
| **04 — Checklists, Câmera & Evidências GPS** | [epic-04-checklists-evidencias.md](epics/epic-04-checklists-evidencias.md) | EPIC00, EPIC03, EPIC07 (D2/política/defaults) | Alta | `Implementado (UC-04.01–04.09); E2E device verde (2026-11-25); D-01/C-01 parcialmente mitigado (cifragem de campo; residual LGPD/full-db/iOS)` |
| **05 — Motor de Laudo PDF & Compartilhamento** | [epic-05-laudo-pdf-share.md](epics/epic-05-laudo-pdf-share.md) | EPIC00, EPIC03, EPIC04 | Crítica (Core) | `Concluído (evidência local/device 2026-11-25; INV-05 validado on-device)` |
| **06 — Hardening Técnico & Qualidade Transversal** | [epic-06-hardening-qualidade.md](epics/epic-06-hardening-qualidade.md) | EPIC00, EPIC03 | Média | `Concluído` |
| **07 — Configurações & Políticas Locais** | [epic-07-configuracoes-politicas.md](epics/epic-07-configuracoes-politicas.md) | EPIC00, EPIC01 | Média | `Concluído (G4 c/ ressalvas)` |
| **08 — Hardening Residual, Backup & Compliance Operacional** | [epic-08-hardening-residual-backup-compliance.md](epics/epic-08-hardening-residual-backup-compliance.md) | EPIC00, EPIC01, EPIC05, EPIC07 | Média | `Em andamento (UC-08.04 concluído localmente)` |
| **09 — Fronteiras Arquiteturais entre App e Módulos** | [epic-09-boundaries-app-modules.md](epics/epic-09-boundaries-app-modules.md) | EPIC00, EPIC06 | Alta | `Proposto (UC-09.00 em documentação)` |

---

## 2. DAG de Precedência (Mermaid)

```mermaid
graph TD
    classDef foundation fill:#115E59,stroke:#0D524D,color:#fff;
    classDef core fill:#0284C7,stroke:#0369A1,color:#fff;
    classDef ready fill:#D97706,stroke:#B45309,color:#fff;
    classDef blocked fill:#F4F4F5,stroke:#D4D4D8,color:#71717A;

    EPIC00["EPIC-00: Fundação Flutter & Toolchain"]:::foundation
    EPIC01["EPIC-01: Onboarding, Auth Local & Perfil"]:::foundation
    EPIC02["EPIC-02: Gestão Local de Clientes (SQLite/kortex_lib)"]:::foundation
    EPIC03["EPIC-03: Ordens de Serviço & Ciclo de Estados"]:::ready
    EPIC04["EPIC-04: Checklists Rápidos & Evidências com GPS"]:::ready
    EPIC05["EPIC-05: Geração On-Device de Laudo PDF & Envio WhatsApp"]:::core
    EPIC06["EPIC-06: Hardening Técnico & Qualidade Transversal"]:::ready
    EPIC07["EPIC-07: Configurações & Políticas Locais"]:::ready
    EPIC08["EPIC-08: Hardening Residual, Backup & Compliance"]:::blocked
    EPIC09["EPIC-09: Fronteiras Arquiteturais App/Módulos"]:::ready

    EPIC00 --> EPIC01
    EPIC01 --> EPIC02
    EPIC02 --> EPIC03
    EPIC03 --> EPIC04
    EPIC03 --> EPIC05
    EPIC04 --> EPIC05
    EPIC03 --> EPIC06
    EPIC01 --> EPIC07
    EPIC07 --> EPIC04
    EPIC05 --> EPIC08
    EPIC07 --> EPIC08
    EPIC00 --> EPIC09
    EPIC06 --> EPIC09
```

---

## 3. Ordem Canônica de Execução (Core-First & Risk-First)

1. **EPIC00 (Fundação Flutter)**: Configurar projeto Flutter, design tokens do Styleguide v2.1, scripts de teste headless e shims de claim.
2. **EPIC01 (Onboarding & Auth Local)**: Primeiro acesso do técnico, cadastro de perfil e cofre seguro de Biometria/PIN.
3. **EPIC02 (Clientes)**: Estrutura cadastral local com SQLite via `kortex_lib/sqlite` e validações `brlib`.
4. **EPIC03 (Ordens de Serviço)**: Motor da máquina de estados (`SCHEDULED` -> `IN_PROGRESS` -> `COMPLETED`).
5. **EPIC07 (Configurações & Políticas Locais)**: Concluído (`UC-07.01`: catálogo + SQLite v11 + use cases; `UC-07.02`: UI; `UC-07.03`: integração com fail-closed D-01/C-01). G3/G4 aprovados com ressalvas (`qa-review-v0.21.0.md`).
6. **EPIC04 (Checklists & Fotos + Reconciliação D-05)**: Implementado em código/testes (UC-04.01–04.09, D-05 mitigado, assinatura canônica). E2E device verde (M2010J19CG, Android 10, 2026-11-25). D-01/C-01 parcialmente mitigado por cifragem de campo AES-GCM do `documentNumber` (chave Keystore/Keychain, fail-closed); residual: política LGPD formal, full-db, iOS.
7. **EPIC06 (Hardening Técnico & Qualidade)**: Concluído — UC-06.01..06.05 (catálogos de falha + gate com prova negativa; tokens 48dp; `SignaturePadWidget` em Kortex com `setState` zero; `AppDependencies` + `*Routes`; `qa-review-v0.20.0.md`). A suíte tinha **210 testes verdes** no Gate 4 original; o checkpoint posterior registra 296.
8. **EPIC05 (Laudo PDF & WhatsApp)**: Concluído (evidência local/device 2026-11-25). Gerador PDF, preview, share adapter, cache local, wiring em `AppPages`, `ReportDataAssembler`, histórico visual dedicado e asserções de conteúdo do PDF implementados; INV-05 validado on-device (M2010J19CG, Android 10). Ausência de congelamento de UI permanece observação qualitativa. Detalhes no [épico 05](epics/epic-05-laudo-pdf-share.md).
9. **EPIC08 (Hardening Residual, Backup & Compliance — Em andamento)**: UC-08.04 concluído localmente (D-03 fechado por evidência; D-02 rotina reproduzível `security-audit.sh` + workflow Security Audit). Restam UC-08.01 (full-db/iOS/Keystore fabricante), UC-08.02 (RF-13 backup/export seguro), UC-08.03 (residual C-01 LGPD). Ver [épico 08](epics/epic-08-hardening-residual-backup-compliance.md).
10. **EPIC09 (Fronteiras App/Módulos — Proposto)**: formaliza `INV-07`: `lib/modules/**` não importa `lib/app/**`. `UC-09.01` extrai tokens visuais; `.02` injeta a porta de prova de checklist; `.03`, serial após `.02` por compartilhar `AppModule`, injeta portas auth e remove `KortexProvider<AppServices>` de `coreProviders`. A classe `AppServices` pode permanecer interna à raiz, inclusive para injeção direta em `AppController`; o Kortex não exige essa unit. `.04` integra e adiciona gate estático. Ver [épico 09](epics/epic-09-boundaries-app-modules.md).
