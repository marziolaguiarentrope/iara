import Foundation

// MARK: - Cycle Prediction Service
// Hybrid algorithm: statistical model + physiological data (BBT, mucus) 
// Adapted for Brazilian population patterns (higher PCOS prevalence, irregular cycles)

final class CyclePredictionService {

    // MARK: - Configuration

    private struct Config {
        static let minCycleLength = 14
        static let maxCycleLength = 90  // Extended for PCOS
        static let defaultCycleLength = 28
        static let defaultPeriodDuration = 5
        static let lutealPhaseLength = 14  // Near-constant across women
        static let maxHistoryForLearning = 12
    }

    // MARK: - Main Prediction

    func predict(
        logs: [DailyLog],
        profile: UserProfile
    ) -> CyclePrediction {
        let cycleLengths = extractCycleLengths(from: logs)
        let avgCycleLength = calculateAdaptiveAverage(cycleLengths: cycleLengths, profile: profile)
        let avgPeriodDuration = calculateAveragePeriodDuration(from: logs) ?? profile.averagePeriodDuration

        guard let lastPeriodStart = findLastPeriodStart(in: logs) ?? profile.lastPeriodStartDate else {
            return defaultPrediction(profile: profile)
        }

        let today = Date()
        let daysSinceLastPeriod = lastPeriodStart.daysBetween(today)
        let currentCycleDay = max(1, daysSinceLastPeriod + 1)

        // Next period prediction
        let nextPeriodDate = lastPeriodStart.adding(days: avgCycleLength)

        // Confidence interval based on cycle variability
        let variability = calculateCycleVariability(cycleLengths: cycleLengths)
        let confidenceInterval = DateInterval(
            start: nextPeriodDate.adding(days: -Int(variability)),
            end: nextPeriodDate.adding(days: Int(variability))
        )

        // Ovulation: luteal phase is ~14 days, so ovulation = next period - 14
        let estimatedOvulationDate = nextPeriodDate.adding(days: -Config.lutealPhaseLength)

        // Fertile window: 5 days before ovulation + day of ovulation
        let fertileWindowStart = estimatedOvulationDate.adding(days: -5)
        let fertileWindowEnd = estimatedOvulationDate.adding(days: 1)

        // Adjust with physiological data if available
        let adjustedOvulation = adjustOvulationWithPhysiologicalData(
            logs: logs,
            estimatedOvulation: estimatedOvulationDate,
            lastPeriodStart: lastPeriodStart
        )

        // Current cycle phase
        let currentPhase = determinePhase(
            cycleDay: currentCycleDay,
            periodDuration: avgPeriodDuration,
            ovulationDay: lastPeriodStart.daysBetween(adjustedOvulation) + 1
        )

        // Confidence level (improves with more data)
        let confidence = calculateConfidence(
            cycleLengths: cycleLengths,
            hasPhysiologicalData: hasRecentPhysiologicalData(logs: logs),
            hasPCOS: profile.healthConditions.contains(HealthCondition.pcos.rawValue)
        )

        return CyclePrediction(
            nextPeriodDate: nextPeriodDate,
            nextPeriodConfidenceInterval: confidenceInterval,
            fertileWindowStart: fertileWindowStart,
            fertileWindowEnd: fertileWindowEnd,
            estimatedOvulationDate: adjustedOvulation,
            currentPhase: currentPhase,
            currentCycleDay: currentCycleDay,
            confidenceLevel: confidence
        )
    }

    // MARK: - Cycle Analysis

    private func extractCycleLengths(from logs: [DailyLog]) -> [Int] {
        let menstruationDays = logs
            .filter { $0.hasMenstruation }
            .map { $0.date.startOfDay }
            .sorted()

        var cycleLengths: [Int] = []
        var cycleStartDates: [Date] = []

        for day in menstruationDays {
            if let lastStart = cycleStartDates.last {
                let daysBetween = lastStart.daysBetween(day)
                // Only count if it looks like a new cycle (gap > 5 days)
                if daysBetween > 5 {
                    cycleStartDates.append(day)
                    cycleLengths.append(daysBetween)
                }
            } else {
                cycleStartDates.append(day)
            }
        }

        return cycleLengths
            .filter { $0 >= Config.minCycleLength && $0 <= Config.maxCycleLength }
            .suffix(Config.maxHistoryForLearning)
    }

