//
//  Entanglion.swift
//  Entanglion
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

import GameplayKit

// TODO fixup for SPOE

class Entanglion: NSObject {
    var quantumComponentMap: QuantumComponentMap
    var detectionRate: DetectionRate = DetectionRate()
    var engineCardStack: EngineCardStack
    var eventCardStack: EventCardStack
    var playedEngineCards: [EngineCard] = []
    
    var rubicon: Spaceship
    var mercurial: Spaceship
    var activePlayerColor: Spaceship.Color
    var turnPhase: TurnPhase = .start
    
    var centariousDie = CentariousDie()
    var firstTurnDie = FirstTurnDie()
    var orbitalDefenseDie = OrbitalDefenseDie()
    var groundDefenseDie = GroundDefenseDie()
    var entanglionDie = EnganglionDie()
    var probeDie = ProbeDie()
    
    var stats: EntanglionStatistics = EntanglionStatistics()
    var gameLog: EventLogger?
    
    init(loggingWith logger: EventLogger? = nil) {
        // use the supplied logger?
        if let logger = logger {
            self.gameLog = logger
        }
        
        // by default, log to the console
        if self.gameLog == nil {
            self.gameLog = ConsoleEventLogger()
        }
        
        self.gameLog?.log("🚀 initializing new entanglion game")
        
        // initial setup
        self.centariousDie.logger = gameLog
        self.firstTurnDie.logger = gameLog
        self.orbitalDefenseDie.logger = gameLog
        self.groundDefenseDie.logger = gameLog
        self.entanglionDie.logger = gameLog
        self.probeDie.logger = gameLog
        
        self.quantumComponentMap = QuantumComponentMap(withLogger: gameLog)
        self.engineCardStack = EngineCardStack(withLogger: gameLog)
        self.eventCardStack = EventCardStack(withLogger: gameLog)
        
        let rubiconPlanet = self.centariousDie.randomPlanet()
        let mercurialPlanet = self.centariousDie.randomPlanet()
        self.rubicon = Spaceship(color: .red, onPlanet: rubiconPlanet)
        self.mercurial = Spaceship(color: .blue, onPlanet: mercurialPlanet)
        
        // roll dice to determine current player
        var rubiconRoll = self.firstTurnDie.roll()
        var mercurialRoll = self.firstTurnDie.roll()
        
        while rubiconRoll == mercurialRoll {
            rubiconRoll = self.firstTurnDie.roll()
            mercurialRoll = self.firstTurnDie.roll()
        }
        
        if rubiconRoll > mercurialRoll {
            self.activePlayerColor = .red
            self.gameLog?.log("🔴 goes first")
        } else {
            self.activePlayerColor = .blue
            self.gameLog?.log("🔵 goes first")
        }
        
        // call super.init() here so activeSpaceship/otherSpaceship are defined below
        super.init()
        
        // first player draws 3 engine cards
        for _ in 0..<3 {
            let card: EngineCard = self.drawEngineCard()
            self.activeSpaceship.engineCards.insert(card)
        }
        
        // second player draws 3 engine cards
        for _ in 0..<3 {
            let card: EngineCard = self.drawEngineCard()
            self.otherSpaceship.engineCards.insert(card)
        }
    }
    
    required init(_ model: Entanglion) {
        // make new dice so they don't show up as part of the game log
        self.centariousDie = CentariousDie()
        self.firstTurnDie = FirstTurnDie()
        self.orbitalDefenseDie = OrbitalDefenseDie()
        self.groundDefenseDie = GroundDefenseDie()
        self.entanglionDie = EnganglionDie()
        self.probeDie = ProbeDie()
        
        // make the orbital and defense dice optimistic because this is a cloned game state,
        // so we want to trick the AI into thinking they are awesome
        self.orbitalDefenseDie.isOptimistic = true
        self.groundDefenseDie.isOptimistic = true
        self.probeDie.isOptimistic = true
        
        // copy over the rest of the game state
        self.quantumComponentMap = model.quantumComponentMap
        self.detectionRate = model.detectionRate
        self.engineCardStack = model.engineCardStack
        self.eventCardStack = model.eventCardStack
        self.playedEngineCards = model.playedEngineCards
        
        guard let rubiconCopy = model.rubicon.copy() as? Spaceship else {
            fatalError("☠️ could not copy() a Spaceship")
        }
        guard let mercurialCopy = model.mercurial.copy() as? Spaceship else {
            fatalError("☠️ could not copy() a Spaceship")
        }
        
        self.rubicon = rubiconCopy
        self.mercurial = mercurialCopy
        
        self.activePlayerColor = model.activePlayerColor
        self.turnPhase = model.turnPhase
        
        self.stats = model.stats
        self.gameLog = ConsoleEventLogger() // don't copy the console log
        
        super.init()
    }
    
    override public var description: String {
        var description: String = ""
        description += "~~~ turn \(self.stats.turnCounter) [\(self.turnPhase)] ~~~\n"
        
        var boardLayout = self.playedEngineCards.map { "[ \($0) ] " }
        while boardLayout.count < 6 {
            boardLayout.append("[ ] ")
        }
        let boardLayoutDescription = boardLayout.reduce("") { (a,b) in a + b }
        description += "\(boardLayoutDescription) | Quantum Event\n"
        description += "Detection rate: \(self.detectionRate)\n"
        description += "\n"
        
        switch self.activePlayerColor {
        case .red:
            description += "🚀 \(self.rubicon)\n"
            description += "\(self.mercurial)\n"
        case .blue:
            description += "\(self.rubicon)\n"
            description += "🚀 \(self.mercurial)\n"
        }
        
        description += "\n"
        description += "\(self.engineCardStack)\n"
        description += "\(self.eventCardStack)\n"
        description += "Quantum components remaining: \(self.quantumComponentMap.remainingComponents.count)\n"
        description += "\n"
        description += "\(self.quantumComponentMap)"
        description += "~~~~~~~~~~~~~~~"
        return description
    }
}

extension Entanglion {
    var stateLog: URL {
        guard let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first else {
            fatalError("☠️ could not get reference to ~/Desktop from the FileManager")
        }
        let simulationDir = desktop.appendingPathComponent("entanglion_ai", isDirectory: true)
        return simulationDir.appendingPathComponent("state_log.txt")
    }
    
