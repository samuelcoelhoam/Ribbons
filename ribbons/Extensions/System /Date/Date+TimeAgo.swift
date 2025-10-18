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
            let format = NSLocalizedString("%ds", comment: "seconds ago")
            return String(format: format, secondsAgo)
        } else if secondsAgo < hour {
            let format = NSLocalizedString("%dm", comment: "minutes ago")
            return String(format: format, secondsAgo / minute)
        } else if secondsAgo < day {
            let format = NSLocalizedString("%dh", comment: "hours ago")
            return String(format: format, secondsAgo / hour)
        } else if secondsAgo < week {
            let format = NSLocalizedString("%dd", comment: "days ago")
            return String(format: format, secondsAgo / day)
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
            formatter.locale = Locale.current
            return formatter.string(from: self)
        }
    }
}