    // Weighted moving average — recent cycles count more
    private func calculateAdaptiveAverage(cycleLengths: [Int], profile: UserProfile) -> Int {
        guard !cycleLengths.isEmpty else {
            return profile.averageCycleLength
        }

        let hasPCOS = profile.healthConditions.contains(HealthCondition.pcos.rawValue)

        if hasPCOS {
            // For PCOS: use median (more robust to outliers)
            let sorted = cycleLengths.sorted()
            return sorted[sorted.count / 2]
        }

        // Weighted average: more recent = higher weight
        var weightedSum: Double = 0
        var totalWeight: Double = 0
        for (index, length) in cycleLengths.enumerated() {
            let weight = Double(index + 1)
            weightedSum += Double(length) * weight
            totalWeight += weight
        }

        return Int(weightedSum / totalWeight)
    }

    private func calculateAveragePeriodDuration(from logs: [DailyLog]) -> Int? {
        let menstruationDays = logs.filter { $0.hasMenstruation }.map { $0.date.startOfDay }.sorted()
        guard menstruationDays.count >= 2 else { return nil }

        var durations: [Int] = []
        var currentRunStart: Date? = menstruationDays.first
        var previousDay: Date? = menstruationDays.first
        var currentRunLength = 1

        for day in menstruationDays.dropFirst() {
            if let prev = previousDay, prev.daysBetween(day) == 1 {
                currentRunLength += 1
            } else {
                if currentRunLength >= 2 {
                    durations.append(currentRunLength)
                }
                currentRunStart = day
                currentRunLength = 1
            }
            previousDay = day
        }
        if currentRunLength >= 2 {
            durations.append(currentRunLength)
        }

        guard !durations.isEmpty else { return nil }
        return durations.reduce(0, +) / durations.count
    }

    private func calculateCycleVariability(cycleLengths: [Int]) -> Double {
        guard cycleLengths.count > 1 else { return 3.0 }
        let mean = Double(cycleLengths.reduce(0, +)) / Double(cycleLengths.count)
        let variance = cycleLengths.map { pow(Double($0) - mean, 2) }.reduce(0, +) / Double(cycleLengths.count)
        return min(max(sqrt(variance), 1.5), 7.0)
    }

    private func findLastPeriodStart(in logs: [DailyLog]) -> Date? {
        let menstruationLogs = logs
            .filter { $0.hasMenstruation }
            .sorted { $0.date < $1.date }

        var periodStarts: [Date] = []
        var previousDate: Date?

        for log in menstruationLogs {
            let date = log.date.startOfDay
            if let prev = previousDate, prev.daysBetween(date) > 2 {
                periodStarts.append(date)
            } else if previousDate == nil {
                periodStarts.append(date)
            }
            previousDate = date
        }

        return periodStarts.last
    }

    // MARK: - Physiological Data Integration

    private func adjustOvulationWithPhysiologicalData(
        logs: [DailyLog],
        estimatedOvulation: Date,
        lastPeriodStart: Date
    ) -> Date {
        // Check for LH surge (peak ovulation test)
        if let lhSurgeDay = findLHSurgeDay(in: logs, after: lastPeriodStart) {
            return lhSurgeDay.adding(days: 1) // Ovulation typically 24-36h after LH surge
        }

        // Check for egg-white cervical mucus peak
        if let mucusPeakDay = findCervicalMucusPeak(in: logs, after: lastPeriodStart) {
            return mucusPeakDay
        }

        // Check for BBT rise (post-ovulation confirmation)
        if let bbtRiseDay = findBBTRise(in: logs, after: lastPeriodStart) {
            return bbtRiseDay.adding(days: -1) // BBT rises day after ovulation
        }

        return estimatedOvulation
    }

    private func findLHSurgeDay(in logs: [DailyLog], after startDate: Date) -> Date? {
        logs
            .filter { $0.date >= startDate && ($0.ovulationTestResult == OvulationTestResult.positive.rawValue || $0.ovulationTestResult == OvulationTestResult.veryPositive.rawValue) }
            .sorted { $0.date < $1.date }
            .last?.date
    }

    private func findCervicalMucusPeak(in logs: [DailyLog], after startDate: Date) -> Date? {
        logs
            .filter { $0.date >= startDate && $0.cervicalMucus == CervicalMucusType.eggWhite.rawValue }
            .sorted { $0.date < $1.date }
            .last?.date
    }