    func logStateEvaluation(to file: URL, score: Int, explanation: String) {
        do {
            _ = try self.stateLog.checkResourceIsReachable()
        } catch {
            do {
                try "".write(to: self.stateLog, atomically: true, encoding: .utf8)
            } catch let error {
                fatalError("☠️ \(error)")
            }
        }
        
        do {
            let stateFile = try FileHandle(forUpdating: file)
            
            let logMessage = """
            -----------------------------------------------------------------
            \(self.description)
            📈 COMPUTED SCORE: \(score)
            \(explanation)
            -----------------------------------------------------------------
            """
            
            guard let data = logMessage.data(using: .utf8) else {
                fatalError("☠️ could not encode entanglion state as unicode")
            }
            
            stateFile.seekToEndOfFile()
            stateFile.write(data)
            stateFile.closeFile()
        } catch let error {
            fatalError("☠️ \(error)")
        }
    }
}

extension Entanglion {
    func isValid(action: TurnAction, for phase: TurnPhase) -> Bool {
        var valid = false
        switch phase {
        case .start:
            if case .pass = action {
                valid = true
            } else if case .interconnect(_, _) = action {
                valid = true
            }
        case .action:
            if case .navigate(_, let event) = action {
                // can only use quantum tunnel with navigate
                if let event = event {
                    if event.cardType == .quantumTunnel {
                        valid = true
                    }
                } else {
                    valid = true
                }
            } else if case .exchange(_) = action {
                valid = true
            } else if case .event(_) = action {
                valid = true
            } else if case .retrieve(let event) = action {
                // can only use quantum tunnel with retrieve
                if let event = event {
                    if event.cardType == .quantumTunnel {
                        valid = true
                    }
                } else {
                    valid = true
                }
            }
        }
        
        return valid
    }
    
    func drawEngineCard() -> EngineCard {
        var newCard = self.engineCardStack.draw()
        
        repeat {
            // check if we pulled a PROBE
            if newCard.cardType == .probe {
                self.gameLog?.log("🛰 encountered probe from entanglion!")
                self.stats.probesEncountered = self.stats.probesEncountered + 1
                
                // roll the Probe die
                let outcome = self.probeDie.roll(withBias: self.activeSpaceship.probeDieBias)
                
                // 0-3: DETECTED!
                if outcome < 4 {
                    // detected!
                    self.gameLog?.log("👎 detected by the probe, increased detection rate to \(self.detectionRate.value)")
                    self.detectionRate = self.detectionRate.next
                } else {
                    // 4-8: NOT DETECTED!
                    self.gameLog?.log("👍 evaded the probe")
                    self.stats.probesEvaded = self.stats.probesEvaded + 1
                }
                
                // discard the PROBE
                self.engineCardStack.discard(card: newCard)
                
                // draw a replacement
                newCard = self.engineCardStack.draw()
            }
        } while newCard.cardType == .probe
        
        return newCard
    }
    
    func performTurnAction(_ action: TurnAction) {
        switch action {
        case .pass:
            // no-op
            return
        case .navigate(let engineCard, let eventCard):
            self.performNavigate(engineCard, eventCard)
        case .exchange(let engineCard):
            self.performExchange(engineCard)
        case .retrieve(let eventCard):
            self.performRetrieve(eventCard)
        case .event(let eventCard):
            self.performEventCard(eventCard)
        case .interconnect(let give, let receive):
            self.performInterconnect(give: give, receive: receive)
        }
    }
    
    func performNavigate(_ card: EngineCard, _ event: EventCard?) {
        // keep stats
        self.stats.engineCardsPlayed = self.stats.engineCardsPlayed + 1
        
        // remove the card from hand
        self.activeSpaceship.engineCards.remove(card)
        
        // add it to the engine card circuit
        self.playedEngineCards.append(card)
        
        // draw a replacement
        let newCard = self.drawEngineCard()
        self.activeSpaceship.engineCards.insert(newCard)
        
        // figure out which planets to transition to
        let (newOurPlanet, newTheirPlanet) = self.activeSpaceship.transition(via: card, otherShipPlanet: self.otherSpaceship.currentPlanet)
        
        // move the ships
        let oldOurPlanet = self.activeSpaceship.currentPlanet
        let oldTheirPlanet = self.otherSpaceship.currentPlanet
        self.activeSpaceship.currentPlanet = newOurPlanet
        self.otherSpaceship.currentPlanet = newTheirPlanet
        
        // log the action
        self.gameLog?.log("🚀 used \(card) to navigate ships from [\(oldOurPlanet), \(oldTheirPlanet)] to [\(newOurPlanet), \(newTheirPlanet)], and drew \(newCard) as a replacement")
        
        // perform orbital defense check
        if let event = event, event.cardType == .quantumTunnel {
            // did they use the quantum tunnel?
            self.gameLog?.log("🕳 using my quantum tunnel to ignore orbital defenses")
            self.activeSpaceship.eventCards.remove(event)
        } else  {
            self.performOrbitalDefenseCheck(from: oldOurPlanet, to: newOurPlanet)
        }
    }
    
