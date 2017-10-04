//
//  Spaceship.swift
//  Qniverse
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

import GameplayKit

class Spaceship: NSObject {
    enum Color: String {
        case red
        case blue
    }
    
    var color: Color
    var currentPlanet: Planet
    var engineCards: Set<EngineCard> = []
    var mechanicCards: Set<EngineCard> = []
    var eventCards: Set<EventCard> = []
    var quantumComponents: Set<QuantumComponent> = []
    
    /// True if this spaceship invoked Qubit Interconnect this turn;
    /// a Spaceship can only do this once per turn
    var didInterconnectThisTurn: Bool = false
    
    /// Returns the name of this spaceship: Rubicon or Mercurial
    var name: String {
        switch self.color {
        case .red:
            return "Rubicon"
        case .blue:
            return "Mercurial"
        }
    }
    
    /// Returns the galaxy the spaceship is currently in
    var currentGalaxy: Galaxy {
        return self.currentPlanet.galaxy
    }
    
    /// Returns the number of actions allowed during the NAVIGATE phase.
    /// The default is 2. Cooling system will reduce this by 1, Quantum Programming
    /// will increase this by 1.
    var navigateActionsAllowed: Int {
        var numActions: Int = 2
        
        if self.quantumComponents.containsComponent(ofType: .coolingSystem) {
            numActions = numActions - 1
        }
        if self.quantumComponents.containsComponent(ofType: .quantumProgramming) {
            numActions = numActions + 1
        }
        
        return numActions
    }
    
    /// Returns the bias when rolling the Planetary Defense die. When in possession
    /// of quantum error correction, the bias is 1, which increases the value of the
    /// roll by 1.
    var planetaryDefenseDieBias: Int {
        var bias = 0
        
        // quantum error correction: Add 1 to your roll when rolling the Planetary Defense die.
        if self.quantumComponents.containsComponent(ofType: .quantumErrorCorrection) {
            bias = bias + 1
        }
        
        // control infrastructure: The microwave radiation emitted by the control infrastructure makes it easier for your ship to be detected during retrieval missions. Subtract 1 from your roll when rolling the Planetary Defense die.
        if self.quantumComponents.containsComponent(ofType: .controlInfrastructure) {
            bias = bias - 1
        }
        
        return bias
    }
    
    init(color: Color, onPlanet planet: Planet) {
        self.color = color
        
        // choose a random planet in Centarious
        self.currentPlanet = planet
    }
    
    required init(_ model: Spaceship) {
        self.color = model.color
        self.currentPlanet = model.currentPlanet
        self.engineCards = model.engineCards
        self.mechanicCards = model.mechanicCards
        self.eventCards = model.eventCards
        self.quantumComponents = model.quantumComponents
        self.didInterconnectThisTurn = model.didInterconnectThisTurn
        
        super.init()
    }
    
    override public var description: String {
        var description = "\(self.name)\n\tCurrent planet: \(self.currentPlanet)\n\tEngine cards: \(self.engineCards)\n\tQuantum components: \(self.quantumComponents)\n\tEvent cards: \(self.eventCards)"
        
        if self.mechanicCards.count > 0 {
            description = description + "\n\tI have mechanic cards: \(self.mechanicCards)"
        }
        
        if self.didInterconnectThisTurn {
            description = description + "\n\tI did a Qubit Interconnect this turn."
        } else if self.quantumComponents.containsComponent(ofType: .qubitInterconnect) {
            description = description + "\n\tI did not do a Qubit Interconnect this turn."
        }
        
        return description
    }
}

// MARK: - GKGameModelPlayer

extension Spaceship: GKGameModelPlayer {
    var playerId: Int {
        switch self.color {
        case .red:
            return 0
        case .blue:
            return 1
        }
    }
}

// MARK: NSCopying

extension Spaceship: NSCopying {
    func copy(with zone: NSZone? = nil) -> Any {
        return type(of:self).init(self)
    }
}

// MARK: - Planet Transitions

