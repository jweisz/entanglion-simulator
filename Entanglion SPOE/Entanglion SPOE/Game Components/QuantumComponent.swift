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
            self.quantumPower = 1
            self.resourceCost = ResourceStack(copper: 2)
            break
        case .qubitInterconnect:
            self.quantumPower = 1
            self.resourceCost = ResourceStack(he3: 2)
            break
        case .dilationRefrigerator:
            self.quantumPower = 3
            self.resourceCost = ResourceStack(copper: 2, he3: 2)
            break
        case .magneticShielding:
            self.quantumPower = 3
            self.resourceCost = ResourceStack(he3: 3, niodium: 1)
            break
        case .controlInfrastructure:
            self.quantumPower = 3
            self.resourceCost = ResourceStack(copper: 2, niodium: 2)
            break
        case .quantumGates:
            self.quantumPower = 4
            self.resourceCost = ResourceStack(copper: 2, he3: 1, niodium: 2)
            break
        case .quantumProgramming:
            self.quantumPower = 4
            self.resourceCost = ResourceStack(copper: 2, he3: 2, niodium: 1)
            break
        case .quantumErrorCorrection:
            self.quantumPower = 5
            self.resourceCost = ResourceStack(copper: 1, he3: 1, niodium: 4)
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