    func performExchange(_ card: EngineCard) {
        // keep stats
        self.stats.engineCardsExchanged = self.stats.engineCardsExchanged + 1
        
        // remove the card from hand
        self.activeSpaceship.engineCards.remove(card)
        
        // discard it
        self.engineCardStack.discard(card: card)
        
        // quantum gates: When exchanging a card during the Navigate phase, draw two replacement cards, add one to your hand, and discard the other one.
        if self.activeSpaceship.quantumComponents.containsComponent(ofType: .quantumGates) {
            let first = self.drawEngineCard()
            let second = self.drawEngineCard()
            
            // strategy: pick the card that transitions us to the best next state... this assumes
            // that the other player will just exchange
            let chooseFirst = Entanglion(self)
            let (firstA, firstB) = chooseFirst.activeSpaceship.transition(via: first, otherShipPlanet: chooseFirst.otherSpaceship.currentPlanet)
            chooseFirst.activeSpaceship.currentPlanet = firstA
            chooseFirst.otherSpaceship.currentPlanet = firstB
            
            let chooseSecond = Entanglion(self)
            let (secondA, secondB) = chooseSecond.activeSpaceship.transition(via: second, otherShipPlanet: chooseSecond.otherSpaceship.currentPlanet)
            chooseSecond.activeSpaceship.currentPlanet = secondA
            chooseSecond.otherSpaceship.currentPlanet = secondB
            
            guard let chooseFirstActivePlayer = chooseFirst.activePlayer else {
                fatalError("☠️ unknown active player in Entanglion clone instance")
            }
            guard let chooseSecondActivePlayer = chooseSecond.activePlayer else {
                fatalError("☠️ unknown active player in Entanglion clone instance")
            }
            
            let chooseFirstScore = chooseFirst.score(for: chooseFirstActivePlayer)
            let chooseSecondScore = chooseSecond.score(for: chooseSecondActivePlayer)
            
            // always choose the first card, unless the second one is better
            if chooseFirstScore >= chooseSecondScore {
                self.gameLog?.log("🔀 quantum gates: exchanged engine card \(card) for \(first) [score: \(chooseFirstScore)], discarding \(second) [score: \(chooseSecondScore)]")
                self.activeSpaceship.engineCards.insert(first)
                self.engineCardStack.discard(card: second)
            } else {
                self.gameLog?.log("🔀 quantum gates: exchanged engine card \(card) for \(second) [score: \(chooseSecondScore)], discarding \(first) [score: \(chooseFirstScore)]")
                self.activeSpaceship.engineCards.insert(second)
                self.engineCardStack.discard(card: first)
            }
            
            self.stats.quantumGateExchanges = self.stats.quantumGateExchanges + 1
            
        } else {
            // draw a new card
            let newCard = self.drawEngineCard()
            
            // put it in hand
            self.activeSpaceship.engineCards.insert(newCard)
        
            self.gameLog?.log("🔀 exchanged engine card \(card) for \(newCard)")
        }
    }
    
    func performRetrieve(_ event: EventCard?) {
        let components = self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet)
        
        // pick the first component in case there is more than one
        guard let component = components.first else {
            fatalError("☠️ attempt to retrieve a quantum component on a planet that has none")
        }
        
        self.gameLog?.log("🔫 preparing away team to retrieve \(component)")
        var retrieveSuccess = false
        
        // did they use the quantum tunnel?
        if let event = event, event.cardType == .quantumTunnel {
            self.gameLog?.log("🕳 using my quantum tunnel to bypass ground defenses")
            retrieveSuccess = true
            self.activeSpaceship.eventCards.remove(event)
        } else {
            // ground defenses encountered!
            self.gameLog?.log("🤖 ground defenses encountered, attempting to evade")
            self.stats.groundDefensesEncountered = self.stats.groundDefensesEncountered + 1
        
            // Roll the Entanglion die. If the outcome is greater than the current Detection Rate, collect the component and place it on your Spaceship Card. If not, your away team was detected by the ground defenses; increase the Detection Rate by 1.
            let roll = self.groundDefenseDie.roll()
            if roll > self.detectionRate.value {
                retrieveSuccess = true
            }
        }
        
