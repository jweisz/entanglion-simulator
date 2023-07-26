//
//  Planet.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

enum Galaxy: Int, CaseIterable {
    case centarious
    case superious
    case entanglion
}

enum Planet: Int, CaseIterable {
    case centariousZero
    case centariousOne
    case superiousPlus
    case superiousMinus
    case entanglionPhiPlus
    case entanglionPhiMinus
    case entanglionPsiPlus
    case entanglionPsiMinus
    case entanglionOmegaZero
    case entanglionOmegaOne
    case entanglionOmegaTwo
    case entanglionOmegaThree
}

extension Planet {
    static var allPlanets: [Planet] {
        return [
            .centariousZero,
            .centariousOne,
            .superiousPlus,
            .superiousMinus,
            .entanglionPhiPlus,
            .entanglionPhiMinus,
            .entanglionPsiPlus,
            .entanglionPsiMinus,
            .entanglionOmegaZero,
            .entanglionOmegaOne,
            .entanglionOmegaTwo,
            .entanglionOmegaThree
        ]
    }
    
    static var entanglionPlanets: [Planet] {
        return [
            .entanglionPhiPlus,
            .entanglionPhiMinus,
            .entanglionPsiPlus,
            .entanglionPsiMinus,
            .entanglionOmegaZero,
            .entanglionOmegaOne,
            .entanglionOmegaTwo,
            .entanglionOmegaThree
        ]
    }
    
    var galaxy: Galaxy {
        switch self {
        case .centariousZero, .centariousOne:
            return .centarious
        case .superiousPlus, .superiousMinus:
            return .superious
        case .entanglionPhiPlus, .entanglionPhiMinus,
             .entanglionPsiPlus, .entanglionPsiMinus,
             .entanglionOmegaZero, .entanglionOmegaOne,
             .entanglionOmegaTwo, .entanglionOmegaThree:
            return .entanglion
        }
    }
}

extension Planet: CustomStringConvertible {
    public var description: String {
        switch self {
        case .centariousZero: return "Centarious Zero"
        case .centariousOne: return "Centarious One"
        case .superiousPlus: return "Superious Plus"
        case .superiousMinus: return "Superious Minus"
        case .entanglionPhiPlus: return "Entanglion Phi+"
        case .entanglionPhiMinus: return "Entanglion Phi-"
        case .entanglionPsiPlus: return "Entanglion Psi+"
        case .entanglionPsiMinus: return "Entanglion Psi-"
        case .entanglionOmegaZero: return "Entanglion Omega 0"
        case .entanglionOmegaOne: return "Entanglion Omega 1"
        case .entanglionOmegaTwo: return "Entanglion Omega 2"
        case .entanglionOmegaThree: return "Entanglion Omega 3"
        }
    }
}

extension Planet {
    func isValidTransition(via card: EngineCard, onShipColor color: Spaceship.Color, withOtherShipOn otherPlanet: Planet) -> Bool {
        switch self {
        case .centariousZero:
            switch card.cardType {
            case .x:
                return true
            case .h:
                return true
            case .cnot:
                // lead ship is target, support ship is control
                if otherPlanet == .centariousOne {
                    // when control is 1, flip the target
                    return true
                } else if otherPlanet == .superiousPlus {
                    // entanglement!
                    return true
                } else if otherPlanet == .superiousMinus {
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
                if otherPlanet == .centariousOne {
                    // when control is 1, flip the target
                    return true
                } else if otherPlanet == .superiousPlus {
                    // entanglement!
                    return true
                } else if otherPlanet == .superiousMinus {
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
                if color == .blue || color == .yellow {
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
                if color == .blue || color == .yellow {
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
    
    func transition(via card: EngineCard, onShipColor color: Spaceship.Color, withOtherShipOn otherPlanet: Planet) -> (Planet, Planet) {
        switch self {
        case .centariousZero:
            switch card.cardType {
            case .x:
                return (.centariousOne, otherPlanet)
            case .h:
                return (.superiousPlus, otherPlanet)
            case .cnot:
                // lead ship is target, support ship is control
                if otherPlanet == .centariousOne {
                    // when control is 1, flip the target
                    return (.centariousOne, otherPlanet)
                } else if otherPlanet == .superiousPlus {
                    // entanglement!
                    return (.entanglionPhiPlus, .entanglionPhiPlus)
                } else if otherPlanet == .superiousMinus {
                    // entanglement!
                    return (.entanglionPhiMinus, .entanglionPhiMinus)
                } else {
                    // nothing happens
                    return (self, otherPlanet)
                }
            case .swap:
                // flip the two ships
                return (otherPlanet, self)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .centariousOne:
            switch card.cardType {
            case .x:
                return (.centariousZero, otherPlanet)
            case .h:
                return (.superiousMinus, otherPlanet)
            case .cnot:
                // lead ship is target, support ship is control
                if otherPlanet == .centariousOne {
                    // when control is 1, flip the target
                    return (.centariousZero, otherPlanet)
                } else if otherPlanet == .superiousPlus {
                    // entanglement!
                    return (.entanglionPsiPlus, .entanglionPsiPlus)
                } else if otherPlanet == .superiousMinus {
                    // entanglement!
                    return (.entanglionPsiMinus, .entanglionPsiMinus)
                } else {
                    // nothing happens
                    return (self, otherPlanet)
                }
            case .swap:
                // flip the two ships
                return (otherPlanet, self)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .superiousPlus:
            switch card.cardType {
            case .x:
                // nothing happens
                return (self, otherPlanet)
            case .h:
                return (.centariousZero, otherPlanet)
            case .cnot:
                // nothing happens
                return (self, otherPlanet)
            case .swap:
                // flip the two ships
                return (otherPlanet, self)
            case .probe:
                fatalError("☠️ should not have a PROBE card to navigate with")
            }
        case .superiousMinus:
            switch card.cardType {
            case .x:
                // nothing happens
                return (self, otherPlanet)
            case .h:
                return (.centariousOne, otherPlanet)
            case .cnot:
                // nothing happens
                return (self, otherPlanet)
            case .swap:
                // flip the two ships
                return (otherPlanet, self)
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
                if color == .blue || color == .yellow {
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
                if color == .blue || color == .yellow {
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
                if color == .blue || color == .yellow {
                    return (.entanglionOmegaTwo, .entanglionOmegaTwo)
                } else {
                    return (.entanglionOmegaOne, .entanglionOmegaOne)
                }
            case .h:
                if color == .blue || color == .yellow {
                    return (.entanglionPhiMinus, .entanglionPhiMinus)
                } else {
                    return (.entanglionPsiPlus, .entanglionPsiPlus)
                }
            case .cnot:
                if color == .blue || color == .yellow {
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
                if color == .blue || color == .yellow {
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
                if color == .blue || color == .yellow {
                    return (.entanglionOmegaZero, .entanglionOmegaZero)
                } else {
                    return (.entanglionOmegaThree, .entanglionOmegaThree)
                }
            case .h:
                return (.entanglionPhiPlus, .entanglionPhiPlus)
            case .cnot:
                if color == .blue || color == .yellow {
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
                if color == .blue || color == .yellow {
                    return (.entanglionOmegaOne, .entanglionOmegaOne)
                } else {
                    return (.entanglionOmegaTwo, .entanglionOmegaTwo)
                }
            case .h:
                if color == .blue || color == .yellow {
                    return (.entanglionPsiPlus, .entanglionPsiPlus)
                } else {
                    return (.entanglionPhiMinus, .entanglionPhiMinus)
                }
            case .cnot:
                if color == .blue || color == .yellow {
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
