//
//  QuantumComponent.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

struct QuantumComponent {
    enum ComponentType: CaseIterable {
        case physicalQubits
        case qubitInterconnect
        case dilationRefrigerator
        case magneticShielding
        case controlInfrastructure
        case quantumGates
        case quantumProgramming
        case quantumErrorCorrection
    }
    
    let uuid = UUID()
    let componentType: ComponentType
    let quantumPower: Int
    let resourceCost: ResourceStack
    
    init(_ componentType: ComponentType) {
        self.componentType = componentType
        
        switch self.componentType {
        case .physicalQubits:
            self.quantumPower = GameConstants.QC_PHYSICAL_QUBITS_QP
            self.resourceCost = GameConstants.QC_PHYSICAL_QUBITS_COST
            break
        case .qubitInterconnect:
            self.quantumPower = GameConstants.QC_QUBIT_INTERCONNECT_QP
            self.resourceCost = GameConstants.QC_QUBIT_INTERCONNECT_COST
            break
        case .dilationRefrigerator:
            self.quantumPower = GameConstants.QC_DILATION_REFRIGERATOR_QP
            self.resourceCost = GameConstants.QC_DILATION_REFRIGERATOR_COST
            break
        case .magneticShielding:
            self.quantumPower = GameConstants.QC_MAGNETIC_SHIELDING_QP
            self.resourceCost = GameConstants.QC_MAGNETIC_SHIELDING_COST
            break
        case .controlInfrastructure:
            self.quantumPower = GameConstants.QC_CONTROL_INFRASTRUCTURE_QP
            self.resourceCost = GameConstants.QC_CONTROL_INFRASTRUCTURE_COST
            break
        case .quantumGates:
            self.quantumPower = GameConstants.QC_QUANTUM_GATES_QP
            self.resourceCost = GameConstants.QC_QUANTUM_GATES_COST
            break
        case .quantumProgramming:
            self.quantumPower = GameConstants.QC_QUANTUM_PROGRAMMING_QP
            self.resourceCost = GameConstants.QC_QUANTUM_PROGRAMMING_COST
            break
        case .quantumErrorCorrection:
            self.quantumPower = GameConstants.QC_QUANTUM_ERROR_CORRECTION_QP
            self.resourceCost = GameConstants.QC_QUANTUM_ERROR_CORRECTION_COST
            break
        }
    }
}

extension QuantumComponent: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.uuid)
    }
    
    static func ==(lhs: QuantumComponent, rhs: QuantumComponent) -> Bool {
        return lhs.uuid == rhs.uuid
    }
}

extension QuantumComponent: CustomStringConvertible {
    public var description: String {
        switch self.componentType {
        case .physicalQubits: return "Physical Qubits"
        case .qubitInterconnect: return "Qubit Interconnect"
        case .dilationRefrigerator: return "Dilation Refrigerator"
        case .quantumGates: return "Quantum Gates"
        case .quantumProgramming: return "Quantum Programming"
        case .quantumErrorCorrection: return "Quantum Error Correction"
        case .controlInfrastructure: return "Control Infrastructure"
        case .magneticShielding: return "Magnetic Shielding"
        }
    }
}

extension Set where Element == QuantumComponent {
    func containsComponent(ofType componentType: QuantumComponent.ComponentType) -> Bool {
        for component in self {
            if component.componentType == componentType {
                return true
            }
        }
        return false
    }
}
