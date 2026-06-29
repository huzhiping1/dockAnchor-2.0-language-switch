//
//  AppSettings.swift
//  DockAnchor
//
//  Created by Bradley Wyatt on 7/2/25.
//  Copyright © 2025 Bradley Wyatt.
//  Modified by Dave J. on 1/13/26.
//

import Foundation
import SwiftUI
import ServiceManagement

enum AppLanguage: String, CaseIterable, Identifiable {
    case chinese = "zh-Hans"
    case english = "en"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chinese:
            return "中文"
        case .english:
            return "English"
        }
    }
}

enum AppTextKey {
    case permissionsRequired
    case permissionsDescription
    case openSystemSettings
    case waitingForPermission
    case currentAnchor
    case anchorSavedForCurrentSetup
    case stop
    case start
    case setAnchorHere
    case holdOptionToUnlock
    case startup
    case launchAtLogin
    case runInBackground
    case appearance
    case showMenuBarIcon
    case hideFromDock
    case language
    case hideIconFooter
    case quitDockAnchor
    case showDockAnchor
    case stopProtection
    case startProtection
    case protectionActive
    case protectionInactive
    case setAnchorToCurrentScreen
    case openSettings
    case quit
    case notSet
    case ready
    case defaultSuffix
    case eventTapFailed
    case protectionStopped
    case temporarilyUnlocked
    case logStartingServices
    case logScreenParametersChanged
    case logNoSavedAnchor
}

struct AppText {
    static func text(_ key: AppTextKey, language: AppLanguage = AppSettings.shared.language) -> String {
        switch language {
        case .chinese:
            switch key {
            case .permissionsRequired: return "需要权限"
            case .permissionsDescription: return "DockAnchor 需要辅助功能权限以：\n1. 检测鼠标位置\n2. 阻止 Dock 移动\n3. 检测 'Option' 键以临时解锁"
            case .openSystemSettings: return "打开系统设置"
            case .waitingForPermission: return "正在等待授权..."
            case .currentAnchor: return "当前锚点"
            case .anchorSavedForCurrentSetup: return "此锚点已为当前显示器配置保存。"
            case .stop: return "停止"
            case .start: return "启动"
            case .setAnchorHere: return "设为当前锚点"
            case .holdOptionToUnlock: return "按住 'Option' 可临时解锁"
            case .startup: return "启动"
            case .launchAtLogin: return "登录时启动"
            case .runInBackground: return "后台运行"
            case .appearance: return "外观"
            case .showMenuBarIcon: return "显示菜单栏图标"
            case .hideFromDock: return "从 Dock 隐藏"
            case .language: return "语言"
            case .hideIconFooter: return "如果隐藏图标，请重新启动应用以恢复设置。"
            case .quitDockAnchor: return "退出 DockAnchor"
            case .showDockAnchor: return "显示 DockAnchor"
            case .stopProtection: return "停止保护"
            case .startProtection: return "启动保护"
            case .protectionActive: return "保护已启动"
            case .protectionInactive: return "保护未启动"
            case .setAnchorToCurrentScreen: return "将当前屏幕设为锚点"
            case .openSettings: return "打开设置..."
            case .quit: return "退出"
            case .notSet: return "未设置"
            case .ready: return "准备就绪"
            case .defaultSuffix: return "（默认）"
            case .eventTapFailed: return "无法创建事件监听，请检查权限。"
            case .protectionStopped: return "保护已停止"
            case .temporarilyUnlocked: return "已临时解锁（按住 Option）"
            case .logStartingServices: return "🚀 正在启动 DockAnchor 服务..."
            case .logScreenParametersChanged: return "📺 屏幕参数已变化，正在重新评估当前环境..."
            case .logNoSavedAnchor: return "⚠️ 当前环境没有已保存的锚点。"
            }
        case .english:
            switch key {
            case .permissionsRequired: return "Permissions Required"
            case .permissionsDescription: return "DockAnchor needs Accessibility access to:\n1. Detect mouse position\n2. Block Dock movement\n3. Detect the 'Option' key for unlocking"
            case .openSystemSettings: return "Open System Settings"
            case .waitingForPermission: return "Waiting for permission..."
            case .currentAnchor: return "CURRENT ANCHOR"
            case .anchorSavedForCurrentSetup: return "This anchor is saved for your current monitor setup."
            case .stop: return "Stop"
            case .start: return "Start"
            case .setAnchorHere: return "Set Anchor Here"
            case .holdOptionToUnlock: return "Hold 'Option' to temporarily unlock"
            case .startup: return "Startup"
            case .launchAtLogin: return "Launch at Login"
            case .runInBackground: return "Run in Background"
            case .appearance: return "Appearance"
            case .showMenuBarIcon: return "Show Menu Bar Icon"
            case .hideFromDock: return "Hide from Dock"
            case .language: return "Language"
            case .hideIconFooter: return "If you hide the icon, relaunch the app to restore settings."
            case .quitDockAnchor: return "Quit DockAnchor"
            case .showDockAnchor: return "Show DockAnchor"
            case .stopProtection: return "Stop Protection"
            case .startProtection: return "Start Protection"
            case .protectionActive: return "Protection Active"
            case .protectionInactive: return "Protection Inactive"
            case .setAnchorToCurrentScreen: return "Set Anchor to Current Screen"
            case .openSettings: return "Open Settings..."
            case .quit: return "Quit"
            case .notSet: return "None"
            case .ready: return "Ready"
            case .defaultSuffix: return " (Default)"
            case .eventTapFailed: return "Failed to create Event Tap. Check Permissions."
            case .protectionStopped: return "Protection Stopped"
            case .temporarilyUnlocked: return "UNLOCKED (Option Held)"
            case .logStartingServices: return "🚀 Starting DockAnchor Services..."
            case .logScreenParametersChanged: return "📺 Screen parameters changed. Re-evaluating environment..."
            case .logNoSavedAnchor: return "⚠️ No saved anchor for this environment."
            }
        }
    }

