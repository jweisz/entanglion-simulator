//
//  Dice.swift
//  Qniverse
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

import GameplayKit

// MARK: Die

protocol Die {
    var random: GKRandomDistribution { get }
    var outcomes: [Int] { get }
    var name: String { get }
    func roll() -> Int
    var logger: EventLogger? { get set }
}

extension Die {
    func roll() -> Int {
        // subtract 1 because arrays start at zero, but GKRandomDistrubion nextInt()
        // returns values starting from 1
        let randIdx = self.random.nextInt() - 1
        let outcome = self.outcomes[randIdx]
        self.logger?.log("🎲 rolled the \(self.name) die: \(outcome)")
        return outcome
    }
}

// MARK: - BinaryDie

struct BinaryDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 2)
    var outcomes: [Int] { return [0,1] }
    var name: String = "binary"
    var logger: EventLogger?
    
    /// Returns a random `Planet` in the Centarious system. Used for placing spaceships.
    func randomPlanet() -> Planet {
        let outcome = self.roll()
        if let planet = Planet(rawValue: outcome) {
            self.logger?.log("🌏 selected planet \(planet)")
            return planet
        } else {
            fatalError("☠️ BinaryDie generated an out-of-range planet: \(outcome)")
        }
    }
}

// MARK: - DefenseDie

struct DefenseDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution.d6()
    var outcomes: [Int] { return [1,2,3,4,5,6] }
    var name: String = "defense"
    var logger: EventLogger?
}

// MARK: - PlanetaryDie

struct PlanetaryDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 8)
    var outcomes: [Int] { return [2,3,4,5,6,7,8,9] }
    var name: String = "planetary"
    var logger: EventLogger?
    
    /// Returns a random `Planet` in the Superious or Entanglion systems. Used for
    /// placing quantum components.
    func randomPlanet() -> Planet {
        let outcome = self.roll()
        if let planet = Planet(rawValue: outcome) {
            self.logger?.log("🌏 selected planet \(planet)")
            return planet
        } else {
            fatalError("☠️ PlanetaryDie generated an out-of-range planet: \(outcome)")
        }
    }
    
    /// Returns a random `Planet` in the Entanglion system. Used for the Heisenberg event card.
    func randomEntanglionPlanet() -> Planet {
        var outcome = self.roll()
        while outcome < 4 {
            outcome = self.roll()
        }
        if let planet = Planet(rawValue: outcome) {
            self.logger?.log("🌏 selected planet \(planet) in entanglion")
            return planet
        } else {
            fatalError("☠️ PlanetaryDie generated an out-of-range planet: \(outcome)")
        }
    }
}
