import SwiftUI
import Combine

class AppViewModel: ObservableObject {

    struct Letter: Identifiable, Equatable {
        let id = UUID()
        let character: Character
        let point: Int
    }

    struct WordRecord: Identifiable {

        let id = UUID()

        let word: String
        let score: Int
        let moves: Int
        let seconds: Int

        let minLength: Float
        let maxLength: Float

        let letterColorHex: String

        let timestamp: Double
    }

    private let wordStock = [
        "MUSCLE","POWER","STRENGTH","ENDURANCE","AGILITY","BALANCE",
        "FORM","TEMPO","INTENSITY","VOLUME","DISCIPLINE","RECOVERY",
        "OVERLOAD","PROGRESSION","CONSISTENCY","STABILITY","ACTIVATION",
        "COORDINATION","RESILIENCE","CAPACITY","OUTPUT","FATIGUE",
        "PERFORMANCE","TECHNIQUE","MOBILITY","FLEXIBILITY","HYPERTROPHY",
        "CONDITIONING","ADAPTATION","LONGEVITY","CORE","SPEED","SPRINT"
    ]

    let letterScore: [Character: Int] = [
        "A":1,"B":3,"C":3,"D":2,"E":1,
        "F":4,"G":2,"H":4,"I":1,"J":8,
        "K":5,"L":1,"M":3,"N":1,"O":1,
        "P":3,"Q":10,"R":1,"S":1,"T":1,
        "U":1,"V":4,"W":4,"X":8,"Y":4,
        "Z":10
    ]

    @Published var selectedWord = ""
    @Published var letters: [Letter?] = []
    @Published var removedLetter: Letter?

    @Published var moveCount = 0
    @Published var elapsedTime = 0
    @Published var totalScore = 0
    @Published var isSolved = false

    @Published var gameHistory: [WordRecord] = []

    @Published var minLength: Float = 4
    @Published var maxLength: Float = 12

    @Published var letterColor = Color(red: 0, green: 0.88, blue: 0)

    private var originalIndex: Int?
    private var startTime = Date()

    private var timer: AnyCancellable?
    
    private let firestore =
        FirestoreService()

    private let api =
        WordAPIService()

    private var apiWords =
        Set<String>()

    init() {
        selectNewWord()
        
        firestore.loadHistory {

                records in

                DispatchQueue.main.async {

                    self.gameHistory = records
                }
            }

        loadWords()

        selectNewWord()
        
        
    }
    
    func loadWords() {

        api.fetchWords(

            minLength: Int(minLength),

            maxLength: Int(maxLength)

        ) { words in

            DispatchQueue.main.async {

                // keep only valid lengths
                self.apiWords = words.filter {

                    $0.count >= Int(self.minLength) &&
                    $0.count <= Int(self.maxLength)
                }
            }
        }
    }

    func updateLetterColor(r: Int, g: Int, b: Int) {

        letterColor = Color(
            red: Double(r)/255,
            green: Double(g)/255,
            blue: Double(b)/255
        )
    }

    func updateLengthRange(min: Float, max: Float) {

        minLength = min
        maxLength = max

        apiWords.removeAll()   // clear old words

        loadWords()

        selectNewWord()
    }

    func selectNewWord() {

        if !isSolved && !selectedWord.isEmpty {

            gameHistory.append(
                WordRecord(
                    word: selectedWord,

                        score: totalScore,

                        moves: moveCount,

                        seconds: elapsedTime,

                        minLength: minLength,

                        maxLength: maxLength,

                        letterColorHex: colorToHex(letterColor),

                        timestamp: Date().timeIntervalSince1970
                )
            )
        }

        let pool =
            apiWords.isEmpty
            ? wordStock
            : Array(apiWords)

        let newWord =
            pool.randomElement()!

        selectedWord = newWord

        letters =
            newWord.map {

                Letter(
                    character: $0,
                    point: letterScore[$0] ?? 0
                )

            }.shuffled()

        moveCount = 0
        elapsedTime = 0
        isSolved = false

        startTimer()
    }

    private func startTimer() {

        stopTimer()

        elapsedTime = 0

        startTime = Date()

        timer = Timer
            .publish(every: 1, on: .main, in: .common)
            .autoconnect()

            .sink { _ in

                self.elapsedTime =
                    Int(Date().timeIntervalSince(self.startTime))
            }
    }

    private func stopTimer() {

        timer?.cancel()
        timer = nil
    }


    func removeLetterAt(pos: Int) {

        guard letters.indices.contains(pos) else {
            return
        }

        originalIndex = pos

        removedLetter = letters[pos]

        letters[pos] = nil
    }

    func swapLetters(a: Int, b: Int) {

        guard letters.indices.contains(a),
              letters.indices.contains(b),
              a != b
        else { return }

        letters.swapAt(a, b)
    }

    func unremoveLetter() {

        guard let removed = removedLetter else {
            return
        }

        guard let insertIndex =
            letters.firstIndex(where: { $0 == nil })
        else {
            return
        }

        letters[insertIndex] = removed

        if insertIndex != originalIndex {

            moveCount += 1
        }

        removedLetter = nil
        originalIndex = nil

        checkSolved()
    }

    private func checkSolved() {

        // do not re-score solved word
        if isSolved {
            return
        }

        // ensure all letters filled
        guard !letters.contains(where: { $0 == nil }) else {
            return
        }

        let currentWord =
            letters
            .map { String($0!.character) }
            .joined()

        if currentWord == selectedWord {

            isSolved = true

            stopTimer()

            let score =
                selectedWord.reduce(0) {

                    $0 + (letterScore[$1] ?? 0)
                }

            totalScore += score

            let record = WordRecord(

                word: selectedWord,

                score: score,

                moves: moveCount,

                seconds: elapsedTime,

                minLength: minLength,

                maxLength: maxLength,

                letterColorHex:
                    colorToHex(letterColor),

                timestamp:
                    Date().timeIntervalSince1970
            )

            gameHistory.append(record)

            firestore.saveRecord(record)

            gameHistory.append(record)

            firestore.saveRecord(record)
        }
    }

    func sortByWord() {

        gameHistory.sort {
            $0.word < $1.word
        }
    }

    func sortByScore() {

        gameHistory.sort {
            $0.score > $1.score
        }
    }

    func sortByMoves() {

        gameHistory.sort {
            $0.moves < $1.moves
        }
    }

    func sortByTime() {

        gameHistory.sort {
            $0.seconds > $1.seconds
        }
    }
    
    func colorToHex(_ color: Color) -> String {

        let uiColor = UIColor(color)

        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0

        uiColor.getRed(&red, green: &green, blue: &blue, alpha: nil)

        let r = Int(red * 255)
        let g = Int(green * 255)
        let b = Int(blue * 255)

        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
