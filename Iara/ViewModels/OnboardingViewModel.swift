import Foundation
import SwiftUI

@MainActor
final class OnboardingViewModel: ObservableObject {

    @Published var currentStep: Int = 0
    @Published var selectedGoal: UserGoal = .trackCycle
    @Published var name: String = ""
    @Published var lastPeriodDate: Date = Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date()
    @Published var cycleLength: Int = 28
    @Published var periodDuration: Int = 5
    @Published var selectedConditions: Set<HealthCondition> = []
    @Published var notificationsEnabled: Bool = true
    @Published var isCreatingProfile: Bool = false

    let totalSteps = 7

    var progress: Double {
        Double(currentStep) / Double(totalSteps - 1)
    }

    var canAdvance: Bool {
        switch currentStep {
        case 0: return true // Welcome
        case 1: return true // Goal
        case 2: return name.trimmingCharacters(in: .whitespaces).count >= 2
        case 3: return true // Last period date picker
        case 4: return true // Cycle length
        case 5: return true // Period duration
        case 6: return true // Health conditions
        default: return true
        }
    }

    func advance() {
        guard currentStep < totalSteps - 1 else { return }
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep += 1
        }
    }

    func back() {
        guard currentStep > 0 else { return }
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep -= 1
        }
    }

    func toggleCondition(_ condition: HealthCondition) {
        if condition == .none {
            selectedConditions = [.none]
        } else {
            selectedConditions.remove(.none)
            if selectedConditions.contains(condition) {
                selectedConditions.remove(condition)
            } else {
                selectedConditions.insert(condition)
            }
        }
    }

    func buildUserProfile() -> UserProfile {
        UserProfile(
            name: name.trimmingCharacters(in: .whitespaces),
            goal: selectedGoal.rawValue,
            healthConditions: selectedConditions.map { $0.rawValue },
            averageCycleLength: cycleLength,
            averagePeriodDuration: periodDuration,
            lastPeriodStartDate: lastPeriodDate,
            isPregnant: selectedGoal == .pregnant,
            notificationsEnabled: notificationsEnabled
        )
    }

    // MARK: - Step Descriptors

    var stepTitle: String {
        switch currentStep {
        case 0: return "Bem-vinda à Iara"
        case 1: return "O que você busca?"
        case 2: return "Como posso te chamar?"
        case 3: return "Quando foi sua última menstruação?"
        case 4: return "Qual é o seu ciclo médio?"
        case 5: return "Quantos dias dura sua menstruação?"
        case 6: return "Você tem alguma condição de saúde?"
        default: return ""
        }
    }

    var stepSubtitle: String {
        switch currentStep {
        case 0: return "Seu ciclo. Seu corpo. Sua jornada.\nFeito para mulheres brasileiras, com carinho."
        case 1: return "Isso vai personalizar toda a sua experiência."
        case 2: return "Queremos te chamar pelo seu nome 💗"
        case 3: return "Contaremos a partir dessa data para prever seu próximo ciclo."
        case 4: return "O tempo entre o primeiro dia de uma menstruação e o próximo. Ciclos de 21 a 35 dias são considerados regulares."
        case 5: return "Os dias em que você tem fluxo menstrual, mesmo que leve."
        case 6: return "Isso ajuda a Iara a adaptar as previsões à sua realidade."
        default: return ""
        }
    }

    // MARK: - Cycle length label

    var cycleLengthLabel: String {
        "\(cycleLength) dias"
    }

    var periodDurationLabel: String {
        "\(periodDuration) dias"
    }

    var cycleLengthDescription: String {
        switch cycleLength {
        case ..<21: return "Ciclo curto — vamos monitorar de perto"
        case 21...24: return "Ciclo um pouco curto, mas comum"
        case 25...31: return "Ciclo regular ✓"
        case 32...35: return "Ciclo um pouco longo, mas normal"
        default: return "Ciclo longo — ative o Modo SOP para melhor suporte"
        }
    }
}
