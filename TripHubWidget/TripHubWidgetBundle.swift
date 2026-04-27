//
//  TripHubWidgetBundle.swift
//  TripHubWidget
//
//  Created by Andito Rizkyka Rianto on 19/04/26.
//

import WidgetKit
import SwiftUI

@main
struct TripHubWidgetBundle: WidgetBundle {
    var body: some Widget {
        TripHubWidget()
        TripHubWidgetControl()
        TripHubWidgetLiveActivity()
    }
}