        if retrieveSuccess {
            // yay!
            self.gameLog?.log("👍 successfully retrieved \(component)")
            self.activeSpaceship.quantumComponents.insert(component)
            self.quantumComponentMap.remove(component)
        } else {
            // oy
            self.gameLog?.log("👎 failed to retrieve \(component)")
            self.detectionRate = self.detectionRate.next
        }
    }
    
    func performInterconnect(give: EngineCard, receive: EngineCard) {
        // swap cards
        self.activeSpaceship.engineCards.insert(receive)
        self.otherSpaceship.engineCards.remove(receive)
        
        self.activeSpaceship.engineCards.remove(give)
        self.otherSpaceship.engineCards.insert(give)
        
        // log the action
        self.gameLog?.log("🔀 qubit interconnect: swapped \(give) for \(receive)")
        self.stats.interconnectsPerformed = self.stats.interconnectsPerformed + 1
    }
    
    func performOrbitalDefenseCheck(from oldPlanet: Planet, to newPlanet: Planet) {
        /// Figure out which ship configuration in centarious is best when using physical qubits
        func chooseCentariousPlacementWithPhysicalQubits() -> (Planet, Planet) {
            // four possibilities: (C0, C0), (C0, C1), (C1, C0), (C1, C1)
            // strategy: choose one at random, it's hard to evaluate which one is better without
            // looking ahead a lot, and that just kills the recursion stack
            
            let placements: [(Planet, Planet)] = [
                (.centariousZero, .centariousZero),
                (.centariousZero, .centariousOne),
                (.centariousOne, .centariousZero),
                (.centariousOne, .centariousOne)
            ]
            
            let placement = placements.randomElement()
            return (placement.0, placement.1)
        }
        
        // only perform the check when in Entanglion
        if self.activeSpaceship.currentGalaxy != .entanglion {
            return
        }
        
        // only perform the check when moving to a new planet
        if oldPlanet == newPlanet {
            self.gameLog?.log("🛰 skipping orbital defense check, didn't navigate to a new planet")
            return
        }
        
        // quantum programming: When navigating to a planet in Entanglion that does not contain a quantum component, your ship automatically bypasses the orbital defenses.
        if self.activeSpaceship.quantumComponents.containsComponent(ofType: .quantumProgramming) &&
            self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet).count == 0 {
            self.gameLog?.log("🛰 quantum programming: bypassing orbital defense check on a planet with no components")
            self.stats.quantumProgrammingBypasses = self.stats.quantumProgrammingBypasses + 1
            return
        }
        
        self.gameLog?.log("🛰 orbital defenses encountered in entanglion!")
        self.stats.orbitalDefensesEncountered = self.stats.orbitalDefensesEncountered + 1
        
        var roll = self.orbitalDefenseDie.roll(withBias: self.activeSpaceship.orbitalDefenseDieBias)
        
        // magnetic shielding: You may re-roll the Orbital Defense die one time when you encounter orbital defenses.
        if roll <= self.detectionRate.value && self.activeSpaceship.quantumComponents.containsComponent(ofType: .magneticShielding) {
            self.gameLog?.log("🛡 magnetic shielding: re-rolling orbital defense die once more")
            self.stats.magneticShieldingRerolls = self.stats.magneticShieldingRerolls + 1
            roll = self.orbitalDefenseDie.roll(withBias: self.activeSpaceship.orbitalDefenseDieBias)
        }
        
        // did they bypass orbital defenses?
        if roll <= self.detectionRate.value {
            self.gameLog?.log("⚠️ orbital defenses detected us, retreat!")
            
            // physical qubits: When detected by orbital defenses, you may place each ship on any planet of your choosing in Centarious.
            if self.activeSpaceship.quantumComponents.containsComponent(ofType: .physicalQubits) {
                let (planetA, planetB) = chooseCentariousPlacementWithPhysicalQubits()
                self.activeSpaceship.currentPlanet = planetA
                self.otherSpaceship.currentPlanet = planetB
                self.gameLog?.log("⚛️ physical qubits: retreated to (\(planetA), \(planetB))")
                self.stats.physicalQubitsPerformed = self.stats.physicalQubitsPerformed + 1
            } else {
                // retreat to a random planet
                let retreatPlanet = self.centariousDie.randomPlanet()
                self.activeSpaceship.currentPlanet = retreatPlanet
                self.otherSpaceship.currentPlanet = retreatPlanet
            }
            
            // increase detection rate
            self.detectionRate = self.detectionRate.next
            self.gameLog?.log("🔭 detection rate increased to \(self.detectionRate)")
            
            // trigger quantum event
            self.performQuantumEvent()
            
        } else {
            self.gameLog?.log("🚀 orbital defenses evaded")
            self.stats.orbitalDefensesEvaded = self.stats.orbitalDefensesEvaded + 1
        }
    }
    
    func drawAndPlayEventCard() {
        let card = self.eventCardStack.draw()
        
        // keep stats
        switch card.cardType {
        case .bennett: self.stats.bennettDrawn = self.stats.bennettDrawn + 1
        case .bitFlipError: self.stats.bitFlipErrorDrawn = self.stats.bitFlipErrorDrawn + 1
        case .heisenberg: self.stats.heisenbergDrawn = self.stats.heisenbergDrawn + 1
        case .quantumShuffle: self.stats.quantumShuffleDrawn = self.stats.quantumShuffleDrawn + 1
        case .quantumTunnel: self.stats.quantumTunnelDrawn = self.stats.quantumTunnelDrawn + 1
        case .schrödinger: self.stats.schrödingerDrawn = self.stats.schrödingerDrawn + 1
        case .spookyAction: self.stats.spookyActionDrawn = self.stats.spookyActionDrawn + 1
        case .theMechanic: self.stats.theMechanicDrawn = self.stats.theMechanicDrawn + 1
        case .waveFunctionCollapse: self.stats.waveFunctionCollapseDrawn = self.stats.waveFunctionCollapseDrawn + 1
        }
        
        // if this is meant to be kept in hand, add it to the hand
        if card.isHeldInHand {
            self.gameLog?.log("🃏 adding \(card.cardType) to my hand")
            self.activeSpaceship.eventCards.insert(card)
        } else {
            // discard the card
            self.eventCardStack.discard(card: card)
            
            // and perform the action
            self.performEventCard(card)
        }
    }
    
    func performEventCard(_ card: EventCard) {
        // remove card from hand if it is one of the ones played from the hand
        if card.isHeldInHand {
            self.gameLog?.log("🃏 playing event card \(card)")
            self.activeSpaceship.eventCards.remove(card)
            self.eventCardStack.discard(card: card)
            
            // keep track of the stat
            self.stats.eventCardsPlayed = self.stats.eventCardsPlayed + 1
        }
        
        // do the card's action
        switch card.cardType {
        case .bennett:
            self.performBennett()
        case .bitFlipError:
            self.performBitFlipError()
        case .heisenberg:
            self.performHeisenberg()
        case .quantumShuffle:
            self.performQuantumShuffle()
        case .quantumTunnel:
            self.performQuantumTunnel()
        case .schrödinger:
            self.performSchrödinger()
        case .spookyAction:
            self.performSpookyAction()
        case .theMechanic:
            self.performTheMechanic()
        case .waveFunctionCollapse:
            self.performWaveFunctionCollapse()
        }
    }
    
    func performQuantumEvent() {
        // keep stats
        self.gameLog?.log("⚡️ quantum event occurred!")
        self.stats.quantumEventsTriggered = self.stats.quantumEventsTriggered + 1
        
        // move the played engine cards into the discard pile of the engine card stack
        _ = self.playedEngineCards.map { self.engineCardStack.discard(card: $0) }
        self.playedEngineCards.removeAll()
        
        // draw and play event card
        self.drawAndPlayEventCard()
    }
    
    func transitionToNextTurnPhase(from action: TurnAction) {
        switch self.turnPhase {
        case .start:
            if case .pass = action {
                self.turnPhase = .action
            } else if case .interconnect(_, _) = action {
                self.turnPhase = .action
            } else {
                fatalError("☠️ invalid action \(action) taken in turn phase \(self.turnPhase)")
            }
        case .action:
            self.nextTurn()
        }
    }
    
    func nextTurn() {
        // trigger a quantum event if one occurred -- it's possible
        // to have played more than 6 engine cards if The Mechanic was played
        // and there were 5 cards in the circuit already
        if self.playedEngineCards.count >= 6 {
            self.performQuantumEvent()
        }
        
        // dilation regrigerator: The extra mass of the dilation refrigerator puts a strain on your ship's engines. The number of Engine cards you may keep in your hand is reduced to 2. Discard one engine card upon retrieving the dilation refrigerator.
        if self.activeSpaceship.quantumComponents.containsComponent(ofType: .dilationRefrigerator) {
            while self.activeSpaceship.engineCards.count > 2 {
                let card = self.activeSpaceship.engineCards.randomElement()
                self.activeSpaceship.engineCards.remove(card)
                self.engineCardStack.discard(card: card)
                self.gameLog?.log("☃️ dilation refrigerator: i have dilation refrigerator and more than 2 cards, discarded \(card)")
            }
        } else {
            while self.activeSpaceship.engineCards.count < 3 {
                let card = self.drawEngineCard()
                self.activeSpaceship.engineCards.insert(card)
                self.gameLog?.log("☃️ dilation refrigerator: i don't have dilation refrigerator and fewer than 3 cards, drew \(card)")
            }
        }
        
        // move up the turn number
        self.stats.turnCounter = self.stats.turnCounter + 1
        
        // switch the active player
        switch self.activePlayerColor {
        case .blue:
            self.activePlayerColor = .red
            self.gameLog?.log("🔴 player's turn")
        case .red:
            self.activePlayerColor = .blue
            self.gameLog?.log("🔵 player's turn")
        }
        
        // move to the beginning of the next turn
        self.turnPhase = .start
    }
}

