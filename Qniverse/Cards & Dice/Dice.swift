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
    
    func roll(withBias bias: Int) -> Int {
        let roll = self.roll()
        let biasedRoll = roll + bias
        if biasedRoll != roll {
            self.logger?.log("🎲 biased the last roll to: \(biasedRoll)")
        }
        return biasedRoll
    }
}

// MARK: - FirstTurnDie

struct FirstTurnDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution.d6()
    var outcomes: [Int] { return [1,2,3,4,5,6] }
    var name: String = "first turn"
    var logger: EventLogger?
}

// MARK: - CentariousDie

struct CentariousDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 2)
    var outcomes: [Int] { return [0,1] }
    var name: String = "centarious"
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

// MARK: - PlanetaryDefenseDie

struct PlanetaryDefenseDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution.d6()
    var outcomes: [Int] { return [1,2,3,4,5,6] }
    var name: String = "orbital defense"
    var logger: EventLogger?
}

// MARK: - PlanetaryDie

/// The `PlanetaryDie` is used to select random planets in Entanglion.
struct EnganglionDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 8)
    var outcomes: [Int] { return [4,5,6,7,8,9,10,11] }
    var name: String = "planetary"
    var logger: EventLogger?
    
    /// Returns a random `Planet` in the Entanglion system. Used for
    /// placing quantum components or choosing planets to teleport
    /// to with Heisenberg.
    func randomPlanet() -> Planet {
        let outcome = self.roll()
        if let planet = Planet(rawValue: outcome) {
            self.logger?.log("🌏 selected planet \(planet)")
            return planet
        } else {
            fatalError("☠️ PlanetaryDie generated an out-of-range planet: \(outcome)")
        }
    }
}
