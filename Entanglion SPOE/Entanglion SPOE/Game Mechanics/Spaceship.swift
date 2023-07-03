//
//  Spaceship.swift
//  Entanglion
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
    
    /// Returns the galaxy the spaceship is currently in
    var currentGalaxy: Galaxy {
        return self.currentPlanet.galaxy
    }
    
    /// Returns the bias when rolling the Orbital Defense die. For example, when in possession
    /// of (only) quantum error correction, the bias is 1, which increases the value of the
    /// roll by 1.
    var orbitalDefenseDieBias: Int {
        var bias = 0
        
        // quantum error correction: Add 1 to your roll when rolling the Orbital Defense die.
        if self.quantumComponents.containsComponent(ofType: .quantumErrorCorrection) {
            bias = bias + 1
        }
        
        // control infrastructure: The microwave radiation emitted by the control infrastructure makes it easier for your ship to be detected during retrieval missions. Subtract 1 from your roll when rolling the Orbital Defense die.
        if self.quantumComponents.containsComponent(ofType: .controlInfrastructure) {
            bias = bias - 1
        }
        
        return bias
    }
    
    /// Returns the bias when rolling the Probe die. This is always the same as `orbitalDefenseDieBias`.
    var probeDieBias: Int {
        return self.orbitalDefenseDieBias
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
        
        super.init()
    }
    
    override public var description: String {
        var description = "\(self.name)\n\tCurrent planet: \(self.currentPlanet)\n\tEngine cards: \(self.engineCards)\n\tQuantum components: \(self.quantumComponents)\n\tEvent cards: \(self.eventCards)"
        
        if self.mechanicCards.count > 0 {
            description = description + "\n\tI have mechanic cards: \(self.mechanicCards)"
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
                return (.superiousPlus, otherShipPlanet)
            case .cnot:
                // lead ship is target, support ship is control
                if otherShipPlanet == .centariousOne {
                    // when control is 1, flip the target
                    return (.centariousOne, otherShipPlanet)
                } else if otherShipPlanet == .superiousPlus {
                    // entanglement!
                    return (.entanglionPhiPlus, .entanglionPhiPlus)
                } else if otherShipPlanet == .superiousMinus {
                    // entanglement!
                    return (.entanglionPhiMinus, .entanglionPhiMinus)
                } else {
                    // nothing happens
                    return (self.currentPlanet, otherShipPlanet)
                }
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .centariousOne:
            switch card.cardType {
            case .x:
                return (.centariousZero, otherShipPlanet)
            case .h:
                return (.superiousMinus, otherShipPlanet)
            case .cnot:
                // lead ship is target, support ship is control
                if otherShipPlanet == .centariousOne {
                    // when control is 1, flip the target
                    return (.centariousZero, otherShipPlanet)
                } else if otherShipPlanet == .superiousPlus {
                    // entanglement!
                    return (.entanglionPsiPlus, .entanglionPsiPlus)
                } else if otherShipPlanet == .superiousMinus {
                    // entanglement!
                    return (.entanglionPsiMinus, .entanglionPsiMinus)
                } else {
                    // nothing happens
                    return (self.currentPlanet, otherShipPlanet)
                }
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .superiousPlus:
            switch card.cardType {
            case .x:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .h:
                return (.centariousZero, otherShipPlanet)
            case .cnot:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .superiousMinus:
            switch card.cardType {
            case .x:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .h:
                return (.centariousOne, otherShipPlanet)
            case .cnot:
                // nothing happens
                return (self.currentPlanet, otherShipPlanet)
            case .swap:
                // flip the two ships
                return (otherShipPlanet, self.currentPlanet)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .entanglionPhiPlus:
            switch card.cardType {
            case .x:
                return (.entanglionPsiPlus, .entanglionPsiPlus)
            case .h:
                return (.entanglionOmegaTwo, .entanglionOmegaTwo)
            case .cnot:
                // collapse
                return (.centariousZero, .superiousPlus)
            case .swap:
                // nothing happens
                return (.entanglionPhiPlus, .entanglionPhiPlus)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .entanglionPhiMinus:
            switch card.cardType {
            case .x:
                return (.entanglionPsiMinus, .entanglionPsiMinus)
            case .h:
                if self.color == .blue {
                    return (.entanglionOmegaZero, .entanglionOmegaZero)
                } else {
                    return (.entanglionOmegaThree, .entanglionOmegaThree)
                }
            case .cnot:
                // collapse
                return (.centariousZero, .superiousMinus)
            case .swap:
                // nothing happens
                return (.entanglionPhiMinus, .entanglionPhiMinus)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .entanglionPsiPlus:
            switch card.cardType {
            case .x:
                return (.entanglionPhiPlus, .entanglionPhiPlus)
            case .h:
                if self.color == .blue {
                    return (.entanglionOmegaThree, .entanglionOmegaThree)
                } else {
                    return (.entanglionOmegaZero, .entanglionOmegaZero)
                }
            case .cnot:
                // collapse
                return (.centariousOne, .superiousPlus)
            case .swap:
                // nothing happens
                return (.entanglionPsiPlus, .entanglionPsiPlus)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .entanglionPsiMinus:
            switch card.cardType {
            case .x:
                return (.entanglionPhiMinus, .entanglionPhiMinus)
            case .h:
                return (.entanglionOmegaOne, .entanglionOmegaOne)
            case .cnot:
                // collapse
                return (.centariousOne, .superiousMinus)
            case .swap:
                // nothing happens
                return (.entanglionPsiMinus, .entanglionPsiMinus)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .entanglionOmegaZero:
            switch card.cardType {
            case .x:
                if self.color == .blue {
                    return (.entanglionOmegaTwo, .entanglionOmegaTwo)
                } else {
                    return (.entanglionOmegaOne, .entanglionOmegaOne)
                }
            case .h:
                if self.color == .blue {
                    return (.entanglionPhiMinus, .entanglionPhiMinus)
                } else {
                    return (.entanglionPsiPlus, .entanglionPsiPlus)
                }
            case .cnot:
                if self.color == .blue {
                    return (.entanglionOmegaTwo, .entanglionOmegaTwo)
                } else {
                    // nothing happens
                    return (.entanglionOmegaZero, .entanglionOmegaZero)
                }
            case .swap:
                return (.entanglionOmegaThree, .entanglionOmegaThree)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .entanglionOmegaOne:
            switch card.cardType {
            case .x:
                if self.color == .blue {
                    return (.entanglionOmegaThree, .entanglionOmegaThree)
                } else {
                    return (.entanglionOmegaZero, .entanglionOmegaZero)
                }
            case .h:
                return (.entanglionPsiMinus, .entanglionPsiMinus)
            case .cnot:
                // nothing happens
                return (.entanglionOmegaOne, .entanglionOmegaOne)
            case .swap:
                // nothing happens
                return (.entanglionOmegaOne, .entanglionOmegaOne)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .entanglionOmegaTwo:
            switch card.cardType {
            case .x:
                if self.color == .blue {
                    return (.entanglionOmegaZero, .entanglionOmegaZero)
                } else {
                    return (.entanglionOmegaThree, .entanglionOmegaThree)
                }
            case .h:
                return (.entanglionPhiPlus, .entanglionPhiPlus)
            case .cnot:
                if self.color == .blue {
                    return (.entanglionOmegaZero, .entanglionOmegaZero)
                } else {
                    return (.entanglionOmegaThree, .entanglionOmegaThree)
                }
            case .swap:
                // nothing happens
                return (.entanglionOmegaTwo, .entanglionOmegaTwo)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .entanglionOmegaThree:
            switch card.cardType {
            case .x:
                if self.color == .blue {
                    return (.entanglionOmegaOne, .entanglionOmegaOne)
                } else {
                    return (.entanglionOmegaTwo, .entanglionOmegaTwo)
                }
            case .h:
                if self.color == .blue {
                    return (.entanglionPsiPlus, .entanglionPsiPlus)
                } else {
                    return (.entanglionPhiMinus, .entanglionPhiMinus)
                }
            case .cnot:
                if self.color == .blue {
                    // nothing happens
                    return (.entanglionOmegaThree, .entanglionOmegaThree)
                } else {
                    return (.entanglionOmegaTwo, .entanglionOmegaTwo)
                }
            case .swap:
                return (.entanglionOmegaZero, .entanglionOmegaZero)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        }
    }
}
