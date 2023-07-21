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
    
    // score
    var quantumPower: Int = 0
    
    // resources
    var resourcesMined = ResourceStack()
    var resourcesAcquired = ResourceStack()
    var resourcesSpent = ResourceStack()
    
    // pirates
    var piratesHired: Int = 0
    
    // mechanics
    var engineCardsPlayed: Int = 0
    var engineCardsResolved: Int = 0
    var eventCardsDrawn: Int = 0
    var eventCardsPlayed: Int = 0
}

extension TeamStatistics: CustomStringConvertible {
    var description: String {
        return """
        Team \(self.team)
        
                Quantum Power: \(self.quantumPower)
              Resources Mined: \(self.resourcesMined.count) \(self.resourcesMined)
           Resources Acquired: \(self.resourcesAcquired.count) \(self.resourcesAcquired)
              Resources Spent: \(self.resourcesSpent.count) \(self.resourcesSpent)
                Pirates Hired: \(self.piratesHired)
          Engine Cards Played: \(self.engineCardsPlayed)
        Engine Cards Resolved: \(self.engineCardsResolved)
        
        """
    }
}

// MARK: - GameStatistics

struct GameStatistics {
    // overall stats
    var winner: Team?
    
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