    static func anchoredTo(_ displayName: String, language: AppLanguage = AppSettings.shared.language) -> String {
        switch language {
        case .chinese:
            return "已锚定到：\(displayName)"
        case .english:
            return "Anchored to: \(displayName)"
        }
    }

    static func restoredAnchor(_ displayName: String, language: AppLanguage = AppSettings.shared.language) -> String {
        switch language {
        case .chinese:
            return "已恢复锚点：\(displayName)"
        case .english:
            return "Restored Anchor: \(displayName)"
        }
    }

    static func defaultedTo(_ displayName: String, language: AppLanguage = AppSettings.shared.language) -> String {
        switch language {
        case .chinese:
            return "已默认锚定到：\(displayName)"
        case .english:
            return "Defaulted to: \(displayName)"
        }
    }

    static func loginItemUpdateFailed(_ error: Error, language: AppLanguage = AppSettings.shared.language) -> String {
        switch language {
        case .chinese:
            return "更新登录项失败：\(error)"
        case .english:
            return "Failed to update login item: \(error)"
        }
    }

    static func displayMapRefreshed(_ displayNames: [String], language: AppLanguage = AppSettings.shared.language) -> String {
        switch language {
        case .chinese:
            return "🖥️ 显示器映射已刷新：\(displayNames)"
        case .english:
            return "🖥️ Display Map Refreshed: \(displayNames)"
        }
    }

    static func savedCollection(signature: String, anchorPersistentID: String, language: AppLanguage = AppSettings.shared.language) -> String {
        switch language {
        case .chinese:
            return "✅ 已保存配置：环境 [\(signature)] -> 锚点 [\(anchorPersistentID)]"
        case .english:
            return "✅ Saved Collection: Environment [\(signature)] -> Anchor [\(anchorPersistentID)]"
        }
    }

    static func displayName(for name: String, isBuiltIn: Bool, language: AppLanguage = AppSettings.shared.language) -> String {
        if isBuiltIn {
            switch (language, name) {
            case (.chinese, "Built-in Retina Display"):
                return "内建 Retina 显示器"
            case (.chinese, "Built-in Display"):
                return "内建显示器"
            case (.chinese, "Color LCD"):
                return "内建 LCD 显示器"
            default:
                break
            }
        }

        if name == "Unknown" {
            return language == .chinese ? "未知显示器" : "Unknown"
        }

        return name
    }
}

class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    @Published var startAtLogin: Bool {
        didSet {
            UserDefaults.standard.set(startAtLogin, forKey: "startAtLogin")
            updateLoginItem()
        }
    }
    
    @Published var runInBackground: Bool {
        didSet {
            UserDefaults.standard.set(runInBackground, forKey: "runInBackground")
        }
    }
    
    @Published var showStatusIcon: Bool {
        didSet {
            UserDefaults.standard.set(showStatusIcon, forKey: "showStatusIcon")
        }
    }
    
    @Published var hideFromDock: Bool {
        didSet {
            UserDefaults.standard.set(hideFromDock, forKey: "hideFromDock")
            if hideFromDock {
                NSApp.setActivationPolicy(.accessory)
            } else {
                NSApp.setActivationPolicy(.regular)
            }
        }
    }

    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "language")
            DockMonitor.shared.refreshLocalizedText()
            MenuBarManager.shared.updateMenu()
        }
    }
    
    init() {
        self.runInBackground = UserDefaults.standard.object(forKey: "runInBackground") as? Bool ?? true
        self.showStatusIcon = UserDefaults.standard.object(forKey: "showStatusIcon") as? Bool ?? true
        self.hideFromDock = UserDefaults.standard.object(forKey: "hideFromDock") as? Bool ?? false
        if let savedLanguage = UserDefaults.standard.string(forKey: "language"),
           let language = AppLanguage(rawValue: savedLanguage) {
            self.language = language
        } else {
            self.language = .chinese
        }
        
        let currentStatus = SMAppService.mainApp.status == .enabled
        self.startAtLogin = currentStatus
    }

    func text(_ key: AppTextKey) -> String {
        AppText.text(key, language: language)
    }
    
    private func updateLoginItem() {
        do {
            if startAtLogin {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print(AppText.loginItemUpdateFailed(error, language: language))
        }
    }
}
