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
    
    mutating func purchase(_ component: QuantumComponent) {
        self.quantumComponents.remove(component)
    }
    
    mutating func refund(_ component: QuantumComponent) {
        self.quantumComponents.insert(component)
    }
}

extension QuantumDepot: CustomStringConvertible {
    var description: String {
        return self.quantumComponents.map({ $0.description + "\n" }).reduce("") { (a,b) in a + b }
    }
}