extension Entanglion {
    /// Bennett: Keep this card in your hand until you wish to play it. When you play this card, give one quantum component to or receive one quantum component from the other spaceship.
    func performBennett() {
        enum BennettAction {
            case give(QuantumComponent)
            case take(QuantumComponent)
        }
        
        var actions: [BennettAction] = []
        var scores: [Int: Int] = [:]
        
        // consider giving each component to the other
        for component in self.activeSpaceship.quantumComponents {
            actions.append(.give(component))
        }
        // consider taking each component from the other
        for component in self.otherSpaceship.quantumComponents {
            actions.append(.take(component))
        }
        
        if actions.count == 0 {
            fatalError("☠️ attempted a bennett with no quantum components")
        }
        
        // figure out which leads to the more desirable state
        for (i, action) in actions.enumerated() {
            let entanglion = Entanglion(self)
            switch action {
            case .give(let component):
                entanglion.activeSpaceship.quantumComponents.remove(component)
                entanglion.otherSpaceship.quantumComponents.insert(component)
            case .take(let component):
                entanglion.activeSpaceship.quantumComponents.insert(component)
                entanglion.otherSpaceship.quantumComponents.remove(component)
            }
            
            guard let activePlayer = entanglion.activePlayer else {
                fatalError("☠️ unknown active plaeyr in Entanglion clone instance")
            }
            scores[i] = entanglion.score(for: activePlayer)
        }
        
        let sorted = Array(scores).sorted { $0.1 > $1.1 }
        guard let best = sorted.first else {
            fatalError("☠️ could not find best bennett action")
        }
        
        let action = actions[best.0]
        switch action {
        case .give(let component):
            self.activeSpaceship.quantumComponents.remove(component)
            self.otherSpaceship.quantumComponents.insert(component)
            self.gameLog?.log("👽 bennett: giving \(component) to the other spaceship")
        case .take(let component):
            self.activeSpaceship.quantumComponents.insert(component)
            self.otherSpaceship.quantumComponents.remove(component)
            self.gameLog?.log("👽 bennett: taking \(component) from the other spaceship")
        }
        
        self.stats.bennettPlayed = self.stats.bennettPlayed + 1
    }
    
    /// Bit Flip Error: Reset the detection rate to four (the first one).
    func performBitFlipError() {
        self.detectionRate = DetectionRate(rate: 3)
        self.gameLog?.log("💫 bit flip error: reset detection rate to \(self.detectionRate)")
        self.stats.bitFlipErrorPlayed = self.stats.bitFlipErrorPlayed + 1
    }
    
    /// Heisenberg: Keep this card in your hand until you wish to play it. When you play this card, roll the Entanglion die. Proceeding in clockwise order from Omega Zero, count the indicated number of planets. Move both ships to the selected planet. Your ships have evaded detection by orbital defenses.
    func performHeisenberg() {
        let randomPlanet = self.entanglionDie.randomPlanet()
        self.activeSpaceship.currentPlanet = randomPlanet
        self.otherSpaceship.currentPlanet = randomPlanet
        self.gameLog?.log("🎓 heisenberg: teleported both ships to \(randomPlanet)")
        self.stats.heisenbergPlayed = self.stats.heisenbergPlayed + 1
    }
    
    /// Quantum Shuffle: Reshuffle the Quantum Event card stack and draw another Event card.
    func performQuantumShuffle() {
        self.gameLog?.log("🔀 quantum shuffle, shuffling event card stack and drawing another card")
        self.eventCardStack.shuffle()
        self.drawAndPlayEventCard()
    }
    
    /// Quantum Tunnel: Keep this card in your hand until you wish to play it. Play this card to bypass orbital or ground defenses during your turn. This card may be played after your Navigate action to bypass orbital defenses.
    func performQuantumTunnel() {
        // if this is played as an event card outside of a navigate action, then it is being used to bypass ground defenses
        let components = self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet)
        guard let component = components.first else {
            fatalError("☠️ tried to play quantum tunnel on a planet with no components!")
        }
        
