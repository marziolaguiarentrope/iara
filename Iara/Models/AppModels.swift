import Foundation
import SwiftData

// MARK: - Enums

enum UserGoal: String, Codable, CaseIterable {
    case trackCycle = "track_cycle"
    case avoidPregnancy = "avoid_pregnancy"
    case getPregnant = "get_pregnant"
    case pregnant = "pregnant"
    case trackHealth = "track_health"

    var displayName: String {
        switch self {
        case .trackCycle: return "Acompanhar meu ciclo"
        case .avoidPregnancy: return "Evitar gravidez"
        case .getPregnant: return "Engravidar"
        case .pregnant: return "Estou grávida"
        case .trackHealth: return "Monitorar minha saúde"
        }
    }

    var icon: String {
        switch self {
        case .trackCycle: return "calendar.circle.fill"
        case .avoidPregnancy: return "shield.fill"
        case .getPregnant: return "heart.fill"
        case .pregnant: return "figure.maternity"
        case .trackHealth: return "waveform.path.ecg"
        }
    }
}

enum FlowIntensity: String, Codable, CaseIterable {
    case spotting = "spotting"
    case light = "light"
    case medium = "medium"
    case heavy = "heavy"
    case veryHeavy = "very_heavy"

    var displayName: String {
        switch self {
        case .spotting: return "Manchas"
        case .light: return "Leve"
        case .medium: return "Moderado"
        case .heavy: return "Intenso"
        case .veryHeavy: return "Muito Intenso"
        }
    }

    var icon: String {
        switch self {
        case .spotting: return "drop"
        case .light: return "drop.fill"
        case .medium: return "drop.fill"
        case .heavy: return "drop.fill"
        case .veryHeavy: return "drop.fill"
        }
    }
}

enum MoodType: String, Codable, CaseIterable {
    case happy = "happy"
    case calm = "calm"
    case sad = "sad"
    case anxious = "anxious"
    case irritable = "irritable"
    case energetic = "energetic"
    case tired = "tired"
    case sensitive = "sensitive"

    var displayName: String {
        switch self {
        case .happy: return "Feliz"
        case .calm: return "Calma"
        case .sad: return "Triste"
        case .anxious: return "Ansiosa"
        case .irritable: return "Irritada"
        case .energetic: return "Com energia"
        case .tired: return "Cansada"
        case .sensitive: return "Sensível"
        }
    }

    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .calm: return "😌"
        case .sad: return "😢"
        case .anxious: return "😰"
        case .irritable: return "😤"
        case .energetic: return "⚡️"
        case .tired: return "😴"
        case .sensitive: return "🥺"
        }
    }
}

enum EnergyLevel: String, Codable, CaseIterable {
    case veryLow = "very_low"
    case low = "low"
    case medium = "medium"
    case high = "high"
    case veryHigh = "very_high"

    var displayName: String {
        switch self {
        case .veryLow: return "Sem energia"
        case .low: return "Pouca energia"
        case .medium: return "Normal"
        case .high: return "Com energia"
        case .veryHigh: return "Cheia de energia"
        }
    }
}

enum CervicalMucusType: String, Codable, CaseIterable {
    case none = "none"
    case dry = "dry"
    case sticky = "sticky"
    case creamy = "creamy"
    case watery = "watery"
    case eggWhite = "egg_white"

    var displayName: String {
        switch self {
        case .none: return "Nenhum"
        case .dry: return "Seco"
        case .sticky: return "Pegajoso"
        case .creamy: return "Cremoso"
        case .watery: return "Aquoso"
        case .eggWhite: return "Clara de ovo"
        }
    }

    var fertilityIndicator: String {
        switch self {
        case .none, .dry: return "Baixa fertilidade"
        case .sticky: return "Fertilidade baixa"
        case .creamy: return "Fertilidade moderada"
        case .watery: return "Alta fertilidade"
        case .eggWhite: return "Fertilidade máxima 🥚"
        }
    }
}

enum OvulationTestResult: String, Codable, CaseIterable {
    case negative = "negative"
    case positive = "positive"
    case veryPositive = "very_positive"

