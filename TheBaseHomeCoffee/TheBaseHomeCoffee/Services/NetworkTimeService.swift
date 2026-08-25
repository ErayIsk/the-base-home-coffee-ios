import Foundation

class NetworkTimeService {
    static let shared = NetworkTimeService()
    
    private var baseNetworkTimeMs: Int64? = nil
    private var baseSystemUptimeSec: Double = 0.0
    private var isSyncing = false
    
    private init() {}
    
    func syncTime(completion: @escaping (Result<Int64, Error>) -> Void = { _ in }) {
        if isSyncing { return }
        isSyncing = true
        
        guard let url = URL(string: "https://www.google.com") else {
            isSyncing = false
            completion(.failure(NSError(domain: "NetworkTime", code: -1, userInfo: [NSLocalizedDescriptionKey: "Geçersiz URL"])))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 4.0
        
        URLSession.shared.dataTask(with: request) { [weak self] _, response, error in
            guard let self = self else { return }
            self.isSyncing = false
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse,
                  let dateString = httpResponse.allHeaderFields["Date"] as? String else {
                completion(.failure(NSError(domain: "NetworkTime", code: -1, userInfo: [NSLocalizedDescriptionKey: "Sunucu yanıt başlığı okunamadı"])))
                return
            }
            
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(abbreviation: "GMT")
            formatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
            
            if let date = formatter.date(from: dateString) {
                let networkMs = Int64(date.timeIntervalSince1970 * 1000)
                let uptimeSec = ProcessInfo.processInfo.systemUptime
                
                self.baseNetworkTimeMs = networkMs
                self.baseSystemUptimeSec = uptimeSec
                
                print("⏰ Network Time Synced Monotonically! Network: \(networkMs) ms, Uptime Ref: \(uptimeSec) s")
                completion(.success(networkMs))
            } else {
                completion(.failure(NSError(domain: "NetworkTime", code: -1, userInfo: [NSLocalizedDescriptionKey: "Tarih formatı eşleşmedi"])))
            }
        }.resume()
    }
    
    func getTrustedTimeMs() -> Int64 {
        if let baseMs = baseNetworkTimeMs {
            let elapsedSec = ProcessInfo.processInfo.systemUptime - baseSystemUptimeSec
            return baseMs + Int64(elapsedSec * 1000)
        } else {
            // Fallback to local device time only if network time sync was never performed
            return Int64(Date().timeIntervalSince1970 * 1000)
        }
    }
    
    var isSynced: Bool {
        return baseNetworkTimeMs != nil
    }
}
