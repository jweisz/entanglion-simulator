//
//  Cards.swift
//  Qniverse
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

import GameplayKit

// MARK: Card

protocol Card {
    var uuid: UUID { get }
}

// MARK: - CardStack

protocol CardStack: CustomStringConvertible {
    associatedtype CardType: Card
    
    var cards: [CardType] { get set }
    var discardPile: [CardType] { get set }
    
    mutating func draw() -> CardType
    mutating func discard(card: CardType)
    mutating func shuffle()
    
    var logger: EventLogger? { get set }
}

extension CardStack {
    mutating func draw() -> CardType {
        if self.cards.count == 0 {
            self.shuffle()
        }
        
        let first = cards.remove(at: 0)
        return first
    }
    
    mutating func discard(card: CardType) {
        self.discardPile.append(card)
    }
    
    /// Moves any discarded cards back into the stack and then shuffles the stack.
    mutating func shuffle() {
        // put discarded cards back into the deck
        self.cards.append(contentsOf: self.discardPile)
        self.discardPile.removeAll()
        
        // shuffle the deck
        self.cards.shuffle()
    }
    
    public var description: String {
        let stackType = String(describing: type(of: self))
        return "\(stackType) has \(self.cards.count) cards and \(self.discardPile.count) discarded cards"
    }
}

// MARK: - Engine Cards

struct EngineCard: Card {
    enum CardType {
        case cnot
        case h
        case swap
        case x
    }
    
    let uuid = UUID()
    var cardType: CardType
    
    init(_ cardType: CardType) {
        self.cardType = cardType
    }
}

extension EngineCard: Hashable {
    var hashValue: Int {
        return self.uuid.hashValue
    }
    
    static func ==(lhs: EngineCard, rhs: EngineCard) -> Bool {
        return lhs.uuid == rhs.uuid
    }
}

extension EngineCard: CustomStringConvertible {
    public var description: String {
        switch self.cardType {
        case .cnot: return "CNOT"
        case .h: return "H"
        case .swap: return "SWAP"
        case .x: return "X"
        }
    }
}

struct EngineCardStack: CardStack {
    var cards: [EngineCard] = []
    var discardPile: [EngineCard] = []
    var logger: EventLogger?
    
    init() {
        // 8 H cards
        for _ in 0..<8 {
            self.cards.append(EngineCard(.h))
        }
        
        // 7 CNOT cards
        for _ in 0..<7 {
            self.cards.append(EngineCard(.cnot))
        }
        
        // 5 X cards
        for _ in 0..<5 {
            self.cards.append(EngineCard(.x))
        }
        
        // 4 SWAP cards
        for _ in 0..<4 {
            self.cards.append(EngineCard(.swap))
        }
        
        // shuffle
        self.shuffle()
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
        self.logger?.log("🃏 shuffling engine cards")
    }
}

// MARK: - Planetary Defense Cards

struct PlanetaryDefenseCard: Card {
    enum CardType {
        case orbital
        case ground
    }
    
    let uuid = UUID()
    var cardType: CardType
    
    init(_ cardType: CardType) {
        self.cardType = cardType
    }
}

extension PlanetaryDefenseCard: Hashable {
    var hashValue: Int {
        return self.uuid.hashValue
    }
    
    static func ==(lhs: PlanetaryDefenseCard, rhs: PlanetaryDefenseCard) -> Bool {
        return lhs.uuid == rhs.uuid
    }
}

struct PlanetaryDefenseStack: CardStack {
    var cards: [PlanetaryDefenseCard] = []
    var discardPile: [PlanetaryDefenseCard] = []
    var logger: EventLogger?
    
    init() {
        // 2 orbital defense cards
        for _ in 0..<2 {
            self.cards.append(PlanetaryDefenseCard(.orbital))
        }
        
        // 4 ground defense cards
        for _ in 0..<4 {
            self.cards.append(PlanetaryDefenseCard(.ground))
        }
        
        // shuffle
        self.shuffle()
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
        self.logger?.log("🃏 shuffling planetary defense cards")
    }
    
    mutating func draw() -> PlanetaryDefenseCard {
        // shuffle the deck and draw the first card
        self.shuffle()
        
        guard let first = cards.first else {
            fatalError("☠️ there are no cards present in the PlanetaryDefenseStack")
        }
        
        return first
    }
}

// MARK: - Event Cards

struct EventCard: Card {
    enum CardType {
        case quantumTunnel
        case waveFunctionCollapse
        case bitFlipError
        case quantumExchange
        case heisenberg
        case spookyAction
        case theMechanic
        case quantumShuffle
    }
    
    let uuid = UUID()
    let cardType: CardType
    
    init(_ cardType: CardType) {
        self.cardType = cardType
    }
}

extension EventCard: Hashable {
    var hashValue: Int {
        return self.uuid.hashValue
    }
    
    static func ==(lhs: EventCard, rhs: EventCard) -> Bool {
        return lhs.uuid == rhs.uuid
    }
}

extension EventCard: CustomStringConvertible {
    public var description: String {
        switch self.cardType {
        case .bitFlipError: return "Bit Flip Error"
        case .heisenberg: return "Heisenberg"
        case .quantumExchange: return "Quantum Exchange"
        case .quantumShuffle: return "Quantum Shuffle"
        case .quantumTunnel: return "Quantum Tunnel"
        case .spookyAction: return "Spooky Action"
        case .theMechanic: return "The Mechanic"
        case .waveFunctionCollapse: return "Wave Function Collapse"
        }
    }
}

struct EventCardStack: CardStack {
    var cards: [EventCard] = []
    var discardPile: [EventCard] = []
    var logger: EventLogger?
    
    let shuffleCard = EventCard(.quantumShuffle)
    
    init() {
        self.cards.append(EventCard(.quantumTunnel))
        self.cards.append(EventCard(.waveFunctionCollapse))
        self.cards.append(EventCard(.bitFlipError))
        self.cards.append(EventCard(.quantumExchange))
        self.cards.append(EventCard(.heisenberg))
        self.cards.append(EventCard(.spookyAction))
        self.cards.append(EventCard(.theMechanic))
        
        // shuffle will both add the cards and shuffle the deck
        self.shuffle()
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
        self.logger?.log("🃏 shuffling event cards")
    }
    
    mutating func shuffle() {
        // put discarded cards back into the deck
        self.cards.append(contentsOf: self.discardPile)
        self.discardPile.removeAll()
        
        // remove quantum shuffle if it's in there
        if let index = self.cards.index(of: self.shuffleCard) {
            self.cards.remove(at: index)
        }
        
        // shuffle the deck
        self.cards.shuffle()
        
        // insert the quantum shuffle 3 from the end
        self.cards.insert(self.shuffleCard, at: self.cards.count - 3)
    }
}

extension Set where Element == EventCard {
    func containsCard(ofType cardType: EventCard.CardType) -> Bool {
        for card in self {
            if card.cardType == cardType {
                return true
            }
        }
        return false
    }
}
