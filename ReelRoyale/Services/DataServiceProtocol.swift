import Foundation
import Combine

protocol DataServiceProtocol {
    var users: AnyPublisher<[User], Never> { get }
    var spots: AnyPublisher<[Spot], Never> { get }
    var catches: AnyPublisher<[Catch], Never> { get }
    var currentUser: AnyPublisher<User?, Never> { get }
    
    func login() // In real app, this would take credentials
    func logout()
    func addCatch(_ newCatch: Catch)
    func getCatches(for spotId: String) -> [Catch]
    func getUser(id: String) -> User?
    func getSpot(id: String) -> Spot?
    func getCatches(forUserId userId: String) -> [Catch]
}
