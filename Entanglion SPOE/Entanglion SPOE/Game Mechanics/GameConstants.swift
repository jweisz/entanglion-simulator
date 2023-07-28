//
//  GameConstants.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/6/23.
//

import Foundation

class GameConstants {
    enum WinCondition {
        case rounds
        case quantumPower
    }
    
    static let WIN_CONDITION: WinCondition = .rounds
    
    // Different ways to end the game
    /// Number of rounds in the game
    static let NUM_ROUNDS: Int = 12
    
    /// Quantum power needed for win
    static let QUANTUM_POWER_FOR_WIN: Int = 12
    
    /// Maximum number of resources a planet can carry (ignoring jettison)
    static let MAX_PLANET_RESOURCES: Int = 3
    
    /// Number of H cards in the deck
    static let NUM_H_CARDS: Int = 8
    
    /// Number of CNOT cards in the deck
    static let NUM_CNOT_CARDS: Int = 7
    
    /// Number of X cards in the deck
    static let NUM_X_CARDS: Int = 5
    
    /// Number of SWAP cards in the deck
    static let NUM_SWAP_CARDS: Int = 3
    
    /// Number of engine cards in the hand
    static let NUM_ENGINE_CARDS_IN_HAND: Int = 3
    
    /// Number of slots on the engine card tracks
    static let ENGINE_CARD_TRACK_SLOTS: Int = 6
    
    // quantum component QP & resource costs
    static let QC_PHYSICAL_QUBITS_QP: Int          = 1
    static let QC_PHYSICAL_QUBITS_COST             = ResourceStack(copper: 2)
    static let QC_QUBIT_INTERCONNECT_QP: Int       = 1
    static let QC_QUBIT_INTERCONNECT_COST          = ResourceStack(he3: 2)
    static let QC_DILATION_REFRIGERATOR_QP: Int    = 3
    static let QC_DILATION_REFRIGERATOR_COST       = ResourceStack(copper: 2, he3: 2)
    static let QC_MAGNETIC_SHIELDING_QP: Int       = 3
    static let QC_MAGNETIC_SHIELDING_COST          = ResourceStack(he3: 3, niodium: 1)
    static let QC_CONTROL_INFRASTRUCTURE_QP: Int   = 3
    static let QC_CONTROL_INFRASTRUCTURE_COST      = ResourceStack(copper: 2, niodium: 2)
    static let QC_QUANTUM_GATES_QP: Int            = 4
    static let QC_QUANTUM_GATES_COST               = ResourceStack(copper: 2, he3: 1, niodium: 2)
    static let QC_QUANTUM_PROGRAMMING_QP: Int      = 4
    static let QC_QUANTUM_PROGRAMMING_COST         = ResourceStack(copper: 2, he3: 2, niodium: 1)
    static let QC_QUANTUM_ERROR_CORRECTION_QP: Int = 5
    static let QC_QUANTUM_ERROR_CORRECTION_COST    = ResourceStack(copper: 1, he3: 1, niodium: 4)
    
    /// Number of hireable pirates at each outpost
    static let NUM_PIRATES_PER_OUTPOST: Int = 3
    
    /// Number of resources received when a planet is discovered
    static let NUM_DISCOVERED_RESOURCES: Int = 2
    
    /// Number of resources to hire a pirate
    static let HIRE_PIRATE_COST: Int = 3
    
    /// Number of pirates allowed per team
    static let MAX_PIRATES_PER_TEAM: Int = 3
    
    /// Number of cargo bay slots per team
    static let MAX_RESOURCES_PER_TEAM: Int = 6
    
    /// Directory to store simulation files
    static let SIMULATION_DIR = "entanglion_spoe_ai"
    static let GAME_STATE_LOG = "state_log.txt"
}
