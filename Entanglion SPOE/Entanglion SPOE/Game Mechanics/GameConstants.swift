//
//  GameConstants.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/6/23.
//

import Foundation

class GameConstants {
    // number of rounds in the game
    static let NUM_ROUNDS: Int = 6
    
    // maximum number of resources a planet can carry (ignoring jettison)
    static let MAX_PLANET_RESOURCES: Int = 3
    
    // number of engine cards in the deck
    static let NUM_H_CARDS: Int = 8
    static let NUM_CNOT_CARDS: Int = 7
    static let NUM_X_CARDS: Int = 5
    static let NUM_SWAP_CARDS: Int = 3
    
    // number of engine cards in the hand
    static let NUM_ENGINE_CARDS_IN_HAND: Int = 3
    
    // number of slots on the engine card tracks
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
    
    // number of hireable pirates at each outpost
    static let NUM_PIRATES_PER_OUTPOST: Int = 3
    
    // simulation directories & files
    static let SIMULATION_DIR = "entanglion_spoe_ai"
    static let GAME_STATE_LOG = "state_log.txt"
}
