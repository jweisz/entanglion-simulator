//
//  QuantumComponent.swift
//  Entanglion
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

struct QuantumComponent {
    enum ComponentType {
        case physicalQubits
        case qubitInterconnect
        case dilationRefrigerator
        case quantumGates
        case quantumProgramming
        case quantumErrorCorrection
        case controlInfrastructure
        case magneticShielding
    }
    
    let uuid = UUID()
    let componentType: ComponentType
    
    init(_ componentType: ComponentType) {
        self.componentType = componentType
    }
}

extension QuantumComponent: Hashable {
//    var hashValue: Int {
//        return self.uuid.hashValue
//    }
    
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
