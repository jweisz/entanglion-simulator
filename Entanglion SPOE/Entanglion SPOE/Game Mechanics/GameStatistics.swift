//
//  EntanglionStatistics.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

// MARK: TeamStatistics

struct TeamStatistics {
    // team
    var team: String
    
    // these are captured at the end of the game
    var quantumPower: Int = 0
    var quantumComponents: Set<QuantumComponent> = []
    var pirates: Set<PirateCard> = []
    
    // these are tracked as they happen
    
    // resources
    var resourcesMined = ResourceStack()
    var resourcesAcquired = ResourceStack()
    
    // planets
    var planetsVisited: Set<Planet> = []
    
    // mechanics
    var numNavigate: Int = 0
    var numResolve: Int = 0
    var numDiscover: Int = 0
    var numMine: Int = 0
    var numHire: Int = 0
    var numBuy: Int = 0
    var numEventCard: Int = 0
    var numEncounters: Int = 0
    var numEncountersWon: Int = 0
}

extension TeamStatistics: CustomStringConvertible {
    var description: String {
        return """
        Team \(self.team)
        
        ⚡️ Quantum
                Quantum Power: \(self.quantumPower)
            Quant. Components: \(self.quantumComponents.count) \(self.quantumComponents)
        🏴‍☠️ Pirates
                      Pirates: \(self.pirates.count) \(self.pirates)
        🪐 Planets & Resources
              Planets Visited: \(self.planetsVisited.count) \(self.planetsVisited)
              Resources Mined: \(self.resourcesMined.count) \(self.resourcesMined)
           Resources Acquired: \(self.resourcesAcquired.count) \(self.resourcesAcquired)
        👾 Encounters
                   Encounters: \(self.numEncounters)
               Encounters Won: \(self.numEncountersWon)
        🏁 Turn Actions
                  🚀 Navigate: \(self.numNavigate)
                   👉 Resolve: \(self.numResolve)
                  🪐 Discover: \(self.numDiscover)
                      ⛏️ Mine: \(self.numMine)
                      🏴‍☠️ Hire: \(self.numHire)
                       💰 Buy: \(self.numBuy)
                🃏 Event Card: \(self.numEventCard)
        
        """
    }
}

// MARK: - GameStatistics

struct GameStatistics {
    // overall stats
    var winner: Team?
    
    // AI moves available
    var moveCountsPerPhase: [TurnPhase : [Int]] = [:]
    
    // time
    var gameStartTime: DispatchTime = DispatchTime.now()
    var gameEndTime: DispatchTime = DispatchTime.now()
    var gameDurationSec: TimeInterval {
        let nanoTime = self.gameEndTime.uptimeNanoseconds - self.gameStartTime.uptimeNanoseconds
        return Double(nanoTime) / 1_000_000_000
    }
    var gameDurationMin: TimeInterval {
        return self.gameDurationSec / 60
    }
    
//    mutating func recordAvailableMoves(n: Int, for phase: TurnPhase) {
//        if self.moveCountsPerPhase[phase] == nil {
//            self.moveCountsPerPhase[phase] = []
//        }
//
//        guard var moveCounts = self.moveCountsPerPhase[phase] else {
//            fatalError("☠️ cannot retrieve from moveCountsPerPhase")
//        }
//
//        moveCounts.append(n)
//        self.moveCountsPerPhase[phase] = moveCounts
//    }
//
//    func averageAvailableMoves(for phase: TurnPhase) -> Float {
//        guard let moveCounts = self.moveCountsPerPhase[phase] else {
//            return 0.0
//        }
//        let sum = moveCounts.reduce(0) { $0 + $1 }
//        return moveCounts.count > 0 ? Float(sum / moveCounts.count) : Float(0.0)
//    }
//
//    var moveStats: String {
//        var stats = ""
//        for phase in self.moveCountsPerPhase.keys.sorted(by: { $0.description < $1.description }) {
//            let avg = self.averageAvailableMoves(for: phase)
//            stats = stats + "  \(phase): \(avg)\n"
//        }
//        return stats
//    }
}

