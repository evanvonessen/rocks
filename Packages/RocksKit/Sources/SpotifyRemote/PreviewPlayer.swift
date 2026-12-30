#if DEBUG && targetEnvironment(simulator)
  import Foundation

  /// In-memory playback for simulator tests. No network requests or audio output.
  actor PreviewPlayer {
    private var started = false
    private var playing = false
    private var position = 0

    private let track = """
      {"id":"0123456789abcdefghijAB","name":"Soundcheck","duration_ms":120000,
       "explicit":false,"artists":[{"name":"STS9"}]}
      """

    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
      guard let url = request.url,
        let result = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)
      else { throw URLError(.badURL) }
      let body = try respond(to: url)
      return (Data(body.utf8), result)
    }

    private func respond(to url: URL) throws -> String {
      switch url.path {
      case "/v1/search":
        return #"{"tracks":{"items":[\#(track)]}}"#
      case "/v1/me/player":
        guard started else { return "" }
        return """
          {"device":{"id":"simulator","is_restricted":false},"item":\(track),
           "is_playing":\(playing),"progress_ms":\(position),"actions":{"disallows":{}}}
          """
      case "/v1/me/player/play":
        started = true
        playing = true
      case "/v1/me/player/pause":
        playing = false
      case "/v1/me/player/seek":
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        let time = items?.first { $0.name == "position_ms" }
        position = time?.value.flatMap(Int.init) ?? 0
      default:
        throw URLError(.unsupportedURL)
      }
      return ""
    }
  }
#endif
