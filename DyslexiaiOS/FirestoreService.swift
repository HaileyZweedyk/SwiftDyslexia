import FirebaseFirestore

class FirestoreService {

    private let db = Firestore.firestore()

    private let collection = "game_history"

    func saveRecord(_ record: AppViewModel.WordRecord) {

        db.collection(collection)

            .addDocument(data: [

                "word": record.word,

                "score": record.score,

                "moves": record.moves,

                "seconds": record.seconds,

                "minLength": record.minLength,

                "maxLength": record.maxLength,

                "letterColor": record.letterColorHex,

                "timestamp": record.timestamp
            ])
    }

    func loadHistory(

        completion:
        @escaping ([AppViewModel.WordRecord]) -> Void
    ) {

        db.collection(collection)

            .order(by: "timestamp", descending: true)

            .getDocuments { snapshot, _ in

                guard let docs =
                    snapshot?.documents
                else {

                    completion([])
                    return
                }

                let records =
                    docs.compactMap {

                        doc -> AppViewModel.WordRecord? in

                        let d = doc.data()

                        guard

                            let word = d["word"] as? String,

                            let score = d["score"] as? Int,

                            let moves = d["moves"] as? Int,

                            let seconds = d["seconds"] as? Int,

                            let minLength = d["minLength"] as? Float,

                            let maxLength = d["maxLength"] as? Float,

                            let color = d["letterColor"] as? String,

                            let timestamp =
                                d["timestamp"] as? Double

                        else { return nil }

                        return AppViewModel.WordRecord(

                            word: word,

                            score: score,

                            moves: moves,

                            seconds: seconds,

                            minLength: minLength,

                            maxLength: maxLength,

                            letterColorHex: color,

                            timestamp: timestamp
                        )
                    }

                completion(records)
            }
    }
}