        // take the component and remove it from the planet
        self.activeSpaceship.quantumComponents.insert(component)
        self.quantumComponentMap.remove(component)
        self.gameLog?.log("🕳 quantum tunnel: bypassing ground defenses and retrieved \(component)")
        self.stats.quantumTunnelPlayed = self.stats.quantumTunnelPlayed + 1
    }
    
    /// Schrödinger: Increase the detection rate by one.
    func performSchrödinger() {
        self.detectionRate = self.detectionRate.next
        self.gameLog?.log("🐈 schrödinger: increased detection rate to \(self.detectionRate)")
    }
    
    /// Spooky Action: Place the quantum components from your ship face down and select one at random. Roll the Entanglion die. Proceeding in clockwise order, locate the first unoccupied planet from Omega Zero and count the indicated number of unoccupied planets. Place the component on the selected planet. Return the remaining components to your ship.
    func performSpookyAction() {
        if self.activeSpaceship.quantumComponents.count > 0 {
            let component = self.activeSpaceship.quantumComponents.removeFirst()
            var emptyPlanets: Set<Planet> = []
            
            for planet in Planet.planetsWithComponents {
                if self.quantumComponentMap.components(on: planet).isEmpty {
                    emptyPlanets.insert(planet)
                }
            }
            
            let randomPlanet = emptyPlanets.randomElement()
            self.quantumComponentMap.componentLocations[component] = randomPlanet
            self.gameLog?.log("👻 spooky action: lost my \(component) to \(randomPlanet)")
        } else {
            self.gameLog?.log("👻 spooky action: no quantum components to lose!")
        }
    }
    
    /// The Mechanic: Keep this card in your hand until you wish to play it. When you play this card, set your hand aside, draw three Engine cards and play up to two of them. Bypass any orbital defenses present in Entanglion. Discard the unplayed Engine card.
    func performTheMechanic() {
        // draw three cards
        var mechanicCards: [EngineCard] = []
        for _ in 0..<3 {
            mechanicCards.append(self.drawEngineCard())
        }
        
        // generate all permutations
        let permutations = mechanicCards.permutations()
        
        // generate all next game states by playing the first two engine cards in each permutation
        var scores: [Int: Int] = [:]
        for (i, permutation) in permutations.enumerated() {
            let entanglion = Entanglion(self)
            let firstCard = permutation[0]
            let secondCard = permutation[1]
            
            // make the transitions with the first two cards
            for card in [firstCard, secondCard] {
                let (newPlanetA, newPlanetB) = entanglion.activeSpaceship.transition(via: card, otherShipPlanet: entanglion.otherSpaceship.currentPlanet)
                entanglion.activeSpaceship.currentPlanet = newPlanetA
                entanglion.otherSpaceship.currentPlanet = newPlanetB
            }
            
            // track the score
            guard let activePlayer = entanglion.activePlayer else {
                fatalError("☠️ unknown active player in Entanglion clone instance")
            }
            scores[i] = entanglion.score(for: activePlayer)
        }
        
        // pull out the permutation that had the best score
        let sortedScores = Array(scores).sorted {$0.1 > $1.1}
        guard let first = sortedScores.first else {
            fatalError("☠️ no valid mechanic play sequence found")
        }
        
        // perform the move sequence
        let bestPermutation = permutations[first.0]
        
        let firstCard = bestPermutation[0]
        let secondCard = bestPermutation[1]
        let thirdCard = bestPermutation[2]
        
        // play FIRST and SECOND
        self.playedEngineCards.append(firstCard)
        self.playedEngineCards.append(secondCard)
        
        // discard THIRD
        self.engineCardStack.discard(card: thirdCard)
        
        // keep stats
        self.stats.engineCardsPlayed = self.stats.engineCardsPlayed + 2
        
        // move the ships
        let originalPlanetA = self.activeSpaceship.currentPlanet
        let originalPlanetB = self.otherSpaceship.currentPlanet
        for card in [firstCard, secondCard] {
            let (newPlanetA, newPlanetB) = self.activeSpaceship.transition(via: card, otherShipPlanet: self.otherSpaceship.currentPlanet)
            self.activeSpaceship.currentPlanet = newPlanetA
            self.otherSpaceship.currentPlanet = newPlanetB
        }
        let finalPlanetA = self.activeSpaceship.currentPlanet
        let finalPlanetB = self.otherSpaceship.currentPlanet
        
        // log the action
        self.gameLog?.log("👩‍🔧 the mechanic: used \(firstCard) and \(secondCard) to navigate ships from [\(originalPlanetA), \(originalPlanetB)] to [\(finalPlanetA), \(finalPlanetB)]")
        self.stats.theMechanicPlayed = self.stats.theMechanicPlayed + 1
    }
    
    /// Wave Function Collapse: Reduce the detection rate by two.
    func performWaveFunctionCollapse() {
        self.detectionRate = self.detectionRate.previous
        self.detectionRate = self.detectionRate.previous
        self.gameLog?.log("⚛️ wave function collapse: reduced detection rate by 2 to \(self.detectionRate)")
    }
}

// MARK: NSCopying

extension Entanglion: NSCopying {
    func copy(with zone: NSZone? = nil) -> Any {
        return type(of:self).init(self)
    }
}

// MARK: GKGameModel

extension Entanglion: GKGameModel {
    var players: [GKGameModelPlayer]? {
        return [self.rubicon, self.mercurial]
    }
    
    var activePlayer: GKGameModelPlayer? {
        return self.activeSpaceship as GKGameModelPlayer?
    }
    
    var activeSpaceship: Spaceship {
        switch self.activePlayerColor {
        case .red:
            return self.rubicon
        case .blue:
            return self.mercurial
        }
    }
    
    var otherSpaceship: Spaceship {
        switch self.activePlayerColor {
        case .red:
            return self.mercurial
        case .blue:
            return self.rubicon
        }
    }
    
    func setGameModel(_ gameModel: GKGameModel) {
        guard let gameModel = gameModel as? Entanglion else {
            fatalError("☠️ GKGameModel isn't of type Entanglion")
        }
        
        // no need to copy the dice, new dice have already been minted
        // in init(_:)
        
        self.quantumComponentMap = gameModel.quantumComponentMap
        self.detectionRate = gameModel.detectionRate
        self.engineCardStack = gameModel.engineCardStack
        self.eventCardStack = gameModel.eventCardStack
        self.playedEngineCards = gameModel.playedEngineCards
        
        self.rubicon.color = gameModel.rubicon.color
        self.rubicon.currentPlanet = gameModel.rubicon.currentPlanet
        self.rubicon.engineCards = gameModel.rubicon.engineCards
        self.rubicon.mechanicCards = gameModel.rubicon.mechanicCards
        self.rubicon.eventCards = gameModel.rubicon.eventCards
        self.rubicon.quantumComponents = gameModel.rubicon.quantumComponents
        
        self.mercurial.color = gameModel.mercurial.color
        self.mercurial.currentPlanet = gameModel.mercurial.currentPlanet
        self.mercurial.engineCards = gameModel.mercurial.engineCards
        self.mercurial.mechanicCards = gameModel.mercurial.mechanicCards
        self.mercurial.eventCards = gameModel.mercurial.eventCards
        self.mercurial.quantumComponents = gameModel.mercurial.quantumComponents
        
        self.activePlayerColor = gameModel.activePlayerColor
        self.turnPhase = gameModel.turnPhase
        
        self.stats = gameModel.stats
        self.gameLog = ConsoleEventLogger() // don't copy the console log
    }
    
