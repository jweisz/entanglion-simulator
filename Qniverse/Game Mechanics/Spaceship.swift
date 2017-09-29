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
    
    /// Returns the name of this spaceship: Rubicon or Mercurial
    var name: String {
        switch self.color {
        case .red:
            return "Rubicon"
        case .blue:
            return "Mercurial"
        }
    }
    
    /// True if this spaceship is the lead spaceship in the entanglion galaxy; false if this
    /// spaceship is the support spaceship.
    var isLead: Bool = false
    
    /// Returns the galaxy the spaceship is currently in
    var currentGalaxy: Galaxy {
        return self.currentPlanet.galaxy
    }
    
    init(color: Color, withDie die: BinaryDie) {
        self.color = color
        
        // choose a random planet in Centarious
        self.currentPlanet = die.randomPlanet()
    }
    
    required init(_ model: Spaceship) {
        self.color = model.color
        self.currentPlanet = model.currentPlanet
        self.engineCards = model.engineCards
        self.mechanicCards = model.mechanicCards
        self.eventCards = model.eventCards
        self.quantumComponents = model.quantumComponents
        
        self.isLead = model.isLead
        
        super.init()
    }
    
    override public var description: String {
        var description = "\(self.name)\n\tCurrent planet: \(self.currentPlanet)\n\tEngine cards: \(self.engineCards)\n\tQuantum components: \(self.quantumComponents)\n\tEvent cards: \(self.eventCards)"
        
        if self.mechanicCards.count > 0 {
            description = description + "\n\tI have mechanic cards: \(self.mechanicCards)"
        }
        
        if self.isLead {
            description = description + "\n\tI am the lead ship"
        } else {
            description = description + "\n\tI am a support ship"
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
                    return (.entanglionFive, .entanglionFive)
                } else if otherShipPlanet == .centariousOne {
                    return (.entanglionEight, .entanglionEight)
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
                return (.centariousZero, otherShipPlanet)
            case .cnot:
                // entanglement!
                if otherShipPlanet == .centariousZero {
                    return (.entanglionEight, .entanglionEight)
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
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .h:
                if self.isLead {
                    return (.centariousZero, .superiousTwo)
                } else {
                    return (.entanglionFive, .entanglionFive)
                }
            case .cnot:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            }
        case .entanglionFive:
            switch card.cardType {
            case .x:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .h:
                if self.isLead {
                    return (.centariousZero, .centariousZero)
                } else {
                    return (.entanglionFour, .entanglionFour)
                }
            case .cnot:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            }
        case .entanglionSix:
            switch card.cardType {
            case .x:
                if self.isLead {
                    // nothing happens
                    return (self.currentPlanet, otherShipPlanet)
                } else {
                    return (.entanglionFive, .entanglionFive)
                }
            case .h:
                if self.isLead {
                    return (.centariousOne, .centariousZero)
                } else {
                    // nothing happens
                    return (self.currentPlanet, otherShipPlanet)
                }
            case .cnot:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            }
        case .entanglionSeven:
            switch card.cardType {
            case .x:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .h:
                if self.isLead {
                    return (.centariousOne, .centariousZero)
                } else {
                    // nothing happens
                    return (self.currentPlanet, otherShipPlanet)
                }
            case .cnot:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            }
        case .entanglionEight:
            switch card.cardType {
            case .x:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .h:
                if self.isLead {
                    return (.centariousOne, .centariousOne)
                } else {
                    return (.entanglionNine, .entanglionNine)
                }
            case .cnot:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            }
        case .entanglionNine:
            switch card.cardType {
            case .x:
                if self.isLead {
                    // nothing happens
                    return (self.currentPlanet, otherShipPlanet)
                } else {
                    return (.entanglionSeven, .entanglionSeven)
                }
            case .h:
                if self.isLead {
                    return (.centariousOne, .superiousThree)
                } else {
                    return (.entanglionEight, .entanglionEight)
                }
            case .cnot:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            }
        }
    }
}
