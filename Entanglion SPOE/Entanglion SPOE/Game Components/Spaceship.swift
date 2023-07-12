//
//  Spaceship.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

class Spaceship: NSObject {
    enum Color: String {
        case red
        case blue
        case green
        case yellow
    }
    
    var color: Color
    var currentPlanet: Planet
    
    /// Returns the name of this spaceship
    var name: String {
        switch self.color {
        case .red:
            return "Rubicon"
        case .blue:
            return "Mercurial"
        case .green:
            return "Grenada"
        case .yellow:
            return "Yearling"
        }
    }
    
    /// Returns the galaxy the spaceship is currently in
    var currentGalaxy: Galaxy {
        return self.currentPlanet.galaxy
    }
    
    init(color: Color, onPlanet planet: Planet) {
        self.color = color
        
        // choose a random planet in Centarious
        self.currentPlanet = planet
    }
    
    override public var description: String {
        return self.name
    }
}

//extension Spaceship: Hashable {
//    func hash(into hasher: inout Hasher) {
//        hasher.combine(self.uuid)
//    }
//
//    static func ==(lhs: Spaceship, rhs: Spaceship) -> Bool {
//        return lhs.uuid == rhs.uuid
//    }
//}

//extension Spaceship: CustomStringConvertible {
//
//}

extension Spaceship {
    func isValidTransition(via card: EngineCard, otherShipPlanet: Planet) -> Bool {
        switch self.currentPlanet {
        case .centariousZero:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                // lead ship is target, support ship is control
                if otherShipPlanet == .centariousOne {
                    // when control is 1, flip the target
                    return true
                } else if otherShipPlanet == .superiousPlus {
                    // entanglement!
                    return true
                } else if otherShipPlanet == .superiousMinus {
                    // entanglement!
                    return true
                } else {
                    // nothing happens
                    return false
                }
            case .swap:
                // flip the two ships
                return true
            case .probe:
                return false
            }
        case .centariousOne:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                // lead ship is target, support ship is control
                if otherShipPlanet == .centariousOne {
                    // when control is 1, flip the target
                    return true
                } else if otherShipPlanet == .superiousPlus {
                    // entanglement!
                    return true
                } else if otherShipPlanet == .superiousMinus {
                    // entanglement!
                    return true
                } else {
                    // nothing happens
                    return false
                }
            case .swap:
                // flip the two ships
                return true
            case .probe:
                return false
            }
        case .superiousPlus:
            switch card.cardType {
            case .x:
                // nothing happens
                return false
            case .h:
                return true
            case .cnot:
                // nothing happens
                return false
            case .swap:
                // flip the two ships
                return true
            case .probe:
                return false
            }
        case .superiousMinus:
            switch card.cardType {
            case .x:
                // nothing happens
                return false
            case .h:
                return true
            case .cnot:
                // nothing happens
                return false
            case .swap:
                // flip the two ships
                return true
            case .probe:
                return false
            }
        case .entanglionPhiPlus:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                // collapse
                return true
            case .swap:
                // nothing happens
                return false
            case .probe:
                return false
            }
        case .entanglionPhiMinus:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                // collapse
                return true
            case .swap:
                // nothing happens
                return false
            case .probe:
                return false
            }
        case .entanglionPsiPlus:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                // collapse
                return true
            case .swap:
                // nothing happens
                return false
            case .probe:
                return false
            }
        case .entanglionPsiMinus:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                // collapse
                return true
            case .swap:
                // nothing happens
                return false
            case .probe:
                return false
            }
        case .entanglionOmegaZero:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                if self.color == .blue || self.color == .yellow {
                    return true
                } else {
                    // nothing happens
                    return false
                }
            case .swap:
                return true
            case .probe:
                return false
            }
        case .entanglionOmegaOne:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                // nothing happens
                return false
            case .swap:
                // nothing happens
                return false
            case .probe:
                return false
            }
        case .entanglionOmegaTwo:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                return true
            case .swap:
                // nothing happens
                return false
            case .probe:
                return false
            }
        case .entanglionOmegaThree:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                if self.color == .blue || self.color == .yellow {
                    // nothing happens
                    return false
                } else {
                    return true
                }
            case .swap:
                return true
            case .probe:
                return false
            }
        }
    }
    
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
                if self.color == .blue || self.color == .yellow {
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
                if self.color == .blue || self.color == .yellow {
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
                if self.color == .blue || self.color == .yellow {
                    return (.entanglionOmegaTwo, .entanglionOmegaTwo)
                } else {
                    return (.entanglionOmegaOne, .entanglionOmegaOne)
                }
            case .h:
                if self.color == .blue || self.color == .yellow {
                    return (.entanglionPhiMinus, .entanglionPhiMinus)
                } else {
                    return (.entanglionPsiPlus, .entanglionPsiPlus)
                }
            case .cnot:
                if self.color == .blue || self.color == .yellow {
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
                if self.color == .blue || self.color == .yellow {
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
                if self.color == .blue || self.color == .yellow {
                    return (.entanglionOmegaZero, .entanglionOmegaZero)
                } else {
                    return (.entanglionOmegaThree, .entanglionOmegaThree)
                }
            case .h:
                return (.entanglionPhiPlus, .entanglionPhiPlus)
            case .cnot:
                if self.color == .blue || self.color == .yellow {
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
                if self.color == .blue || self.color == .yellow {
                    return (.entanglionOmegaOne, .entanglionOmegaOne)
                } else {
                    return (.entanglionOmegaTwo, .entanglionOmegaTwo)
                }
            case .h:
                if self.color == .blue || self.color == .yellow {
                    return (.entanglionPsiPlus, .entanglionPsiPlus)
                } else {
                    return (.entanglionPhiMinus, .entanglionPhiMinus)
                }
            case .cnot:
                if self.color == .blue || self.color == .yellow {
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

extension Spaceship.Color {
    var emoji: String {
        switch self {
        case .red:
            return "🔴"
        case .blue:
            return "🔵"
        case .green:
            return "🟢"
        case .yellow:
            return "🟡"
        }
    }
}
