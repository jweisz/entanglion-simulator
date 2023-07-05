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
    let uuid = UUID()
    
    var resourceLimit: Int
    
    var copper: Int = 0
    var he3: Int = 0
    var niodium: Int = 0
    
    init(withLimit limit: Int) {
        self.resourceLimit = limit
    }
    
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
    
    mutating func receive(amount a: ResourceStack) {
        // take as much as we can up to the limit
        // TBD actually we need to let the AI player figure out which resources they want to take
        // so this logic may need to be pushed into Team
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
