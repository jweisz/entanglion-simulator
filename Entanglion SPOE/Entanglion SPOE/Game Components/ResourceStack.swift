//
//  ResourceStack.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

struct ResourceStack {
    enum ResourceType {
        case copper
        case he3
        case niodium
    }
    
    var copper: Int = 0
    var he3: Int = 0
    var niodium: Int = 0
    
    var count: Int {
        return self.copper + self.he3 + self.niodium
    }
}

extension ResourceStack {
    var possessedResourceTypes: Set<ResourceType> {
        var possessed: Set<ResourceType> = []
        if self.copper > 0 {
            possessed.insert(.copper)
        }
        if self.he3 > 0 {
            possessed.insert(.he3)
        }
        if self.niodium > 0 {
            possessed.insert(.niodium)
        }
        return possessed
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
    
    mutating func pay(amount: Int, withResourcePriorities priorities: [ResourceType]) -> Bool {
        var remaining = amount
        
        if amount > self.count {
            return false
        }
        
        for resource in priorities {
            if remaining > 0 {
                switch resource {
                case .copper:
                    let taken = min(self.copper, remaining)
                    remaining = remaining - taken
                    self.copper = self.copper - taken
                case .he3:
                    let taken = min(self.he3, remaining)
                    remaining = remaining - taken
                    self.he3 = self.he3 - taken
                case .niodium:
                    let taken = min(self.niodium, remaining)
                    remaining = remaining - taken
                    self.niodium = self.niodium - taken
                }
            }
        }
        
        return true
    }
    
    mutating func receive(amount rhs: ResourceStack) {
        self.copper = self.copper + rhs.copper
        self.he3 = self.he3 + rhs.he3
        self.niodium = self.niodium + rhs.niodium
    }
    
    /// Take as many resources from rhs as possible to the given resource limit, subject to the priorities of which resources are most important.
    /// Returns the remainder of the resources not taken.
    @discardableResult
    mutating func saturatingReceive(amount rhs: ResourceStack, toLimit limit: Int, withResourcePriorities priorities: [ResourceType]) -> ResourceStack {
        // take it all
        if self.count + rhs.count < limit {
            self.receive(amount: rhs)
            return ResourceStack()
        } else {
            // take as much as we can subject to the priorities
            var numToTake = limit - self.count
            var remaining = ResourceStack(copper: rhs.copper, he3: rhs.he3, niodium: rhs.niodium)
            while numToTake > 0 {
                for r in priorities {
                    switch r {
                    case .copper:
                        let take = min(numToTake, rhs.copper)
                        self.copper = self.copper + take
                        remaining.copper = remaining.copper - take
                        numToTake = numToTake - take
                        break
                    case .he3:
                        let take = min(numToTake, rhs.he3)
                        self.he3 = self.he3 + take
                        remaining.he3 = remaining.he3 - take
                        numToTake = numToTake - take
                        break
                    case .niodium:
                        let take = min(numToTake, rhs.niodium)
                        self.niodium = self.niodium + take
                        remaining.niodium = remaining.niodium - take
                        numToTake = numToTake - take
                        break
                    }
                }
            }
            
            return remaining
        }
    }
}

extension ResourceStack: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.copper)
        hasher.combine(self.he3)
        hasher.combine(self.niodium)
    }
}

extension ResourceStack: CustomStringConvertible {
    public var description: String {
        return "[\(self.copper) copper, \(self.he3) He3, \(self.niodium) niodium]"
    }
}

extension ResourceStack {
    static func +(lhs: ResourceStack, rhs: ResourceStack) -> ResourceStack {
        var add = ResourceStack()
        add.copper = max(lhs.copper + rhs.copper, 0)
        add.he3 = max(lhs.he3 + rhs.he3, 0)
        add.niodium = max(lhs.niodium + rhs.niodium, 0)
        return add
    }
    
    static func -(lhs: ResourceStack, rhs: ResourceStack) -> ResourceStack {
        var sub = ResourceStack()
        sub.copper = max(lhs.copper - rhs.copper, 0)
        sub.he3 = max(lhs.he3 - rhs.he3, 0)
        sub.niodium = max(lhs.niodium - rhs.niodium, 0)
        return sub
    }
    
    static func ==(lhs: ResourceStack, rhs:ResourceStack) -> Bool {
        return lhs.copper == rhs.copper &&
        lhs.he3 == rhs.he3 &&
        lhs.niodium == rhs.niodium
    }
}
