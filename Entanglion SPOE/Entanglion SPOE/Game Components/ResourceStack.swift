//
//  Resource.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

//// MARK: - Resource
//
//struct Resource {
//    enum ResourceType {
//        case copper
//        case he3
//        case niodium
//    }
//
//    let uuid = UUID()
//    let resourceType: ResourceType
//
//    init(_ resourceType: ResourceType) {
//        self.resourceType = resourceType
//    }
//}
//
//extension Resource: Hashable {
//    func hash(into hasher: inout Hasher) {
//        hasher.combine(self.uuid)
//    }
//
//    static func ==(lhs: Resource, rhs: Resource) -> Bool {
//        return lhs.uuid == rhs.uuid
//    }
//}
//
//extension Resource: CustomStringConvertible {
//    public var description: String {
//        switch self.resourceType {
//        case .copper: return "Copper"
//        case .he3: return "He3"
//        case .niodium: return "Niodium"
//        }
//    }
//}

// MARK: - ResourceStack

struct ResourceStack {
    enum ResourceType {
        case copper
        case he3
        case niodium
    }
    
    let uuid = UUID()
    
    var copper: Int = 0
    var he3: Int = 0
    var niodium: Int = 0
    
    var count: Int {
        return self.copper + self.he3 + self.niodium
    }
}

extension ResourceStack {
    func satisfies(cost c: ResourceStack) -> Bool {
        return self.copper >= c.copper &&
               self.he3 >= c.he3 &&
               self.niodium >= c.niodium
    }
    
    mutating func pay(cost c: ResourceStack) -> Bool {
        if !self.satisfies(cost: c) {
            return false
        }
        
        self.copper = self.copper - c.copper
        self.he3 = self.he3 - c.he3
        self.niodium = self.niodium - c.niodium
        
        return true
    }
    
    mutating func receive(amount rhs: ResourceStack) {
        self.copper = self.copper + rhs.copper
        self.he3 = self.he3 + rhs.he3
        self.niodium = self.niodium + rhs.niodium
    }
    
    mutating func saturatingReceive(amount rhs: ResourceStack, toLimit limit: Int, withPriorities priorities: [ResourceType]) {
        // take it all
        if self.count + rhs.count < limit {
            self.receive(amount: rhs)
        } else {
            // take as much as we can subject to the priorities
            var numToTake = limit - self.count
            while numToTake > 0 {
                for r in priorities {
                    switch r {
                    case .copper:
                        let take = min(numToTake, rhs.copper)
                        self.copper = self.copper + take
                        numToTake = numToTake - take
                        break
                    case .he3:
                        let take = min(numToTake, rhs.he3)
                        self.he3 = self.he3 + take
                        numToTake = numToTake - take
                        break
                    case .niodium:
                        let take = min(numToTake, rhs.he3)
                        self.he3 = self.he3 + take
                        numToTake = numToTake - take
                        break
                    }
                }
            }
        }
    }
}

extension ResourceStack: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.uuid)
    }
    
    static func ==(lhs: ResourceStack, rhs: ResourceStack) -> Bool {
        return lhs.uuid == rhs.uuid
    }
}

extension ResourceStack: CustomStringConvertible {
    public var description: String {
        return "Resource stack with \(self.copper) copper, \(self.he3) He3, \(self.niodium) niodium"
    }
}

extension ResourceStack {
    static func -(lhs: ResourceStack, rhs: ResourceStack) -> ResourceStack {
        var sub = ResourceStack()
        sub.copper = max(lhs.copper - rhs.copper, 0)
        sub.he3 = max(lhs.he3 - rhs.he3, 0)
        sub.niodium = max(lhs.niodium - rhs.niodium, 0)
        return sub
    }
}
