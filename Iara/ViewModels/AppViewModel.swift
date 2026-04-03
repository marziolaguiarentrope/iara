import Foundation
import SwiftUI
import SwiftData

@MainActor
final class AppViewModel: ObservableObject {

    // MARK: - Navigation State

    @Published var hasCompletedOnboarding: Bool = false
    @Published var selectedTab: AppTab = .home
    @Published var showPaywall: Bool = false
    @Published var showDailyLog: Bool = false

    // MARK: - User State

    @Published var userProfile: UserProfile?
    @Published var cyclePrediction: CyclePrediction?
    @Published var todayLog: DailyLog?

    // MARK: - Services

    let predictionService = CyclePredictionService()
    let subscriptionService = SubscriptionService.shared

    // MARK: - AppStorage

    private let onboardingKey = "hasCompletedOnboarding"

    init() {
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
    }

    // MARK: - Onboarding

    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }

    func resetOnboarding() {
        hasCompletedOnboarding = false
        UserDefaults.standard.set(false, forKey: onboardingKey)
    }

    // MARK: - Prediction

    func refreshPrediction(logs: [DailyLog], profile: UserProfile) {
        cyclePrediction = predictionService.predict(logs: logs, profile: profile)
        userProfile = profile
    }

    // MARK: - Premium Gate

    func requiresPremium(for feature: PremiumFeature) -> Bool {
        guard !subscriptionService.isPremium else { return false }
        return feature.requiresPremium
    }

    func attemptPremiumFeature(_ feature: PremiumFeature) -> Bool {
        if requiresPremium(for: feature) {
            showPaywall = true
            return false
        }
        return true
    }

    // MARK: - Today's Status

    var greetingMessage: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Bom dia"
        case 12..<18: return "Boa tarde"
        default: return "Boa noite"
        }
    }

    var cycleStatusMessage: String {
        guard let prediction = cyclePrediction else {
            return "Registre seu ciclo para ver previsões ✨"
        }

        let today = Date()
        if prediction.isInFertileWindow {
            return "🥚 Você está na janela fértil!"
        }

        let daysToNextPeriod = today.daysBetween(prediction.nextPeriodDate)
        if daysToNextPeriod <= 0 {
            return "💗 Sua menstruação deve chegar em breve"
        } else if daysToNextPeriod == 1 {
            return "💗 Sua menstruação chega amanhã"
        } else if daysToNextPeriod <= 3 {
            return "💗 Menstruação em \(daysToNextPeriod) dias"
        } else {
            return "Dia \(prediction.currentCycleDay) do ciclo · \(prediction.currentPhase.displayName)"
        }
    }
}

// MARK: - App Tab

enum AppTab: Int, CaseIterable {
    case home = 0
    case analysis = 1
    case journey = 2
    case learn = 3
    case diary = 4

    var title: String {
        switch self {
        case .home: return "Ciclo"
        case .analysis: return "Análise"
        case .journey: return "Jornada"
        case .learn: return "Aprenda"
        case .diary: return "Diário"
        }
    }

    var icon: String {
        switch self {
        case .home: return "calendar.circle"
        case .analysis: return "chart.line.uptrend.xyaxis"
        case .journey: return "heart.circle"
        case .learn: return "books.vertical.circle"
        case .diary: return "square.and.pencil.circle"
        }
    }

    var selectedIcon: String {
        switch self {
        case .home: return "calendar.circle.fill"
        case .analysis: return "chart.line.uptrend.xyaxis.circle.fill"
        case .journey: return "heart.circle.fill"
        case .learn: return "books.vertical.circle.fill"
        case .diary: return "square.and.pencil.circle.fill"
        }
    }
}

// MARK: - Premium Features

enum PremiumFeature {
    case advancedPrediction
    case basalTemperatureChart
    case ttcMode
    case pregnancyMode
    case pcosMode
    case ovulationTestReader
    case medicalReport
    case askIara
    case extendedHistory

    var requiresPremium: Bool { true }

    var displayName: String {
        switch self {
        case .advancedPrediction: return "Previsão Avançada por IA"
        case .basalTemperatureChart: return "Gráfico de Temperatura Basal"
        case .ttcMode: return "Modo Tentando Engravidar"
        case .pregnancyMode: return "Modo Gravidez"
        case .pcosMode: return "Modo SOP"
        case .ovulationTestReader: return "Leitura de Testes por Foto"
        case .medicalReport: return "Relatório para Médico"
        case .askIara: return "Pergunte à Iara"
        case .extendedHistory: return "Histórico Completo"
        }
    }
}
