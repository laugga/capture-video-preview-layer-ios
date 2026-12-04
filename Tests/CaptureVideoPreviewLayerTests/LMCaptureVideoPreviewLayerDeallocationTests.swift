/*

 LMCaptureVideoPreviewLayerDeallocationTests.swift
 CaptureVideoPreviewLayer Tests

 Copyright (c) 2016 Luis Laugga.
 Some rights reserved, all wrongs deserved.

*/

import UIKit
import XCTest

@testable import CaptureVideoPreviewLayer

final class LMCaptureVideoPreviewLayerDeallocationTests: XCTestCase {

    func testReleasedLayerDeallocates() {

        weak var releasedLayer: LMCaptureVideoPreviewLayer?

        let mockInternal = MockLMCaptureVideoPreviewLayerInternal()
        mockInternal.sampleBufferImage = UIImage(named: "source-image", in: .module, compatibleWith: nil)

        autoreleasepool {
            let layer = LMCaptureVideoPreviewLayer(session: nil)
            layer.internal = mockInternal
            mockInternal.delegate = layer

            // Drawing with a blur creates the offscreen textures
            layer.bounds = CGRect(x: 0, y: 0, width: 375, height: 667)
            layer.layoutIfNeeded()
            layer.blur = 1.0
            layer.drawPixelBuffer()

            // The layer unpauses its display link, creating it, 0.2 s after the
            // session starts running. With no session, from here on only a tick of the
            // display link reads the sample buffer.
            mockInternal.simulateCaptureSessionDidStartRunningNotification()

            let displayLinkTicked = XCTestExpectation(description: "The display link ticked")
            displayLinkTicked.assertForOverFulfill = false
            mockInternal.sampleBufferWasRead = { displayLinkTicked.fulfill() }
            wait(for: [displayLinkTicked], timeout: 2.0)
            mockInternal.sampleBufferWasRead = nil

            releasedLayer = layer
        }

        // A drawable or command buffer still in flight may hold the layer briefly
        let deallocated = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in releasedLayer == nil },
                                                    object: nil)
        wait(for: [deallocated], timeout: 2.0)
    }
}