    private func findBBTRise(in logs: [DailyLog], after startDate: Date) -> Date? {
        let bbtLogs = logs
            .filter { $0.date >= startDate && $0.basalTemperature != nil }
            .sorted { $0.date < $1.date }

        guard bbtLogs.count >= 6 else { return nil }

        let temps = bbtLogs.compactMap { $0.basalTemperature }
        let coverlineTemp = temps.prefix(6).reduce(0, +) / 6.0 + 0.2

        return bbtLogs.first { ($0.basalTemperature ?? 0) > coverlineTemp }?.date
    }

    private func hasRecentPhysiologicalData(logs: [DailyLog]) -> Bool {
        let thirtyDaysAgo = Date().adding(days: -30)
        return logs.contains { log in
            log.date >= thirtyDaysAgo && (
                log.basalTemperature != nil ||
                log.cervicalMucus != nil ||
                log.ovulationTestResult != nil
            )
        }
    }

    // MARK: - Phase Determination

    private func determinePhase(cycleDay: Int, periodDuration: Int, ovulationDay: Int) -> CyclePhase {
        if cycleDay <= periodDuration {
            return .menstruation
        } else if cycleDay < ovulationDay - 1 {
            return .follicular
        } else if cycleDay <= ovulationDay + 1 {
            return .ovulation
        } else {
            return .luteal
        }
    }

    // MARK: - Confidence Score

    private func calculateConfidence(
        cycleLengths: [Int],
        hasPhysiologicalData: Bool,
        hasPCOS: Bool
    ) -> Double {
        var score = 0.5

        // More cycle history = more confidence
        switch cycleLengths.count {
        case 0: score += 0.0
        case 1...2: score += 0.1
        case 3...5: score += 0.2
        case 6...: score += 0.3
        default: break
        }

        // Physiological data boosts confidence
        if hasPhysiologicalData { score += 0.15 }

        // PCOS reduces confidence due to irregularity
        if hasPCOS { score -= 0.1 }

        // High variability reduces confidence
        let variability = calculateCycleVariability(cycleLengths: cycleLengths)
        if variability > 5 { score -= 0.1 }

        return min(max(score, 0.1), 0.95)
    }

    // MARK: - Default Prediction

    private func defaultPrediction(profile: UserProfile) -> CyclePrediction {
        let today = Date()
        let nextPeriod = today.adding(days: profile.averageCycleLength - 14)
        let ovulation = nextPeriod.adding(days: -14)

        return CyclePrediction(
            nextPeriodDate: nextPeriod,
            nextPeriodConfidenceInterval: DateInterval(
                start: nextPeriod.adding(days: -3),
                end: nextPeriod.adding(days: 3)
            ),
            fertileWindowStart: ovulation.adding(days: -5),
            fertileWindowEnd: ovulation.adding(days: 1),
            estimatedOvulationDate: ovulation,
            currentPhase: .follicular,
            currentCycleDay: 1,
            confidenceLevel: 0.3
        )
    }

    // MARK: - Pregnancy Week

    func pregnancyWeekInfo(for week: Int) -> PregnancyWeekInfo {
        PregnancyWeekInfo(
            id: UUID(),
            week: week,
            babySize: pregnancyBabySize(week: week),
            babyDevelopment: pregnancyDevelopment(week: week),
            motherChanges: motherChanges(week: week),
            tips: pregnancyTips(week: week),
            prenatalCheckups: prenatalCheckups(week: week)
        )
    }

    private func pregnancyBabySize(week: Int) -> String {
        switch week {
        case 4: return "Semente de papoula (1 mm)"
        case 5: return "Grão de gergelim (2 mm)"
        case 6: return "Ervilha (4 mm)"
        case 7: return "Mirtilo (13 mm)"
        case 8: return "Feijão (16 mm)"
        case 9: return "Uva (23 mm)"
        case 10: return "Morango (31 mm)"
        case 11: return "Limão (41 mm)"
        case 12: return "Ameixa (53 mm)"
        case 13: return "Pêssego (65 mm)"
        case 14: return "Limão siciliano (87 mm)"
        case 16: return "Abacate (116 mm)"
        case 20: return "Banana (25 cm)"
        case 24: return "Espiga de milho (30 cm)"
        case 28: return "Berinjela (37 cm)"
        case 32: return "Napa (42 cm)"
        case 36: return "Melão cantalupo (47 cm)"
        case 40: return "Melancia (~50 cm)"
        default: return "Crescendo com amor 💗"
        }
    }

