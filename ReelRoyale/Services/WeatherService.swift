import Foundation
import Combine

protocol WeatherServiceProtocol {
    func getCurrentWeather(latitude: Double, longitude: Double) -> AnyPublisher<WeatherConditions, Error>
}

class OpenMeteoWeatherService: WeatherServiceProtocol {
    static let shared = OpenMeteoWeatherService()
    
    func getCurrentWeather(latitude: Double, longitude: Double) -> AnyPublisher<WeatherConditions, Error> {
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&current=temperature_2m,surface_pressure,weather_code&temperature_unit=fahrenheit&wind_speed_unit=mph&precipitation_unit=inch"
        
        guard let url = URL(string: urlString) else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .map { $0.data }
            .decode(type: OpenMeteoResponse.self, decoder: JSONDecoder())
            .map { response in
                WeatherConditions(
                    temperature: response.current.temperature_2m,
                    condition: self.mapWeatherCode(response.current.weather_code),
                    pressure: response.current.surface_pressure,
                    moonPhase: 0.5 // OpenMeteo free doesn't give moon phase easily in this endpoint, stubbing
                )
            }
            .receive(on: RunLoop.main)
            .eraseToAnyPublisher()
    }
    
    private func mapWeatherCode(_ code: Int) -> String {
        switch code {
        case 0: return "Clear Sky"
        case 1...3: return "Partly Cloudy"
        case 45, 48: return "Foggy"
        case 51...55, 61...65: return "Rainy"
        case 71...77: return "Snowy"
        case 95...99: return "Thunderstorm"
        default: return "Unknown"
        }
    }
}

struct OpenMeteoResponse: Decodable {
    let current: CurrentWeather
}

struct CurrentWeather: Decodable {
    let temperature_2m: Double
    let surface_pressure: Double
    let weather_code: Int
}
