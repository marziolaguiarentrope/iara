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

1. Abra o Xcode e crie um novo projeto iOS (App)
2. Nome do produto: `Iara`
3. Bundle ID: `br.com.iara.app`
4. Interface: SwiftUI
5. Language: Swift
6. Mínimo deployment target: iOS 17.0
7. Adicione os arquivos da pasta `Iara/` ao projeto
8. Adicione as capabilities:
   - Push Notifications
   - In-App Purchase
9. No App Store Connect, crie os produtos de assinatura:
   - `br.com.iara.premium.monthly` — R$ 17,90/mês
   - `br.com.iara.premium.annual` — R$ 79,90/ano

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