extension GameStatistics: CustomStringConvertible {
    public var description: String {
        var win: String = ""
        
        if let winner = self.winner {
            win = "🏆 Team \(winner.emoji) won!"
        } else {
            win = "👔 Tie game!"
        }
        
        return """
        \(win)
        
        Game Duration
          CPU seconds: \(self.gameDurationSec)
          CPU minutes: \(self.gameDurationMin)
        
        """

//Overall Stats
//  Quantum components collected: \(self.componentsCollected)
//          Final detection rate: \(self.finalDetectionRate)
//           Engine cards played: \(self.engineCardsPlayed)
//        Engine cards exchanged: \(self.engineCardsExchanged)
//            Event cards played: \(self.eventCardsPlayed)
//  Orbital defenses encountered: \(self.orbitalDefensesEncountered)
//       Orbital defenses evaded: \(self.orbitalDefensesEvaded)
//   Ground defenses encountered: \(self.groundDefensesEncountered)
//            Probes encountered: \(self.probesEncountered)
//                 Probes evaded: \(self.probesEvaded)
//      Quantum events triggered: \(self.quantumEventsTriggered)
//
//Quantum Events
//  👽 Bennett: \(self.bennettDrawn) cards drawn, \(self.bennettPlayed) cards played
//  💫 Bit Flip Error: \(self.bitFlipErrorDrawn) cards drawn, \(self.bitFlipErrorPlayed) cards played
//  🎓 Heisenberg: \(self.heisenbergDrawn) cards drawn, \(self.heisenbergPlayed) cards played
//  🔀 Quantum Shuffle: \(self.quantumShuffleDrawn) cards drawn
//  🕳 Quantum Tunnel: \(self.quantumTunnelDrawn) cards drawn, \(self.quantumTunnelPlayed) cards played
//  🐈 Schrödinger: \(self.schrödingerDrawn) cards drawn
//  👻 Spooky Action: \(self.spookyActionDrawn) cards drawn
//  👩‍🔧 The Mechanic: \(self.theMechanicDrawn) cards drawn, \(self.theMechanicPlayed) cards played
//  ⚛️ Wave Function Collapse: \(self.waveFunctionCollapseDrawn) cards drawn
//
//Quantum Components
//  ⚛️ Physical Qubits performed: \(self.physicalQubitsPerformed)
//  🔀 Interconnects performed: \(self.interconnectsPerformed)
//  🔀 Quantum Gate exchanges: \(self.quantumGateExchanges)
//  🛰 Quantum programming bypasses: \(self.quantumProgrammingBypasses)
//  🛡 Magnetic Shielding re-rolls: \(self.magneticShieldingRerolls)

    }
}

extension GameStatistics {
    public static let csvFields: [String] = [
        "turnCounter",
        "winner",
//        "isWin",
//        "componentsCollected",
//        "finalDetectionRate",
//        "engineCardsPlayed",
//        "engineCardsExchanged",
//        "orbitalDefensesEncountered",
//        "orbitalDefensesEvaded",
//        "groundDefensesEncountered",
//        "probesEncountered",
//        "probesEvaded",
//        "quantumEventsTriggered",
//        "eventCardsPlayed",
//        "bennettDrawn",
//        "bennettPlayed",
//        "bitFlipErrorDrawn",
//        "bitFlipErrorPlayed",
//        "heisenbergDrawn",
//        "heisenbergPlayed",
//        "quantumShuffleDrawn",
//        "quantumTunnelDrawn",
//        "quantumTunnelPlayed",
//        "schrödingerDrawn",
//        "spookyActionDrawn",
//        "theMechanicDrawn",
//        "theMechanicPlayed",
//        "waveFunctionCollapseDrawn",
//        "physicalQubitsPerformed",
//        "interconnectsPerformed",
//        "quantumGateExchanges",
//        "quantumProgrammingBypasses",
//        "magneticShieldingRerolls",
        "gameDurationSec",
        "gameDurationMin"
    ]
    
    public static var csvHeader: String {
        return GameStatistics.csvFields.joined(separator: ",")
    }
    
    public var csvDescription: String {
//        return "\(turnCounter),\(winner),\(componentsCollected),\(finalDetectionRate),\(engineCardsPlayed),\(engineCardsExchanged),\(orbitalDefensesEncountered),\(orbitalDefensesEvaded),\(groundDefensesEncountered),\(probesEncountered),\(probesEvaded),\(quantumEventsTriggered),\(eventCardsPlayed),\(bennettDrawn),\(bennettPlayed),\(bitFlipErrorDrawn),\(bitFlipErrorPlayed),\(heisenbergDrawn),\(heisenbergPlayed),\(quantumShuffleDrawn),\(quantumTunnelDrawn),\(quantumTunnelPlayed),\(schrödingerDrawn),\(spookyActionDrawn),\(theMechanicDrawn),\(theMechanicPlayed),\(waveFunctionCollapseDrawn),\(physicalQubitsPerformed),\(interconnectsPerformed),\(quantumGateExchanges),\(quantumProgrammingBypasses),\(magneticShieldingRerolls),\(gameDurationSec),\(gameDurationMin)"
        if let w = self.winner {
            return "\(w),\(gameDurationSec),\(gameDurationMin)"
        } else {
            return ""
        }
    }
}
