//
//  Team.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

import GameplayKit

class Team: NSObject {
    enum Color: String {
        case redBlue
        case yellowGreen
    }
    
    var color: Color
    var shipOne: Spaceship
    var shipTwo: Spaceship
    var engineCards: Set<EngineCard> = []
    var probeCard: EngineCard = EngineCard(.probe)
    var resources: ResourceStack = ResourceStack()
    var eventCards: Set<QuantumEventCard> = []
    var pirateCards: Set<PirateCard> = []
    var quantumComponents: Set<QuantumComponent> = []
    
    /// Returns the name of this team
    var name: String {
        switch self.color {
        case .redBlue:
            return "Rubicon/Mercurial"
        case .yellowGreen:
            return "Yearling/Grenada"
        }
    }
    
    /// Returns the emoji representation for this team
    var emoji: String {
        switch self.color {
        case .redBlue:
            return "🔴🔵"
        case .yellowGreen:
            return "🟡🟢"
        }
    }
    
    init(color: Color, onPlanet planet: Planet) {
        self.color = color
        switch color {
        case .redBlue:
            self.shipOne = Spaceship(color: .red, onPlanet: planet)
            self.shipTwo = Spaceship(color: .blue, onPlanet: planet)
            break
        case .yellowGreen:
            self.shipOne = Spaceship(color: .yellow, onPlanet: planet)
            self.shipTwo = Spaceship(color: .green, onPlanet: planet)
            break
        }
        
        // add the probe card to the hand
        self.engineCards.insert(self.probeCard)
    }
    
    required init(_ model: Team) {
        self.color = model.color
        self.shipOne = model.shipOne
        self.shipTwo = model.shipTwo
        self.engineCards = model.engineCards
        self.probeCard = model.probeCard
        self.resources = model.resources
        self.eventCards = model.eventCards
        self.pirateCards = model.pirateCards
        self.quantumComponents = model.quantumComponents
        
        super.init()
    }
    
    override public var description: String {
        var description = """
Team \(self.name)
    \(self.shipOne.name) is on \(self.shipOne.currentPlanet)
    \(self.shipTwo.name) is on \(self.shipTwo.currentPlanet)
    Engine cards: \(self.engineCards) [\(self.probeCard == nil ? "probe in play" : "probe in hand")]
    Resources: \(self.resources)
    Event cards: \(self.eventCards)
    Pirate cards: \(self.pirateCards)
    Quantum components: \(self.quantumComponents)
"""
        
        return description
    }
}

// MARK: - GKGameModelPlayer

extension Team: GKGameModelPlayer {
    var playerId: Int {
        switch self.color {
        case .redBlue:
            return 0
        case .yellowGreen:
            return 1
        }
    }
}

// MARK: NSCopying

extension Team: NSCopying {
    func copy(with zone: NSZone? = nil) -> Any {
        return type(of:self).init(self)
    }
}

// MARK: - Planet Transitions

extension Team {
    func shipWithOrientation(_ orientation: EngineCardTrack.Orientation) -> Spaceship {
        return (orientation == .top) ? self.shipOne : self.shipTwo
    }
    
    func transition(via card: EngineCard, onShip ship: Spaceship) -> (Planet, Planet) {
        if ship == self.shipOne {
            return self.shipOne.transition(via: card, otherShipPlanet: self.shipTwo.currentPlanet)
        } else if ship == self.shipTwo {
            return self.shipTwo.transition(via: card, otherShipPlanet: self.shipOne.currentPlanet)
        } else {
            fatalError("☠️ attempted transition for ship \(ship) that isn't on this team:\n\(self)")
        }
    }
}
