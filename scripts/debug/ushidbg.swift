import Foundation
DistributedNotificationCenter.default().postNotificationName(.init("com.icemac.UshiNext.debug"), object: CommandLine.arguments[1], userInfo: nil, deliverImmediately: true)