    func gameModelUpdates(for player: GKGameModelPlayer) -> [GKGameModelUpdate]? {
        /// A spaceship may INTERCONNECT at the start of their turn
        /// if they possess Qubit Interconnect and they are on the
        /// same planet as the other ship
        func generateInterconnectTurns() -> [Turn] {
            var turns: [Turn] = []
            
            // qubit interconnect: At the start of your turn, you may exchange one Engine card with the other player if your spaceships are orbiting the same planet. This exchange is not considered an action.
            if self.activeSpaceship.quantumComponents.containsComponent(ofType: .qubitInterconnect)
                && self.activeSpaceship.currentPlanet == self.otherSpaceship.currentPlanet {
                // exchange one card for another -- this set guards against having, e.g. multiple
                // H cards and generating swaps for both of them
                var validSwaps: Set<String> = []
                for card in self.activeSpaceship.engineCards {
                    for otherCard in self.otherSpaceship.engineCards {
                        // no sense in exchanging an H for an H…
                        let swap = "\(card):\(otherCard)"
                        if card.cardType != otherCard.cardType && !validSwaps.contains(swap) {
                            turns.append(Turn(.interconnect(card, otherCard)))
                            validSwaps.insert(swap)
                        }
                    }
                }
            }
            
            return turns
        }
        
        /// A spaceship may play the following EVENT cards for their turn:
        /// Bennett, Heisenberg, The Mechanic
        func generateEventCardTurns() -> [Turn] {
            var turns: [Turn] = []
            
            for card in self.activeSpaceship.eventCards {
                switch card.cardType {
                case .bennett:
                    // can only bennett if someone has a quantum component
                    if self.activeSpaceship.quantumComponents.count > 0
                        || self.otherSpaceship.quantumComponents.count > 0 {
                        turns.append(Turn(.event(card)))
                    }
                case .heisenberg, .theMechanic:
                    turns.append(Turn(.event(card)))
                default:
                    break
                }
            }
            
            return turns
        }
        
        // if the player in question is not the current player, return nil
        if self.activeSpaceship.playerId != player.playerId {
            return nil
        }
        
        // if this is an end game state, return nil
        if self.isWin(for: player) || self.isLoss(for: player) {
            return nil
        }
        
        // generate all possible turn action sequences
        var allTurns: [Turn] = []
        
        // figure out what phase of the turn we're in
        switch self.turnPhase {
        case .start:
            // may INTERCONNECT
            for turn in generateInterconnectTurns() {
                allTurns.append(turn)
            }
            
            // may PASS
            allTurns.append(Turn(.pass))
            
        case .action:
            // NAVIGATE or EXCHANGE
            for card in self.activeSpaceship.engineCards {
                // navigate with quantum tunnel
                for eventCard in self.activeSpaceship.eventCards {
                    if eventCard.cardType == .quantumTunnel {
                        allTurns.append(Turn(.navigate(card, eventCard)))
                    }
                }
                
                // regular navigate
                allTurns.append(Turn(.navigate(card, nil)))
                
                // exchange
                allTurns.append(Turn(.exchange(card)))
            }
            
            // EVENT
            for turn in generateEventCardTurns() {
                allTurns.append(turn)
            }
            
            // RETRIEVE
            if self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet).count > 0 {
                // retrieve with quantum tunnel
                for card in self.activeSpaceship.eventCards {
                    if card.cardType == .quantumTunnel {
                        allTurns.append(Turn(.retrieve(card)))
                    }
                }
                
                // regular retrieve
                allTurns.append(Turn(.retrieve(nil)))
            }
        }
        
