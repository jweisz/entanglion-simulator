//
//  Planet.swift
//  Qniverse
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

enum Galaxy: Int {
    case centarious
    case superious
    case entanglion
}

enum Planet: Int {
    case centariousZero
    case centariousOne
    case superiousTwo
    case superiousThree
    case entanglionFour
    case entanglionFive
    case entanglionSix
    case entanglionSeven
    case entanglionEight
    case entanglionNine
    case entanglionTen
    case entanglionEleven
}

extension Planet {
    static var allPlanets: [Planet] {
        return [
            .centariousZero,
            .centariousOne,
            .superiousTwo,
            .superiousThree,
            .entanglionFour,
            .entanglionFive,
            .entanglionSix,
            .entanglionSeven,
            .entanglionEight,
            .entanglionNine,
            .entanglionTen,
            .entanglionEleven
        ]
    }
    
    static var planetsWithComponents: [Planet] {
        return [
            .entanglionFour,
            .entanglionFive,
            .entanglionSix,
            .entanglionSeven,
            .entanglionEight,
            .entanglionNine,
            .entanglionTen,
            .entanglionEleven
        ]
    }
    
    var galaxy: Galaxy {
        switch self {
        case .centariousZero, .centariousOne:
            return .centarious
        case .superiousTwo, .superiousThree:
            return .superious
        case .entanglionFour, .entanglionFive,
             .entanglionSix, .entanglionSeven,
             .entanglionEight, .entanglionNine,
             .entanglionTen, .entanglionEleven:
            return .entanglion
        }
    }
}

extension Planet: CustomStringConvertible {
    public var description: String {
        switch self {
        case .centariousZero: return "Centarious Zero"
        case .centariousOne: return "Centarious One"
        case .superiousTwo: return "Superious Two"
        case .superiousThree: return "Superious Three"
        case .entanglionFour: return "Entanglion Four"
        case .entanglionFive: return "Entanglion Five"
        case .entanglionSix: return "Entanglion Six"
        case .entanglionSeven: return "Entanglion Seven"
        case .entanglionEight: return "Entanglion Eight"
        case .entanglionNine: return "Entanglion Nine"
        case .entanglionTen: return "Entanglion Ten"
        case .entanglionEleven: return "Entanglion Eleven"
        }
    }
}