extension Spaceship {
    func transition(via card: EngineCard, otherShipPlanet: Planet) -> (Planet, Planet) {
        switch self.currentPlanet {
        case .centariousZero:
            switch card.cardType {
            case .x:
                return (.centariousOne, otherShipPlanet)
            case .h:
                return (.superiousTwo, otherShipPlanet)
            case .cnot:
                // lead ship is target, support ship is control
                // when control is 1, flip the target
                if otherShipPlanet == .centariousOne {
                    return (.centariousOne, otherShipPlanet)
                } else {
                    // nothing happens
                    return (self.currentPlanet, otherShipPlanet)
                }
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            }
        case .centariousOne:
            switch card.cardType {
            case .x:
                return (.centariousZero, otherShipPlanet)
            case .h:
                return (.superiousThree, otherShipPlanet)
            case .cnot:
                // lead ship is target, support ship is control
                // when control is 1, flip the target
                if otherShipPlanet == .centariousOne {
                    return (.centariousZero, otherShipPlanet)
                } else {
                    // nothing happens
                    return (self.currentPlanet, otherShipPlanet)
                }
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            }
        case .superiousTwo:
            switch card.cardType {
            case .x:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .h:
                return (.centariousZero, otherShipPlanet)
            case .cnot:
                // entanglement!
                if otherShipPlanet == .centariousZero {
                    return (.entanglionFour, .entanglionFour)
                } else if otherShipPlanet == .centariousOne {
                    return (.entanglionSix, .entanglionSix)
                } else {
                    // nothing happens
                    return (self.currentPlanet, otherShipPlanet)
                }
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            }
        case .superiousThree:
            switch card.cardType {
            case .x:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .h:
                return (.centariousOne, otherShipPlanet)
            case .cnot:
                // entanglement!
                if otherShipPlanet == .centariousZero {
                    return (.entanglionFive, .entanglionFive)
                } else if otherShipPlanet == .centariousOne {
                    return (.entanglionSeven, .entanglionSeven)
                } else {
                    // nothing happens
                    return (self.currentPlanet, otherShipPlanet)
                }
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            }
        case .entanglionFour:
            switch card.cardType {
            case .x:
                return (.entanglionSix, .entanglionSix)
            case .h:
                return (.entanglionTen, .entanglionTen)
            case .cnot:
                // collapse
                return (.centariousZero, .superiousTwo)
            case .swap:
                // nothing happens
                return (.entanglionFour, .entanglionFour)
            }
        case .entanglionFive:
            switch card.cardType {
            case .x:
                return (.entanglionSeven, .entanglionSeven)
            case .h:
                if self.color == .blue {
                    return (.entanglionEight, .entanglionEight)
                } else {
                    return (.entanglionNine, .entanglionNine)
                }
            case .cnot:
                // collapse
                return (.centariousZero, .superiousThree)
            case .swap:
                // nothing happens
                return (.entanglionFive, .entanglionFive)
            }
        case .entanglionSix:
            switch card.cardType {
            case .x:
                return (.entanglionFour, .entanglionFour)
            case .h:
                if self.color == .blue {
                    return (.entanglionNine, .entanglionNine)
                } else {
                    return (.entanglionEight, .entanglionEight)
                }
            case .cnot:
                // collapse
                return (.centariousOne, .superiousTwo)
            case .swap:
                // nothing happens
                return (.entanglionSix, .entanglionSix)
            }
        case .entanglionSeven:
            switch card.cardType {
            case .x:
                return (.entanglionFive, .entanglionFive)
            case .h:
                return (.entanglionEleven, .entanglionEleven)
            case .cnot:
                // collapse
                return (.centariousOne, .superiousThree)
            case .swap:
                // nothing happens
                return (.entanglionSeven, .entanglionSeven)
            }
        case .entanglionEight:
            switch card.cardType {
            case .x:
                if self.color == .blue {
                    return (.entanglionTen, .entanglionTen)
                } else {
                    return (.entanglionEleven, .entanglionEleven)
                }
            case .h:
                if self.color == .blue {
                    return (.entanglionFive, .entanglionFive)
                } else {
                    return (.entanglionSix, .entanglionSix)
                }
            case .cnot:
                if self.color == .blue {
                    return (.entanglionTen, .entanglionTen)
                } else {
                    return (.entanglionEight, .entanglionEight)
                }
            case .swap:
                return (.entanglionNine, .entanglionNine)
            }
        case .entanglionNine:
            switch card.cardType {
            case .x:
                if self.color == .blue {
                    return (.entanglionEleven, .entanglionEleven)
                } else {
                    return (.entanglionTen, .entanglionTen)
                }
            case .h:
                if self.color == .blue {
                    return (.entanglionSix, .entanglionSix)
                } else {
                    return (.entanglionFive, .entanglionFive)
                }
            case .cnot:
                if self.color == .red {
                    return (.entanglionTen, .entanglionTen)
                } else {
                    return (.entanglionNine, .entanglionNine)
                }
            case .swap:
                return (.entanglionEight, .entanglionEight)
            }
        case .entanglionTen:
            switch card.cardType {
            case .x:
                if self.color == .blue {
                    return (.entanglionEight, .entanglionEight)
                } else {
                    return (.entanglionNine, .entanglionNine)
                }
            case .h:
                return (.entanglionFour, .entanglionFour)
            case .cnot:
                if self.color == .blue {
                    return (.entanglionEight, .entanglionEight)
                } else {
                    return (.entanglionNine, .entanglionNine)
                }
            case .swap:
                // nothing happens
                return (.entanglionTen, .entanglionTen)
            }
        case .entanglionEleven:
            switch card.cardType {
            case .x:
                if self.color == .blue {
                    return (.entanglionNine, .entanglionNine)
                } else {
                    return (.entanglionEight, .entanglionEight)
                }
            case .h:
                return (.entanglionSeven, .entanglionSeven)
            case .cnot:
                // nothing happens
                return (.entanglionEleven, .entanglionEleven)
            case .swap:
                // nothing happens
                return (.entanglionEleven, .entanglionEleven)
            }
        }
    }
}
