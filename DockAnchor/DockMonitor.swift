//
//  DockMonitor.swift
//  DockAnchor
//
//  Created by Bradley Wyatt on 7/2/25.
//  Copyright © 2025 Bradley Wyatt.
//  Modified by Dave J. on 1/13/26.
//

import Foundation
import Cocoa
import CoreGraphics
import Combine

private enum DockStatusKind {
    case ready
    case anchoredTo
    case restoredAnchor
    case defaultedTo
    case eventTapFailed
    case protectionActive
    case protectionStopped
    case temporarilyUnlocked
}

class DockMonitor: ObservableObject {
    static let shared = DockMonitor()
    
    @Published var isActive = false
    @Published var anchoredDisplayName: String = AppText.text(.notSet)
    @Published var statusMessage = AppText.text(.ready)
    @Published var isUnlockedTemporarily = false
    
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var anchorDisplay: HardwareDisplay?
    private var isDefaultAnchor = false
    private var statusKind: DockStatusKind = .ready
    private var statusDisplayID: String?
    private var globalMonitor: Any?
    
    init() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScreenChange),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }
    
    // MARK: - Anchor Logic
    
    @objc private func handleScreenChange() {
        print(AppText.text(.logScreenParametersChanged))
        DisplayManager.shared.refreshHardwareMap()
        restoreSavedAnchor()
    }
    
    func setAnchorToCurrentMouseDisplay() {
        let mouseLoc = NSEvent.mouseLocation
        if let screen = NSScreen.screens.first(where: { NSMouseInRect(mouseLoc, $0.frame, false) }),
           let displayID = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID {
            
            if let hwDisplay = DisplayManager.shared.getDisplayByDirectID(displayID) {
                self.anchorDisplay = hwDisplay
                self.isDefaultAnchor = false
                refreshAnchorDisplayName()
                DisplayManager.shared.saveAnchorForCurrentEnvironment(anchorPersistentID: hwDisplay.id)
                updateStatus(.anchoredTo, display: hwDisplay)
            }
        }
    }
    
    func restoreSavedAnchor() {
        if let savedDisplay = DisplayManager.shared.getSavedAnchorForCurrentEnvironment() {
            self.anchorDisplay = savedDisplay
            self.isDefaultAnchor = false
            refreshAnchorDisplayName()
            updateStatus(.restoredAnchor, display: savedDisplay)
        } else {
            if let mainScreen = DisplayManager.shared.currentDisplays.first(where: { $0.isBuiltIn }) ?? DisplayManager.shared.currentDisplays.first {
                self.anchorDisplay = mainScreen
                self.isDefaultAnchor = true
                refreshAnchorDisplayName()
                updateStatus(.defaultedTo, display: mainScreen)
            }
        }
    }
    
    // MARK: - Protection Logic
    
    func toggleProtection() {
        if isActive {
            stopMonitoring()
        } else {
            startMonitoring()
        }
    }
    
    func startMonitoring() {
        guard !isActive else { return }
        
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleFlagsChanged(event)
        }
        
        let eventMask = (1 << CGEventType.mouseMoved.rawValue) | (1 << CGEventType.leftMouseDragged.rawValue)
        let observer = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                let monitor = Unmanaged<DockMonitor>.fromOpaque(refcon!).takeUnretainedValue()
                return monitor.handleMouseEvent(proxy: proxy, type: type, event: event)
            },
            userInfo: observer
        ) else {
            updateStatus(.eventTapFailed)
            return
        }
        
        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        
        isActive = true
        updateStatus(.protectionActive)
    }
    
    func stopMonitoring() {
        guard isActive else { return }
        
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            eventTap = nil
        }
        if let src = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), src, .commonModes)
            runLoopSource = nil
        }
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
        }
        
        isActive = false
        updateStatus(.protectionStopped)
    }
    
    // MARK: - Event Handling
    
    private func handleFlagsChanged(_ event: NSEvent) {
        let isOptionHeld = event.modifierFlags.contains(.option)
        DispatchQueue.main.async {
            if isOptionHeld != self.isUnlockedTemporarily {
                self.isUnlockedTemporarily = isOptionHeld
                self.updateStatus(isOptionHeld ? .temporarilyUnlocked : .protectionActive)
            }
        }
    }
    
    private func handleMouseEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if isUnlockedTemporarily { return Unmanaged.passUnretained(event) }
        guard let anchorID = anchorDisplay?.directDisplayID else { return Unmanaged.passUnretained(event) }
        
        let location = event.location
        
        for screen in NSScreen.screens {
            guard let screenID = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID else { continue }
            
            if screenID == anchorID { continue }
            
            let bounds = CGDisplayBounds(screenID)
            
            if location.x >= bounds.minX && location.x <= bounds.maxX {
                if location.y >= bounds.minY && location.y <= bounds.maxY {
                    let bottomThreshold = bounds.maxY - 15
                    if location.y >= bottomThreshold {
                        return nil
                    }
                }
            }
        }
        
        return Unmanaged.passUnretained(event)
    }
    
    func refreshLocalizedText() {
        DisplayManager.shared.refreshHardwareMap()

        if let anchorID = anchorDisplay?.id,
           let updatedDisplay = DisplayManager.shared.getDisplayByPersistentID(anchorID) {
            anchorDisplay = updatedDisplay
        }

        refreshAnchorDisplayName()
        updateStatusMessage()
    }

    private func refreshAnchorDisplayName() {
        if let display = anchorDisplay {
            anchoredDisplayName = display.name + (isDefaultAnchor ? AppText.text(.defaultSuffix) : "")
        } else {
            anchoredDisplayName = AppText.text(.notSet)
        }
    }

    private func updateStatus(_ kind: DockStatusKind, display: HardwareDisplay? = nil) {
        statusKind = kind
        if let display = display {
            statusDisplayID = display.id
        }
        updateStatusMessage()
    }

    private func updateStatusMessage() {
        let msg = localizedStatusMessage()
        DispatchQueue.main.async {
            self.statusMessage = msg
        }
    }

    private func localizedStatusMessage() -> String {
        let display = statusDisplayID.flatMap { DisplayManager.shared.getDisplayByPersistentID($0) } ?? anchorDisplay
        let displayName = display?.name ?? AppText.text(.notSet)

        switch statusKind {
        case .ready:
            return AppText.text(.ready)
        case .anchoredTo:
            return AppText.anchoredTo(displayName)
        case .restoredAnchor:
            return AppText.restoredAnchor(displayName)
        case .defaultedTo:
            return AppText.defaultedTo(displayName)
        case .eventTapFailed:
            return AppText.text(.eventTapFailed)
        case .protectionActive:
            return AppText.text(.protectionActive)
        case .protectionStopped:
            return AppText.text(.protectionStopped)
        case .temporarilyUnlocked:
            return AppText.text(.temporarilyUnlocked)
        }
    }
}
