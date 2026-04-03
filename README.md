# Iara — Seu ciclo. Seu corpo. Sua jornada. 🌸

App de saúde reprodutiva e fertilidade para mulheres brasileiras.

---

## Tecnologias

| Camada | Tecnologia |
|---|---|
| Linguagem | Swift 5.9+ |
| UI | SwiftUI |
| Persistência | SwiftData (iOS 17+) |
| Notificações | UserNotifications |
| Monetização | StoreKit 2 |
| Gráficos | Swift Charts |
| Mínimo iOS | iOS 17.0 |

---

## Estrutura do projeto

```
Iara/
├── IaraApp.swift                    # Entry point / SwiftData container
├── ContentView.swift                # Tab navigation raiz
│
├── Models/
│   └── AppModels.swift              # Todos os modelos de dados e enums
│
├── ViewModels/
│   ├── AppViewModel.swift           # Estado global, navegação, premium gate
│   ├── CycleViewModel.swift         # Lógica do calendário e fases
│   └── OnboardingViewModel.swift    # Estado e lógica do onboarding
│
├── Services/
│   ├── CyclePredictionService.swift # Algoritmo híbrido de previsão de ciclo
│   ├── NotificationService.swift    # Agendamento de notificações locais
│   ├── SubscriptionService.swift    # StoreKit 2 — compras e assinaturas
│   └── ContentService.swift         # Artigos e guias SUS (conteúdo estático)
│
├── Views/
│   ├── Onboarding/
│   │   └── OnboardingView.swift     # 7 telas de onboarding (telas 0–6)
│   │
│   ├── Home/
│   │   ├── HomeView.swift           # Calendário + dashboard (tela 8)
│   │   ├── CycleCalendarView.swift  # Calendário visual do ciclo
│   │   └── DailyLogView.swift       # Registro diário completo (tela 9)
│   │
│   ├── Analysis/
│   │   ├── AnalysisView.swift       # Análise de padrões (tela 11)
│   │   ├── BasalTemperatureChartView.swift  # Gráfico TBC (tela 12)
│   │   └── PCOSModeView.swift       # Modo SOP (tela 17)
│   │
│   ├── Journey/
│   │   ├── JourneyView.swift        # Hub de jornadas
│   │   ├── TTCView.swift            # Modo TTC (tela 13)
│   │   ├── OvulationTestView.swift  # Registro de teste LH (tela 14)
│   │   └── PregnancyWeekView.swift  # Modo Gravidez (telas 15–16)
│   │
│   ├── Learn/
│   │   ├── LearnView.swift          # Hub educacional (tela 18)
│   │   ├── SUSGuideView.swift       # Como pedir pelo SUS (tela 20)
│   │   └── AskIaraView.swift        # Chatbot educacional (tela 21)
│   │
│   ├── Diary/
│   │   ├── DiaryView.swift          # Diário pessoal (tela 22)
│   │   └── MedicalReportView.swift  # Relatório para médico (tela 23)
│   │
│   ├── Profile/
│   │   └── ProfileView.swift        # Perfil e configurações (tela 24)
│   │
│   └── Shared/
│       └── PaywallView.swift        # Paywall e assinatura (telas 7/25)
│
└── Utils/
    ├── DesignSystem.swift           # Cores, tipografia, componentes reutilizáveis
    └── Extensions.swift             # Date, View, String extensions + Haptics
```

---

## Como configurar no Xcode

### Pré-requisitos
- macOS 14+ com Xcode 15+
- Apple Developer Account (gratuita para testar no simulador, paga para device/App Store)

### Setup automático (recomendado)

```bash
# 1. Clone o repositório
git clone https://github.com/marziolaguiarentrope/iara.git
cd iara

# 2. Execute o script de setup (instala XcodeGen e gera o .xcodeproj)
chmod +x setup.sh && ./setup.sh

# 3. Abra no Xcode
open Iara.xcodeproj
```

### O que o script faz
1. Verifica/instala o **Homebrew**
2. Instala o **XcodeGen** (`brew install xcodegen`)
3. Instala o **SwiftLint** (linting de código Swift)
4. Roda `xcodegen generate` → cria `Iara.xcodeproj` com todas as configurações

