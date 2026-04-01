import Foundation

class WordAPIService {

    private var cachedWords = Set<String>()

    func fetchWords(

        minLength: Int,

        maxLength: Int,

        completion: @escaping (Set<String>) -> Void
    ) {

        let length =
            Int.random(in: minLength...maxLength)

        let pattern =
            String(repeating: "?", count: length)

        let urlString =
            "https://api.datamuse.com/words?sp=\(pattern)&max=50"

        // create URL here
        guard let url = URL(string: urlString) else {

            completion([])
            return
        }

        URLSession.shared.dataTask(with: url) {

            data, _, error in

            guard let data = data, error == nil else {

                completion([])
                return
            }

            do {

                let result =
                    try JSONDecoder()
                    .decode([WordDTO].self, from: data)

                let words =
                    result
                    .map {

                        $0.word.uppercased()
                    }

                    .filter {

                        $0.count >= minLength &&
                        $0.count <= maxLength
                    }

                completion(Set(words))

            } catch {

                completion([])
            }

        }.resume()
    }
}

struct WordDTO: Decodable {

    let word: String
}
