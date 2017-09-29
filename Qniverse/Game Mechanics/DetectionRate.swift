//
//  DetectionRate.swift
//  Qniverse
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

//enum DetectionRate {
//    case first
//    case second
//    case third
//    case fourth
//    case fifth
//    case sixth
//    case seventh
//    case last
//}
//
//extension DetectionRate {
//    var value: Int {
//        switch self {
//        case .first:
//            return 1
//        case .second:
//            return 1
//        case .third:
//            return 2
//        case .fourth:
//            return 2
//        case .fifth:
//            return 3
//        case .sixth:
//            return 4
//        case .seventh:
//            return 5
//        case .last:
//            return 6
//        }
//    }
//
//    var next: DetectionRate {
//        switch self {
//        case .first: return .second
//        case .second: return .third
//        case .third: return .fourth
//        case .fourth: return .fifth
//        case .fifth: return .sixth
//        case .sixth: return .seventh
//        case .seventh: return .last
//        case .last: return .last
//        }
//    }
//
//    var previous: DetectionRate {
//        switch self {
//        case .first: return .first
//        case .second: return .first
//        case .third: return .second
//        case .fourth: return .third
//        case .fifth: return .fourth
//        case .sixth: return .fifth
//        case .seventh: return .sixth
//        case .last: return .seventh
//        }
//    }
//}

//enum DetectionRate {
//    case first
//    case second
//    case third
//    case fourth
//    case fifth
//    case sixth
//    case seventh
//    case eighth
//    case nineth
//    case tenth
//    case eleventh
//    case last
//}
//
//extension DetectionRate {
//    var value: Int {
//        switch self {
//        case .first:
//            return 1
//        case .second:
//            return 1
//        case .third:
//            return 1
//        case .fourth:
//            return 2
//        case .fifth:
//            return 2
//        case .sixth:
//            return 2
//        case .seventh:
//            return 3
//        case .eighth:
//            return 3
//        case .nineth:
//            return 4
//        case .tenth:
//            return 4
//        case .eleventh:
//            return 5
//        case .last:
//            return 6
//        }
//    }
//
//    var next: DetectionRate {
//        switch self {
//        case .first: return .second
//        case .second: return .third
//        case .third: return .fourth
//        case .fourth: return .fifth
//        case .fifth: return .sixth
//        case .sixth: return .seventh
//        case .seventh: return .eighth
//        case .eighth: return .nineth
//        case .nineth: return .tenth
//        case .tenth: return .eleventh
//        case .eleventh: return .last
//        case .last: return .last
//        }
//    }
//
//    var previous: DetectionRate {
//        switch self {
//        case .first: return .first
//        case .second: return .first
//        case .third: return .second
//        case .fourth: return .third
//        case .fifth: return .fourth
//        case .sixth: return .fifth
//        case .seventh: return .sixth
//        case .eighth: return .seventh
//        case .nineth: return .eighth
//        case .tenth: return .nineth
//        case .eleventh: return .tenth
//        case .last: return .eleventh
//        }
//    }
//}

struct DetectionRate {
    static let values: [Int] = [1,1,1,2,2,2,3,3,4,4,5,6]
    
    static var first: DetectionRate {
        return DetectionRate(rate: 0)
    }
    
    static var last: DetectionRate {
        return DetectionRate(rate: DetectionRate.values.count - 1)
    }
    
    var rate: Int = 0
    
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
