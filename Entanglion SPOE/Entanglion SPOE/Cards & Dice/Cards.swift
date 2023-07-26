//
//  Cards.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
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
    mutating func discard(_ card: CardType)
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
    
    mutating func discard(_ card: CardType) {
        if self.discardPile.contains(where: { $0.uuid == card.uuid }) {
            fatalError("☠️ attempt to discard an already-discarded card")
        }
        for c in self.discardPile {
            if c.uuid == card.uuid {
                fatalError("☠️ attempt 2 to discard an already-discarded card")
            }
        }
        
        self.discardPile.append(card)
    }
    
    mutating func discardAll(_ cards: [CardType]) {
        for c in cards {
            self.discard(c)
        }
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
        return "\(stackType) has \(self.cards.count) cards and \(self.discardPile.count) discarded cards\n"
    }
}

//extension CardStack {
//    /// Check that all the cards in the CardStack have a unique UUID
//    func sanityCheck() {
//        print("TOP OF SANITY CHECK")
//        print("cards: \(self.cards)")
//        print("discard: \(self.discardPile)")
//
//        // make sure all the cards are unique
//        var uuids: Set<UUID> = []
//        for card in self.cards {
//            if uuids.contains(card.uuid) {
//                fatalError("☠️ found a card \(card) with a duplicate UUID to the EngineCardStack: \(card.uuid)")
//            }
//            uuids.insert(card.uuid)
//        }
//        for card in self.discardPile {
//            if uuids.contains(card.uuid) {
//                fatalError("☠️ found a discarded card \(card) with a duplicate UUID as another card in the  EngineCardStack: \(card.uuid)")
//            }
//        }
//        print("sanity check found these cards: \(uuids)")
//    }
//}

// MARK: - Engine Cards

struct EngineCard: Card {
    enum CardType: CaseIterable {
        case cnot
        case h
        case swap
        case x
        case probe
    }
    
    let uuid = UUID()
    var cardType: CardType
    
    init(_ cardType: CardType) {
        self.cardType = cardType
    }
}

extension EngineCard: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.uuid)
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
        case .probe: return "PROBE"
        }
    }
}

struct EngineCardStack: CardStack {
    var cards: [EngineCard] = []
    var discardPile: [EngineCard] = []
    var logger: EventLogger?
    
    init() {
        // 8 H cards
        for _ in 0..<GameConstants.NUM_H_CARDS {
            self.cards.append(EngineCard(.h))
        }
        
        // 7 CNOT cards
        for _ in 0..<GameConstants.NUM_CNOT_CARDS {
            self.cards.append(EngineCard(.cnot))
        }
        
        // 5 X cards
        for _ in 0..<GameConstants.NUM_X_CARDS {
            self.cards.append(EngineCard(.x))
        }
        
        // 3 SWAP cards
        for _ in 0..<GameConstants.NUM_SWAP_CARDS {
            self.cards.append(EngineCard(.swap))
        }
        
        // 1 PROBE
        self.cards.append(EngineCard(.probe))
        
        // shuffle
        self.shuffle()
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
        self.logger?.log("🃏 shuffling engine cards")
    }
}

// MARK: - Quantum Event Cards

struct QuantumEventCard: Card {
    enum CardType: CaseIterable {
        case abundance
        case alchemist
        case blackHole
        case colorBlindness
        case defection
        case disruptiveSabotage
        case hardBargain
        case homingWarp
        case prosperity
        case quantumBoost
        case quantumInterference
        case quantumNoise
        case quantumTeleporter
        case rivalTransmogrification
        case shuttlecraft
        case spy
        case teleport
        case theMechanic
        case tractorBeam
        case wormhole
    }
    
    let uuid = UUID()
    let cardType: CardType
    
    init(_ cardType: CardType) {
        self.cardType = cardType
    }
}

extension QuantumEventCard {
    func isPlayable(inTurnPhase phase: TurnPhase) -> Bool {
        // TODO
        return true
    }
}

extension QuantumEventCard: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.uuid)
    }
    
    static func ==(lhs: QuantumEventCard, rhs: QuantumEventCard) -> Bool {
        return lhs.uuid == rhs.uuid
    }
}

extension QuantumEventCard: CustomStringConvertible {
    public var description: String {
        switch self.cardType {
        case .abundance: return "Abundance"
        case .alchemist: return "Alchemist"
        case .blackHole: return "Black Hole"
        case .colorBlindness: return "Color Blindness"
        case .defection: return "Defection"
        case .disruptiveSabotage: return "Disruptive Sabotage"
        case .hardBargain: return "Hard Bargain"
        case .homingWarp: return "Homing Warp"
        case .prosperity: return "Prosperity"
        case .quantumBoost: return "Quantum Boost"
        case .quantumInterference: return "Quantum Interference"
        case .quantumNoise: return "Quantum Noise"
        case .quantumTeleporter: return "Quantum Teleporter"
        case .rivalTransmogrification: return "Rival Transmogrification"
        case .shuttlecraft: return "Shuttlecraft"
        case .spy: return "Spy"
        case .teleport: return "Teleport"
        case .theMechanic: return "The Mechanic"
        case .tractorBeam: return "Tractor Beam"
        case .wormhole: return "Wormhole"
        }
    }
}

struct QuantumEventCardStack: CardStack {
    var cards: [QuantumEventCard] = []
    var discardPile: [QuantumEventCard] = []
    var logger: EventLogger?
    
    init() {
        // add two of each quantum event to the stack
        for c in QuantumEventCard.CardType.allCases {
            self.cards.append(QuantumEventCard(c))
        }
        
        // shuffle will both add the cards and shuffle the deck
        self.shuffle()
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
        self.logger?.log("🃏 shuffling quantum event cards")
    }
    
    mutating func shuffle() {
        // put discarded cards back into the deck
        self.cards.append(contentsOf: self.discardPile)
        self.discardPile.removeAll()
        
        // shuffle the deck
        self.cards.shuffle()
    }
}

extension Set where Element == QuantumEventCard {
    func containsCard(ofType cardType: QuantumEventCard.CardType) -> Bool {
        for card in self {
            if card.cardType == cardType {
                return true
            }
        }
        return false
    }
}

// MARK: - Pirate Cards

struct PirateCard: Card {
    enum CardType: CaseIterable {
        case uppityTheMercinary
        case strangiattoTheScientist
        case charmingTheEngineer
        case tiptopTheThief
        case downdownTheMiner
        case novaTheNavigator
        case mariaTheMerchant
        case umbraTheUnstable
    }
    
    let uuid = UUID()
    var cardType: CardType
    
    init(_ cardType: CardType) {
        self.cardType = cardType
    }
}

extension PirateCard: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.uuid)
    }
    
    static func ==(lhs: PirateCard, rhs: PirateCard) -> Bool {
        return lhs.uuid == rhs.uuid
    }
}

extension PirateCard: CustomStringConvertible {
    public var description: String {
        switch self.cardType {
        case .uppityTheMercinary: return "Uppity the Mercinary"
        case .strangiattoTheScientist: return "Strangiatto the Scientist"
        case .charmingTheEngineer: return "Charming the Engineer"
        case .tiptopTheThief: return "Tiptop the Thief"
        case .downdownTheMiner: return "Downdown the Miner"
        case .novaTheNavigator: return "Nova the Navigator"
        case .mariaTheMerchant: return "Maria the Merchant"
        case .umbraTheUnstable: return "Umbra the Unstable"
        }
    }
}
