//
//  Dice.swift
//  Entanglion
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
    var isOptimistic: Bool { get set }
}

extension Die {
    func roll() -> Int {
        // if this is an optimistic die (used when simulating games), give the best outcome
        // we do this to bias the AI into thinking that they will win every die roll
        if self.isOptimistic {
            guard let outcome = self.outcomes.last else {
                fatalError("☠️ \(self.name) die has no last outcome")
            }
            self.logger?.log("🎲 optimistically rolled the \(self.name) die: \(outcome)")
            return outcome
        }
        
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

/// The `FirstTurnDie` is used to determine which player goes first. It is
/// referred to as the Entanglion die in the game rules. Note that this is a d6
/// whereas the Entanglion die is a d8; this difference doesn't really matter
/// for purposes of determining the first player.
struct FirstTurnDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution.d6()
    var outcomes: [Int] { return [1,2,3,4,5,6] }
    var name: String = "first turn"
    var logger: EventLogger?
    var isOptimistic: Bool = false
}

// MARK: - CentariousDie

/// The `CentariousDie` is used to select random planets in Centarious. It is
/// referred to as the Centarious die in the game rules.
struct CentariousDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 2)
    var outcomes: [Int] { return [0,1] }
    var name: String = "centarious"
    var logger: EventLogger?
    var isOptimistic: Bool = false
    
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

// MARK: - OrbitalDefenseDie

/// The `OrbitalDefenseDie` is used to determine the result when encountering
/// ortibal defenses. It is referred to as the Entanglion die in the game rules,
/// but is defined separately here to add flexibility when running game simultations
/// with new configurations.
struct OrbitalDefenseDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 8)
    var outcomes: [Int] { return [1,2,3,4,5,6,7,8] }
//    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 12)
//    var outcomes: [Int] { return [1,2,3,4,5,6,7,8,9,10,11,12] }
    var name: String = "orbital defense"
    var logger: EventLogger?
    var isOptimistic: Bool = false
}

// MARK: - GroundDefenseDie

/// The `GroundDefenseDie` is used to determine the result when retrieving a quantum
/// component. It is referred to as the Entanglion die in the game rules,
/// but is defined separately here to add flexibility when running game simultations
/// with new configurations.
struct GroundDefenseDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 8)
    var outcomes: [Int] { return [1,2,3,4,5,6,7,8] }
//    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 12)
//    var outcomes: [Int] { return [1,2,3,4,5,6,7,8,9,10,11,12] }
    var name: String = "ground defense"
    var logger: EventLogger?
    var isOptimistic: Bool = false
}

// MARK: - EnganglionDie

/// The `EnganglionDie` is used to select random planets in Entanglion. It is referred
/// to as the Entanglion die in the game rules.
struct EnganglionDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 8)
    var outcomes: [Int] { return [4,5,6,7,8,9,10,11] }
    var name: String = "planetary"
    var logger: EventLogger?
    var isOptimistic: Bool = false
    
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

// MARK: - ProbeDie

/// The `ProbeDie` is used to determine if the spaceships were detected by an Entanglion Probe.
/// It is referred to as the Entanglion die in the game rules.
struct ProbeDie: Die {
    let random: GKRandomDistribution = GKRandomDistribution(forDieWithSideCount: 8)
    var outcomes: [Int] { return [1,2,3,4,5,6,7,8] }
    var name: String = "probe"
    var logger: EventLogger?
    var isOptimistic: Bool = false
}