### Após abrir no Xcode

#### Signing & Capabilities (obrigatório)
1. Clique no projeto `Iara` no Navigator
2. Selecione o target `Iara`
3. Aba **Signing & Capabilities**
4. Em **Team**, selecione sua conta Apple Developer
5. O Xcode preencherá automaticamente o Provisioning Profile

#### Capabilities já configuradas no projeto
| Capability | Para que serve |
|---|---|
| **Push Notifications** | Lembretes de ciclo, TBC, janela fértil |
| **In-App Purchase** | Assinatura Pro via StoreKit 2 |
| **HealthKit** | Sincronizar dados de ciclo com o Apple Health |

> Todas as capabilities estão declaradas em `Iara/Iara.entitlements` e no `project.yml`.

### Produtos no App Store Connect

Antes de testar compras, cadastre os produtos em [App Store Connect](https://appstoreconnect.apple.com):

1. Acesse seu app → **Monetização** → **Compras no app**
2. Crie dois produtos **Auto-Renewable Subscription**:

| Product ID | Tipo | Preço sugerido |
|---|---|---|
| `br.com.iara.premium.monthly` | Assinatura auto-renovável | R$ 17,90/mês |
| `br.com.iara.premium.annual` | Assinatura auto-renovável | R$ 79,90/ano |

3. Ative o **Sandbox Testing** para testar sem cobrança real

---

## Algoritmo de Previsão (CyclePredictionService)

O algoritmo usa um modelo **híbrido em 3 camadas**:

### 1. Modelo Estatístico
- Média ponderada dos ciclos (ciclos mais recentes têm peso maior)
- Para SOP: usa **mediana** em vez de média (mais robusta a outliers)
- Calcula variabilidade para intervalo de confiança

### 2. Dados Fisiológicos
- **LH surge**: ajusta a ovulação para D+1 após pico positivo
- **Muco cervical clara de ovo**: indica pico de fertilidade
- **BBT rise**: confirma ovulação ocorrida (D-1 da elevação)

### 3. Score de Confiança (0–95%)
- Cresce com mais histórico de ciclos
- Aumenta com dados fisiológicos registrados
- Reduz para usuárias com SOP ou alta variabilidade

---

## Modelo de Dados (SwiftData)

### UserProfile
- Objetivo, condições de saúde, comprimento médio do ciclo
- Data da última menstruação, status de gravidez
- Status premium

### DailyLog
- Fluxo, humor, sintomas, energia, muco, TBC
- Resultado do teste de ovulação (LH)
- Libido, medicamentos, anotações livres

### DiaryEntry
- Título, conteúdo, humor
- Flag `isPregnancyDiary` para diário gestacional
- Semana de gravidez

---

## Monetização

| Recurso | Grátis | Pro |
|---|---|---|
| Rastreamento básico do ciclo | ✅ | ✅ |
| Previsão (últimos 3 ciclos) | ✅ | ✅ |
| Seção SUS | ✅ | ✅ |
| Previsão por IA (histórico completo) | ❌ | ✅ |
| Gráfico de temperatura basal | ❌ | ✅ |
| Modo TTC completo | ❌ | ✅ |
| Modo Gravidez | ❌ | ✅ |
| Modo SOP adaptativo | ❌ | ✅ |
| Leitura de testes por foto | ❌ | ✅ |
| Relatório para médico (PDF) | ❌ | ✅ |
| Pergunte à Iara (chatbot) | ❌ | ✅ |

---

## Próximos passos

- [ ] Configurar Assets.xcassets com a paleta de cores Iara
- [ ] Adicionar ícone do app e splash screen
- [ ] Implementar geração de PDF com PDFKit (MedicalReportView)
- [ ] Integrar leitura de foto de teste via Vision/CoreML (OvulationTestView)
- [ ] Treinar modelo ML com dados populacionais brasileiros
- [ ] Adicionar tela de autenticação com Sign in with Apple (opcional)
- [ ] Configurar App Store Connect com produtos de assinatura
- [ ] Testes unitários para CyclePredictionService
- [ ] Localização completa em pt-BR

---

*Iara Saúde Digital S.A. — Junho 2025 v1.0*
