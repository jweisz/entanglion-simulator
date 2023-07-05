//
//  EntanglionStatistics.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

struct GameStatistics {
    // overall stats
    var turnCounter: Int = 0
    var winner: Team?
//    // gameplay
//    var engineCardsPlayed: Int = 0
//    var engineCardsExchanged: Int = 0
//    // defenses
//    var orbitalDefensesEncountered: Int = 0
//    var orbitalDefensesEvaded: Int = 0
//    var groundDefensesEncountered: Int = 0
//    // probes
//    var probesEncountered: Int = 0
//    var probesEvaded: Int = 0
//    // quantum events
//    var quantumEventsTriggered: Int = 0
//    var eventCardsPlayed: Int = 0
//    var bennettDrawn: Int = 0
//    var bennettPlayed: Int = 0
//    var bitFlipErrorDrawn: Int = 0
//    var bitFlipErrorPlayed: Int = 0
//    var heisenbergDrawn: Int = 0
//    var heisenbergPlayed: Int = 0
//    var quantumShuffleDrawn: Int = 0
//    var quantumTunnelDrawn: Int = 0
//    var quantumTunnelPlayed: Int = 0
//    var schrödingerDrawn: Int = 0
//    var spookyActionDrawn: Int = 0
//    var theMechanicDrawn: Int = 0
//    var theMechanicPlayed: Int = 0
//    var waveFunctionCollapseDrawn: Int = 0
//    // quantum components
//    var physicalQubitsPerformed: Int = 0
//    var interconnectsPerformed: Int = 0
//    var quantumGateExchanges: Int = 0
//    var quantumProgrammingBypasses: Int = 0
//    var magneticShieldingRerolls: Int = 0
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
        var emoji = ""
        if let w = self.winner {
            emoji = w.color == .redBlue ? "🔴🔵" : "🟡🟢"
        }
        
        return """
\(emoji) Team \(self.winner?.name ?? "UNKONWN") won after \(self.turnCounter) turns.

Game Duration
        Turns: \(self.turnCounter)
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
        return "\(turnCounter),\(winner),\(gameDurationSec),\(gameDurationMin)"
    }
}
