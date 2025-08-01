//
//  PrayerFriendWidgetBundle.swift
//  PrayerFriendWidget
//
//  Created by 이서현 on 8/1/25.
//

import WidgetKit
import SwiftUI

@main
struct PrayerFriendWidgetBundle: WidgetBundle {
    var body: some Widget {
        PrayerFriendWidget()
        PrayerFriendWidgetControl()
        PrayerFriendWidgetLiveActivity()
    }
}