    private func pregnancyDevelopment(week: Int) -> String {
        switch week {
        case 4...6: return "O coração começa a bater. O tubo neural está se formando — base do cérebro e da medula espinhal."
        case 7...8: return "Braços e pernas começam a aparecer. O rosto está se formando com olhos, nariz e boca primitivos."
        case 9...12: return "Todos os órgãos vitais estão formados. Os dedinhos aparecem e o bebê já se mexe, mas você ainda não sente."
        case 13...16: return "O bebê faz caretas, suga o dedão e pode ouvir sua voz! Seus movimentos ficam mais coordenados."
        case 17...20: return "Você começa a sentir os primeiros movimentos — aquela borboletinha na barriga é seu bebê! Os cabelos estão crescendo."
        case 21...24: return "O bebê responde a sons e luz. Abre e fecha os olhos. As impressões digitais estão se formando."
        case 25...28: return "O cérebro se desenvolve rapidamente. O bebê já tem ciclos de sono e vigília. Os pulmões estão amadurecendo."
        case 29...32: return "O bebê engorda e o espaço fica mais apertado. Posição de cabeça para baixo geralmente já acontece."
        case 33...36: return "Os pulmões quase prontos. O bebê está preparando tudo para o grande dia!"
        case 37...40: return "Bebê a termo! Totalmente desenvolvido e pronto para nascer a qualquer momento. ✨"
        default: return "Seu bebê está crescendo a cada dia."
        }
    }

    private func motherChanges(week: Int) -> String {
        switch week {
        case 4...8: return "Náusea matinal, cansaço intenso e seios sensíveis são normais. Seu corpo está trabalhando muito!"
        case 9...12: return "A náusea pode estar melhorando. A barriga começa a aparecer levemente."
        case 13...16: return "Segundo trimestre — muitas mulheres se sentem mais dispostas. A barriga crescendo!"
        case 17...20: return "Você provavelmente já parece grávida para todo mundo! Pode sentir dores nas costas."
        case 21...28: return "O útero já chegou acima do umbigo. Queimação e refluxo são comuns agora."
        case 29...36: return "Cansaço voltando, dificuldade para dormir, Braxton Hicks (contrações de treino) aparecem."
        case 37...40: return "Pesada, ansiosa e esperando... o bebê pode chegar a qualquer momento!"
        default: return "Cuide-se com carinho."
        }
    }

    private func pregnancyTips(week: Int) -> [String] {
        switch week {
        case 4...8: return [
            "Tome ácido fólico 400mcg/dia (ou como prescrito)",
            "Evite álcool, cigarro e medicamentos sem orientação",
            "Marque sua primeira consulta de pré-natal"
        ]
        case 9...16: return [
            "Realize o exame de translucência nucal entre 11-13 semanas",
            "Comece a usar hidratante na barriga para prevenir estrias",
            "Pratique exercícios leves, como caminhada e yoga pré-natal"
        ]
        case 17...24: return [
            "Faça a morfológica do 2º trimestre (18-22 semanas)",
            "Comece a conversar e cantar para o bebê — ele já ouve!",
            "Durma de lado esquerdo para melhorar a circulação"
        ]
        case 25...32: return [
            "Faça o teste de tolerância à glicose (diabetes gestacional)",
            "Prepare a bolsa maternidade",
            "Visite a maternidade onde vai dar à luz"
        ]
        case 33...40: return [
            "Conte os movimentos fetais diariamente",
            "Descanse quando puder — logo seu bebê chegará!",
            "Converse com seu médico sobre seu plano de parto"
        ]
        default: return ["Cuide-se e descanse."]
        }
    }

    private func prenatalCheckups(week: Int) -> [String] {
        switch week {
        case 4...8: return ["1ª consulta pré-natal", "Exames de sangue (hemograma, tipagem, toxoplasmose, HIV, sífilis, rubéola)", "Urina I"]
        case 9...13: return ["Translucência nucal (ultrassom 11-13 semanas)", "Teste do colo do útero"]
        case 14...20: return ["Morfológica do 1º trimestre (se não realizada)", "Consulta de rotina"]
        case 20...24: return ["Morfológica do 2º trimestre", "Ecocardiograma fetal"]
        case 24...28: return ["Teste de tolerância oral à glicose (TOTG)", "Consulta mensal"]
        case 28...36: return ["Consultas quinzenais", "Streptococcus B (35-37 semanas)", "Ultrassom de 3º trimestre"]
        case 37...40: return ["Consultas semanais", "Avaliação do bem-estar fetal", "Cardiotocografia"]
        default: return []
        }
    }
}
