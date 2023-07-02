//
//  DetectionRate.swift
//  Entanglion
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

struct DetectionRate {
//    static let values: [Int] = [1,2,2,3,3,4,4,4,5,5,5,6,6,7,7,8] // v1
    static let values: [Int] = [1,2,2,3,3,4,4,5,5,6,7,8] // v2
//    static let values: [Int] = [1,2,3,3,3,4,4,5,5,6,6,7,8] // v3
//    static let values: [Int] = [1,2,2,3,3,4,4,4,5,5,6,6,7,7,8] // v4
//    static let values: [Int] = [1,2,2,3,3,4,4,4,5,5,6,7,8] // v5
//    static let values: [Int] = [1,2,3,4,4,4,5,5,5,6,6,7,8] // v6
//    static let values: [Int] = [1,2,2,3,3,4,4,5,5,5,6,7,8] // v7
//    static let values: [Int] = [1,2,3,4,5,6,7,8,9,10,11,12] // v8
    
    static var first: DetectionRate {
        return DetectionRate(rate: 0)
    }
    
    static var last: DetectionRate {
        return DetectionRate(rate: DetectionRate.values.count - 1)
    }
    
    /// Index into the detection rate scale (e.g. 0..12).
    var rate: Int = 0
    
    /// Value of the detection rate (e.g. "4").
    var value: Int {
        return DetectionRate.values[rate]
    }
    
    var next: DetectionRate {
        var nextRate = DetectionRate(rate: self.rate + 1)
        if nextRate > DetectionRate.last {
            nextRate = DetectionRate.last
        }
        return nextRate
    }
    
    var previous: DetectionRate {
        var prevRate = DetectionRate(rate: self.rate - 1)
        if prevRate < DetectionRate.first {
            prevRate = DetectionRate.first
        }
        return prevRate
    }
}

extension DetectionRate: Comparable {
    static func <(lhs: DetectionRate, rhs: DetectionRate) -> Bool {
        return lhs.rate < rhs.rate
    }
    
    static func ==(lhs: DetectionRate, rhs: DetectionRate) -> Bool {
        return lhs.rate == rhs.rate
    }
}

extension DetectionRate: CustomStringConvertible {
    public var description: String {
        return DetectionRate.values.enumerated().map { (index,element) in
            var value = "\(element)"
            if index == DetectionRate.values.count - 1 {
                value = "X"
            }
            
            if index == self.rate {
                return "[ \(value) ]"
            } else {
                return "\(value)"
            }
        }.joined(separator: " ")
    }
}