    var displayName: String {
        switch self {
        case .negative: return "Negativo"
        case .positive: return "Positivo"
        case .veryPositive: return "Muito Positivo (Pico)"
        }
    }
}

enum CyclePhase: String, Codable {
    case menstruation = "menstruation"
    case follicular = "follicular"
    case ovulation = "ovulation"
    case luteal = "luteal"

    var displayName: String {
        switch self {
        case .menstruation: return "Menstruação"
        case .follicular: return "Fase Folicular"
        case .ovulation: return "Ovulação"
        case .luteal: return "Fase Lútea"
        }
    }

    var description: String {
        switch self {
        case .menstruation:
            return "Seu corpo renova o revestimento uterino. É normal sentir cólicas e variações de humor."
        case .follicular:
            return "Os folículos estão crescendo e o estrogênio aumenta. Você pode sentir mais energia e disposição."
        case .ovulation:
            return "O óvulo é liberado! Este é seu período mais fértil. Você pode sentir um leve desconforto pélvico."
        case .luteal:
            return "O corpo se prepara para a menstruação. A progesterona aumenta e você pode sentir TPM."
        }
    }

    var color: String {
        switch self {
        case .menstruation: return "PhaseMenstruation"
        case .follicular: return "PhaseFollicular"
        case .ovulation: return "PhaseOvulation"
        case .luteal: return "PhaseLuteal"
        }
    }
}

enum HealthCondition: String, Codable, CaseIterable {
    case pcos = "pcos"
    case endometriosis = "endometriosis"
    case thyroid = "thyroid"
    case none = "none"

    var displayName: String {
        switch self {
        case .pcos: return "Síndrome do Ovário Policístico (SOP)"
        case .endometriosis: return "Endometriose"
        case .thyroid: return "Alteração na tireoide"
        case .none: return "Nenhuma das anteriores"
        }
    }
}

enum SymptomType: String, Codable, CaseIterable {
    case cramps = "cramps"
    case headache = "headache"
    case backPain = "back_pain"
    case breastTenderness = "breast_tenderness"
    case bloating = "bloating"
    case acne = "acne"
    case nausea = "nausea"
    case insomnia = "insomnia"

    var displayName: String {
        switch self {
        case .cramps: return "Cólicas"
        case .headache: return "Dor de cabeça"
        case .backPain: return "Dor nas costas"
        case .breastTenderness: return "Seios sensíveis"
        case .bloating: return "Inchaço"
        case .acne: return "Acne"
        case .nausea: return "Náusea"
        case .insomnia: return "Insônia"
        }
    }

    var icon: String {
        switch self {
        case .cramps: return "bolt.fill"
        case .headache: return "brain.head.profile"
        case .backPain: return "figure.walk"
        case .breastTenderness: return "heart.circle.fill"
        case .bloating: return "wind"
        case .acne: return "circle.dotted"
        case .nausea: return "waveform"
        case .insomnia: return "moon.zzz.fill"
        }
    }
}

// MARK: - SwiftData Models

@Model
final class UserProfile {
    var id: UUID
    var name: String
    var birthDate: Date?
    var goal: String
    var healthConditions: [String]
    var averageCycleLength: Int
    var averagePeriodDuration: Int
    var lastPeriodStartDate: Date?
    var isPregnant: Bool
    var pregnancyStartDate: Date?
    var isPremium: Bool
    var premiumExpiryDate: Date?
    var notificationsEnabled: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String = "",
        birthDate: Date? = nil,
        goal: String = UserGoal.trackCycle.rawValue,
        healthConditions: [String] = [],
        averageCycleLength: Int = 28,
        averagePeriodDuration: Int = 5,
        lastPeriodStartDate: Date? = nil,
        isPregnant: Bool = false,
        pregnancyStartDate: Date? = nil,
        isPremium: Bool = false,
        premiumExpiryDate: Date? = nil,
        notificationsEnabled: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.birthDate = birthDate
        self.goal = goal
        self.healthConditions = healthConditions
        self.averageCycleLength = averageCycleLength
        self.averagePeriodDuration = averagePeriodDuration
        self.lastPeriodStartDate = lastPeriodStartDate
        self.isPregnant = isPregnant
        self.pregnancyStartDate = pregnancyStartDate
        self.isPremium = isPremium
        self.premiumExpiryDate = premiumExpiryDate
        self.notificationsEnabled = notificationsEnabled
        self.createdAt = createdAt
    }

    var userGoal: UserGoal {
        UserGoal(rawValue: goal) ?? .trackCycle
    }

    var age: Int? {
        guard let birthDate else { return nil }
        return Calendar.current.dateComponents([.year], from: birthDate, to: Date()).year
    }
}