        return allTurns
    }
    
    func apply(_ gameModelUpdate: GKGameModelUpdate) {
        guard let turn = gameModelUpdate as? Turn else {
            fatalError("☠️ attempted to apply GKGameModelUpdate that isn't a Turn")
        }
        
        // make sure the action is valid for the current phase of the turn
        if !self.isValid(action: turn.action, for: self.turnPhase) {
            fatalError("☠️ attempted to apply an invalid TurnAction \(turn.action) in turn phase \(self.turnPhase)")
        }
        
        // perform the action
        self.performTurnAction(turn.action)
        
        // move to the next phase of the turn
        self.transitionToNextTurnPhase(from: turn.action)
        
        // was this a win?
        if let activePlayer = self.activePlayer {
            if self.isWin(for: activePlayer) {
                self.stats.isWin = true
            }
        }
        
        // save some stats
        self.stats.finalDetectionRate = self.detectionRate.rate
        self.stats.componentsCollected = self.activeSpaceship.quantumComponents.count + self.otherSpaceship.quantumComponents.count
        self.stats.gameEndTime = DispatchTime.now()
    }
    
    func isWin(for player: GKGameModelPlayer) -> Bool {
        // it's a win when all quantum components have been collected
        return self.quantumComponentMap.remainingComponents.count == 0
    }
    
    func isLoss(for player: GKGameModelPlayer) -> Bool {
        // it's a loss when the detection rate has reached 6
        return self.detectionRate == DetectionRate.last
    }
    
    func score(for player: GKGameModelPlayer) -> Int {
        return self.scoreV1(for: player)
    }
    
    func scoreV2(for player: GKGameModelPlayer) -> Int {
        // bias winning states
        if self.isWin(for: player) {
            return GKGameModelMaxScore
        }
        
        // one point for every quantum component collected -- max 8
        let componentCount = self.rubicon.quantumComponents.count + self.mercurial.quantumComponents.count
        
        // minus one point for the detection rate value -- max 8
        let detectionRate = self.detectionRate.value
        
        // one point for being in entanglion
        let entanglion: Int = self.rubicon.currentGalaxy == .entanglion ? 1 : 0
        
        let score = (componentCount * 2) - detectionRate + entanglion
        
        return score
    }
    
    func scoreV1(for player: GKGameModelPlayer) -> Int {
        // we use the following heuristic to determine the goodness of a state:
        // let QC_i = w_i if quantum component i is collected by either player; 0 otherwise
        // let QC = \sum_i QC_i / |QC| = normalized sum of quantum component weights held by both players [0.0, 1.0]
        // let QCR = normalized sum of quantum component weights held by the current player [0.0, 1.0]
        // let DR = normalized detection rate [0.0, 1.0]
        // let CP = 1 if component present on current planet (in entanglion); 0 otherwise
        // let EC = normalized # of event cards held by both players [0.0, 0.99]
        // let CC = 1 if both ships are in Centarious; 0 otherwise [0.0, 1.0]
        // let CS = 1 if lead ship is in Centarious and the other in Superious; 0 otherwise [0.0, 1.0]
        // let SS = 1 if both players are in Superious; 0 otherwise [0.0, 1.0]
        // let EE = 1 if ships are in Entanglion; 0 otherwise
        //
        // let S(s) = the score of the state s
        //
        // S(s) = { GKGameModelMaxScore if s is a winning state
        //        { a_0 * QC + a_1 * DR + a_2 * CP + a_3 * EC + a_4 * CC + a_5 * CS + a_6 * SS + a_7 * EE otherwise
        //
        // note that we do NOT return GKGameModelMinScore for a losing state because
        // it forces the AI to pass every turn once the detection rate hits the second to last
        // level
        
        if self.isWin(for: player) {
            //self.logStateEvaluation(to: self.stateLog, score: GKGameModelMaxScore, explanation: "GKGameModelMaxScore")
            return GKGameModelMaxScore
        }
        
        // QC
        // not all components are as good as other components; while all of them are
        // necessary, not all of them are immediately useful
        let componentWeights: [QuantumComponent.ComponentType: Double] = [
            .physicalQubits: 1.0,         // class 2
            .qubitInterconnect: 1.0,      // class 2
            .dilationRefrigerator: 0.5,          // class 3
            .quantumGates: 1.0,           // class 2
            .quantumProgramming: 1.5,     // class 1
            .quantumErrorCorrection: 1.5, // class 1
            .controlInfrastructure: 0.5,  // class 3
            .magneticShielding: 1.5       // class 1
        ]
        
        var sumQC: Double = 0.0
        var sumR: Double = 0.0
        var sumM: Double = 0.0
        
        for component in self.rubicon.quantumComponents {
            guard let w_i = componentWeights[component.componentType] else {
                fatalError("☠️ could not find weight for quantum component \(component)")
            }
            sumQC = sumQC + w_i
            sumR = sumR + w_i
        }
        
        for component in self.mercurial.quantumComponents {
            guard let w_i = componentWeights[component.componentType] else {
                fatalError("☠️ could not find weight for quantum component \(component)")
            }
            sumQC = sumQC + w_i
            sumM = sumM + w_i
        }
        
        let QC: Double = sumQC / 8.5
        
        // QCR
        var QCR: Double = 0.0
        if sumQC > 0 {
            switch player.playerId {
            case 0:
                QCR = sumR / sumQC
            case 1:
                QCR = sumM / sumQC
            default:
                break
            }
        }
        
        // DR
        let drStep: Double = 1.0 / Double(DetectionRate.values.count)
        let DR: Double = Double(self.detectionRate.rate) * drStep
        
        // CP
        // doesn't matter which ship this is, components only exist in entanglion
        let CP: Double = Double(self.quantumComponentMap.components(on: self.rubicon.currentPlanet).count)
        
        // EC
        let EC: Double = Double(self.rubicon.eventCards.count + self.mercurial.eventCards.count)
        
        // CC
        var CC: Double = 0.0
        if self.rubicon.currentGalaxy == .centarious && self.mercurial.currentGalaxy == .centarious {
            CC = 1.0
        }
        
        // CS
        var CS: Double = 0.0
        if player.playerId == self.rubicon.playerId {
            if self.rubicon.currentGalaxy == .centarious && self.mercurial.currentGalaxy == .superious {
                CS = 1.0
            }
        } else {
            if self.mercurial.currentGalaxy == .centarious && self.rubicon.currentGalaxy == .superious {
                CS = 1.0
            }
        }
        
        // SS
        var SS: Double = 0.0
        if self.rubicon.currentGalaxy == .superious && self.mercurial.currentGalaxy == .superious {
            SS = 1.0
        }
        
        // EE
        var EE: Double = 0.0
        if self.rubicon.currentGalaxy == .entanglion || self.mercurial.currentGalaxy == .entanglion {
            EE = 1.0
        }
        
        // alphas
//        let alpha0: Double = 8.0   // weight of total collected quantum components
//        let alpha1: Double = 4.0   // weight of my collected components
//        let alpha2: Double = -3.0  // weight of detection rate
//        let alpha3: Double = 3.5   // weight of being on a planet with a component
//        let alpha4: Double = 0.33  // weight of held event cards
//        let alpha5: Double = 1.0   // weight of being in entanglion
//        let alpha6: Double = 0.0   // weight of being pre-entanglion
        
        let alpha0: Double = 12.0  // weight of total collected quantum components
        let alpha1: Double = 0.0   // weight of my collected components
        let alpha2: Double = 0.0   // weight of detection rate
        let alpha3: Double = 2.0   // weight of being on a planet with a component
        let alpha4: Double = 0.5   // weight of held event cards
        let alpha5: Double = -0.6  // weight of both ships in centarious
        let alpha6: Double = -0.8  // weight of both ships in superious
        let alpha7: Double = 1.5   // weight of both ships in entanglion
        let alpha8: Double = 0.8   // weight of being pre-entanglion (C + S)
        
        // score!
        let score: Double = (alpha0 * QC) + (alpha1 * QCR) + (alpha2 * DR) + (alpha3 * CP) + (alpha4 * EC) + (alpha5 * CC) + (alpha6 * CS) + (alpha7 * SS) + (alpha8 * EE)
//        var explanation = "(\(alpha0) * \(QC)[QC]) + (\(alpha1) * \(QCR)[QCR]) + (\(alpha2) * \(DR)[DR]) + (\(alpha3) * \(CP)[CP]) + (\(alpha4) * \(EC)[EC]) + (\(alpha5) * \(CC)[CC]) + (\(alpha6) * \(CS)[CS]) + (\(alpha7) * \(SS)[SS]) + (\(alpha8) * \(EE)[EE]"
        
        // multiply by 100 to capture some additional decimal places
        var intScore = Int((score * 100).rounded())
        
        // clip to the limits
        if intScore > GKGameModelMaxScore {
            intScore = GKGameModelMaxScore
//            explanation = "GKGameModelMaxScore"
        } else if intScore < GKGameModelMinScore {
            intScore = GKGameModelMinScore
//            explanation = "GKGameModelMinScore"
        }
        
//        self.logStateEvaluation(to: self.stateLog, score: intScore, explanation: explanation)
        
        return intScore
    }
}
