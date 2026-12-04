/*

 LMCaptureVideoPreviewLayerHijackTests.swift
 CaptureVideoPreviewLayer Tests

 Copyright (c) 2016 Luis Laugga.
 Some rights reserved, all wrongs deserved.

*/

import AVFoundation
import XCTest

@testable import CaptureVideoPreviewLayer

final class LMCaptureVideoPreviewLayerHijackTests: XCTestCase {

    /// Stands in for a session that already holds a video data output: a real one
    /// would refuse a second, so the pipeline hijacks the one it has.
    private final class SessionWithVideoDataOutput: AVCaptureSession {
        override func canAddOutput(_ output: AVCaptureOutput) -> Bool { false }
    }

    private final class AppSampleBufferDelegate: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate {}

    private var session: SessionWithVideoDataOutput!
    private var output: AVCaptureVideoDataOutput!
    private var appDelegate: AppSampleBufferDelegate!
    private var appQueue: DispatchQueue!

    override func setUp() {
        super.setUp()

        session = SessionWithVideoDataOutput()
        output = AVCaptureVideoDataOutput()
        session.addOutput(output)
        appDelegate = AppSampleBufferDelegate()
        appQueue = DispatchQueue(label: "LMCaptureVideoPreviewLayerHijackTests.appQueue")
        output.setSampleBufferDelegate(appDelegate, queue: appQueue)
    }

    override func tearDown() {
        session = nil
        output = nil
        appDelegate = nil
        appQueue = nil

        super.tearDown()
    }

    func testReleasedLayerHandsTheOutputBackToTheApp() {

        var layer: LMCaptureVideoPreviewLayer? = makeLayer()
        assertDelegate(is: layer?.internal, "The layer hijacks the output")

        release(&layer)

        assertDelegate(is: appDelegate)
        XCTAssertTrue(output.sampleBufferCallbackQueue === appQueue)
    }

    func testReleasedLaterLayerHandsTheOutputBackToTheEarlierOne() {

        let earlierLayer = makeLayer()
        var laterLayer: LMCaptureVideoPreviewLayer? = makeLayer()
        assertDelegate(is: laterLayer?.internal, "The later layer hijacks the output")

        release(&laterLayer)

        assertDelegate(is: earlierLayer.internal)
    }

    func testReleasedEarlierLayerLeavesTheLaterOneForwardingToTheApp() {

        var earlierLayer: LMCaptureVideoPreviewLayer? = makeLayer()
        var laterLayer: LMCaptureVideoPreviewLayer? = makeLayer()

        // The later layer keeps the output, and forwards to the app once it goes too
        release(&earlierLayer)
        assertDelegate(is: laterLayer?.internal)

        release(&laterLayer)
        assertDelegate(is: appDelegate)
        XCTAssertTrue(output.sampleBufferCallbackQueue === appQueue)
    }

    private func makeLayer() -> LMCaptureVideoPreviewLayer {
        autoreleasepool { LMCaptureVideoPreviewLayer(session: session) }
    }

    /// Lets go of the layer and waits for it to be deallocated: the implicit Core
    /// Animation transaction its session change opened holds it until the run loop turns
    private func release(_ layer: inout LMCaptureVideoPreviewLayer?,
                         file: StaticString = #filePath, line: UInt = #line) {
        weak var releasedLayer = layer
        autoreleasepool { layer = nil }

        let deallocated = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in releasedLayer == nil },
                                                    object: nil)
        wait(for: [deallocated], timeout: 2.0)
    }

    /// The output's getter returns its delegate autoreleased, so reading it outside a
    /// pool of its own would keep a pipeline alive until the test ends
    private func assertDelegate(is expected: AnyObject?, _ message: String = "",
                                file: StaticString = #filePath, line: UInt = #line) {
        autoreleasepool {
            XCTAssertTrue(output.sampleBufferDelegate === expected, message, file: file, line: line)
        }
    }
}
