//
//  QuantumDepot.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//

import Foundation

struct QuantumDepot {
    let uuid = UUID()
    
    var quantumComponents: Set<QuantumComponent> = []
    
    var logger: EventLogger?
    
    init() {
        for c in QuantumComponent.ComponentType.allCases {
            self.quantumComponents.insert(QuantumComponent(c))
        }
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
    }
    
    mutating func purchase(component c: QuantumComponent) {
        self.quantumComponents.remove(c)
    }
    
    mutating func refund(component c: QuantumComponent) {
        self.quantumComponents.insert(c)
    }
}

extension QuantumDepot: CustomStringConvertible {
    var description: String {
        return self.quantumComponents.map({ $0.description + "\n" }).reduce("") { (a,b) in a + b }
    }
}
