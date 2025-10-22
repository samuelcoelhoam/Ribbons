//
//  AppDelegate.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 07/08/25.
//

import Foundation
import SwiftUI
import BackgroundTasks
import FirebaseAuth
import Firebase
import UserNotifications
import CloudKit

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    let pushVM = PushNotificatioinViewModel()
    
    // MARK: - App Launch
    func application(_ application: UIApplication,

        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
         registerBackgroundTasks()
         
         let center = UNUserNotificationCenter.current()
         center.delegate = self
        
        
        pushVM.requestNotificationPermission()
        application.registerForRemoteNotifications()

         return true
     }
    
    // MARK: - Remote Notifications
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        // Necessário para Phone Auth com Firebase
        Auth.auth().setAPNSToken(deviceToken, type: .sandbox) // troque para .prod em produção
        
        // Apenas para debug
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let token = tokenParts.joined()
        print("Device Token: \(token)")
    }

    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Erro ao registrar push: \(error)")
    }
    
    func application(_ application: UIApplication,
                     didReceiveRemoteNotification notification: [AnyHashable : Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        
        if Auth.auth().canHandleNotification(notification) {
            completionHandler(.noData)
            return
        }
        
        if let ckNotification = CKNotification(fromRemoteNotificationDictionary: notification) {

               switch ckNotification.notificationType {
               case .query:
                   // Notificação de criação/atualização de registro
                   if let queryNotification = ckNotification as? CKQueryNotification,
                      let recordFields = queryNotification.recordFields,
                      let chatId = recordFields["chatId"] as? String {

                       if ChatState.shared.currentActiveChatId == chatId {
                           // Usuário está vendo o chat → ignorar notificação
                           completionHandler(.noData)
                       } else {
                           // Usuário não está no chat → postar notificação interna para ViewModel reagir
                           NotificationCenter.default.post(name: .chatDidReceiveMessage, object: nil, userInfo: ["chatId": chatId])
                           completionHandler(.newData)
                       }
                   } else {
                       completionHandler(.newData)
                   }

               default:
                   completionHandler(.newData)
               }
               
               return
           }

        
        // Tratar outras notificações do app aqui
        completionHandler(.newData)
    }
    
    // MARK: - Notification Center Delegate
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
    
    // MARK: - Scene
    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let sceneConfig: UISceneConfiguration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        sceneConfig.delegateClass = SceneDelegate.self
        return sceneConfig
    }
    
    // MARK: - Background Tasks
    func registerBackgroundTasks() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "jessicasouza.ribbonss.syncMusic", using: nil) { task in
            self.handleMusicRefresh(task: task as! BGAppRefreshTask)
        }
        
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "jessicasouza.ribbonss.syncBooks", using: nil) { task in
            self.handleBookRefresh(task: task as! BGAppRefreshTask)
        }
        
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "jessicasouza.ribbonss.syncGames", using: nil) { task in
            self.handleGameRefresh(task: task as! BGAppRefreshTask)
        }
        
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "jessicasouza.ribbonss.syncVideos", using: nil) { task in
            self.handleVideoRefresh(task: task as! BGAppRefreshTask)
        }
        
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "jessicasouza.ribbonss.syncChannels", using: nil) { task in
            self.handleChannelRefresh(task: task as! BGAppRefreshTask)
        }
        
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "jessicasouza.ribbonss.syncMatches", using: nil) { task in
            self.handleMatchesSync(task: task as! BGAppRefreshTask)
        }
    }
    
    func scheduleMusicRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: "jessicasouza.ribbonss.syncMusic")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 3 * 60 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
    
    func scheduleBookRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: "jessicasouza.ribbonss.syncBooks")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 3 * 24 * 60 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
    
    func scheduleGameRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: "jessicasouza.ribbonss.syncGames")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 24 * 60 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
    
    func scheduleVideoRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: "jessicasouza.ribbonss.syncVideos")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 24 * 60 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
    
    func scheduleChannelRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: "jessicasouza.ribbonss.syncChannels")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 24 * 60 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
    
    func scheduleMatcheMaker() {
        let request = BGAppRefreshTaskRequest(identifier: "jessicasouza.ribbonss.syncMatches")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 24 * 60 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
    
    // MARK: - Background Task Handlers
    func handleMusicRefresh(task: BGAppRefreshTask) {
        scheduleMusicRefresh()
        task.expirationHandler = { task.setTaskCompleted(success: false) }
        Task {
            await BackgroundSyncService.shared.syncMusic()
            task.setTaskCompleted(success: true)
        }
    }
    
    func handleBookRefresh(task: BGAppRefreshTask) {
        scheduleBookRefresh()
        task.expirationHandler = { task.setTaskCompleted(success: false) }
        Task {
            await BackgroundSyncService.shared.syncBooks()
            task.setTaskCompleted(success: true)
        }
    }
    
    func handleGameRefresh(task: BGAppRefreshTask) {
        scheduleGameRefresh()
        task.expirationHandler = { task.setTaskCompleted(success: false) }
        Task {
            await BackgroundSyncService.shared.syncGames()
            task.setTaskCompleted(success: true)
        }
    }
    
    func handleVideoRefresh(task: BGAppRefreshTask) {
        scheduleVideoRefresh()
        task.expirationHandler = { task.setTaskCompleted(success: false) }
        Task {
            await BackgroundSyncService.shared.syncVideos()
            task.setTaskCompleted(success: true)
        }
    }
    
    func handleChannelRefresh(task: BGAppRefreshTask) {
        scheduleChannelRefresh()
        task.expirationHandler = { task.setTaskCompleted(success: false) }
        Task {
            await BackgroundSyncService.shared.syncChannels()
            task.setTaskCompleted(success: true)
        }
    }
    
    func handleMatchesSync(task: BGAppRefreshTask) {
        scheduleMatcheMaker()
        task.expirationHandler = { task.setTaskCompleted(success: false) }
        Task {
            MatchService.shared.findMatchesAndNotify()
            task.setTaskCompleted(success: true)
        }
    }
}

import Foundation

extension Notification.Name {
    static let chatDidReceiveMessage = Notification.Name("chatDidReceiveMessage")
}
