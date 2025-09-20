//
//  Date+TimeAgo.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 19/09/25.
//

import Foundation

extension Date {
    func timeAgoDisplay() -> String {
        let now = Date()
        let secondsAgo = Int(now.timeIntervalSince(self))

        let minute = 60
        let hour = 60 * minute
        let day = 24 * hour
        let week = 7 * day

        if secondsAgo < minute {
            return "\(secondsAgo)s"
        } else if secondsAgo < hour {
            return "\(secondsAgo / minute)m"
        } else if secondsAgo < day {
            return "\(secondsAgo / hour)h"
        } else if secondsAgo < week {
            return "\(secondsAgo / day)d"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "d 'de' MMMM"
            formatter.locale = Locale(identifier: "en")
            return formatter.string(from: self)
        }
    }
}