@Model
final class DailyLog {
    var id: UUID
    var date: Date
    var flowIntensity: String?
    var moods: [String]
    var symptoms: [String]
    var energyLevel: String?
    var cervicalMucus: String?
    var basalTemperature: Double?
    var ovulationTestResult: String?
    var pregnancyTestResult: Bool?
    var libido: Int // 0-5
    var notes: String
    var medications: [String]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        flowIntensity: String? = nil,
        moods: [String] = [],
        symptoms: [String] = [],
        energyLevel: String? = nil,
        cervicalMucus: String? = nil,
        basalTemperature: Double? = nil,
        ovulationTestResult: String? = nil,
        pregnancyTestResult: Bool? = nil,
        libido: Int = 0,
        notes: String = "",
        medications: [String] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.flowIntensity = flowIntensity
        self.moods = moods
        self.symptoms = symptoms
        self.energyLevel = energyLevel
        self.cervicalMucus = cervicalMucus
        self.basalTemperature = basalTemperature
        self.ovulationTestResult = ovulationTestResult
        self.pregnancyTestResult = pregnancyTestResult
        self.libido = libido
        self.notes = notes
        self.medications = medications
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var hasMenstruation: Bool {
        flowIntensity != nil
    }

    var flowLevel: FlowIntensity? {
        guard let flowIntensity else { return nil }
        return FlowIntensity(rawValue: flowIntensity)
    }
}

@Model
final class DiaryEntry {
    var id: UUID
    var date: Date
    var title: String
    var content: String
    var mood: String?
    var photoData: Data?
    var isPregnancyDiary: Bool
    var weekOfPregnancy: Int?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        title: String = "",
        content: String = "",
        mood: String? = nil,
        photoData: Data? = nil,
        isPregnancyDiary: Bool = false,
        weekOfPregnancy: Int? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.content = content
        self.mood = mood
        self.photoData = photoData
        self.isPregnancyDiary = isPregnancyDiary
        self.weekOfPregnancy = weekOfPregnancy
        self.createdAt = createdAt
    }
}

// MARK: - Non-persisted models

struct CyclePrediction {
    let nextPeriodDate: Date
    let nextPeriodConfidenceInterval: DateInterval
    let fertileWindowStart: Date
    let fertileWindowEnd: Date
    let estimatedOvulationDate: Date
    let currentPhase: CyclePhase
    let currentCycleDay: Int
    let confidenceLevel: Double // 0.0 - 1.0

    var isInFertileWindow: Bool {
        let today = Date()
        return today >= fertileWindowStart && today <= fertileWindowEnd
    }
}

struct ArticleContent: Identifiable {
    let id: UUID
    let title: String
    let subtitle: String
    let category: ArticleCategory
    let content: String
    let readingTimeMinutes: Int
    let isPremium: Bool
    let imageName: String

    enum ArticleCategory: String, CaseIterable {
        case cycle = "Ciclo Menstrual"
        case fertility = "Fertilidade"
        case nutrition = "Nutrição"
        case mentalHealth = "Saúde Mental"
        case pcos = "SOP"
        case pregnancy = "Gravidez"
        case sus = "SUS & Saúde"
    }
}

struct SUSExamGuide: Identifiable {
    let id: UUID
    let examName: String
    let condition: String
    let coveredBySUS: Bool
    let howToRequest: String
    let preparation: String
    let frequency: String
}

struct PregnancyWeekInfo: Identifiable {
    let id: UUID
    let week: Int
    let babySize: String
    let babyDevelopment: String
    let motherChanges: String
    let tips: [String]
    let prenatalCheckups: [String]
}
