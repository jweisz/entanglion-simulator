//
//  Resource.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/2/23.
//

import Foundation

// MARK: - Resource

struct Resource {
    enum ResourceType {
        case copper
        case he3
        case niodium
    }
    
    let uuid = UUID()
    let resourceType: ResourceType
    
    init(_ resourceType: ResourceType) {
        self.resourceType = resourceType
    }
}

extension Resource: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.uuid)
    }
    
    static func ==(lhs: Resource, rhs: Resource) -> Bool {
        return lhs.uuid == rhs.uuid
    }
}

extension Resource: CustomStringConvertible {
    public var description: String {
        switch self.resourceType {
        case .copper: return "Copper"
        case .he3: return "He3"
        case .niodium: return "Niodium"
        }
    }
}

// MARK: - ResourceStack

struct ResourceStack {
    let uuid = UUID()
    
    var copper: Int = 0
    var he3: Int = 0
    var niodium: Int = 0
    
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
}
