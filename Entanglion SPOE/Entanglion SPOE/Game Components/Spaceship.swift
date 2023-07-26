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
    func isValidTransition(via card: EngineCard, withOtherShipOn otherPlanet: Planet) -> Bool {
        return self.currentPlanet.isValidTransition(via: card, onShipColor: self.color, withOtherShipOn: otherPlanet)
    }
    
    func transition(via card: EngineCard, withOtherShipOn otherPlanet: Planet) -> (Planet, Planet) {
        return self.currentPlanet.transition(via: card, onShipColor: self.color, withOtherShipOn: otherPlanet)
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
