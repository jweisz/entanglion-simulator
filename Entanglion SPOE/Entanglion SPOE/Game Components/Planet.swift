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
